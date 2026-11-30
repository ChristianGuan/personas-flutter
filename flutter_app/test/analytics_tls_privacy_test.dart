import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:personas_flutter/analytics/service.dart';
import 'package:personas_flutter/analytics/store.dart';
import 'package:personas_flutter/analytics/transport.dart';
import 'package:personas_flutter/search_controller.dart';
import 'analytics_test.dart' show Vault;
import 'search_controller_test.dart' show TestBridge, reference;

class _TrustedLocalCertificate extends HttpOverrides {
  final SecurityContext trust;
  final String pem;
  final int port;
  _TrustedLocalCertificate(this.trust, this.pem, this.port);
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(trust)
        ..badCertificateCallback = (certificate, host, endpointPort) =>
            host == '127.0.0.1' &&
            endpointPort == port &&
            certificate.pem.trim() == pem.trim();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test(
    'real TLS traffic respects consent and never includes photo or face identifiers',
    () async {
      final folder = await Directory.systemTemp.createTemp('halladin-tls-qa-');
      final config = File('${folder.path}/cert.cnf');
      await config.writeAsString(
        '[req]\ndistinguished_name=dn\nprompt=no\n[dn]\nCN=127.0.0.1\n[ext]\nsubjectAltName=IP:127.0.0.1\nbasicConstraints=critical,CA:TRUE\n',
      );
      final cert = '${folder.path}/cert.pem', key = '${folder.path}/key.pem';
      final generated = await Process.run('openssl', [
        'req',
        '-x509',
        '-newkey',
        'rsa:2048',
        '-nodes',
        '-days',
        '1',
        '-config',
        config.path,
        '-extensions',
        'ext',
        '-keyout',
        key,
        '-out',
        cert,
      ]);
      expect(
        generated.exitCode,
        0,
        reason: 'Local QA certificate generation failed',
      );
      final serverContext = SecurityContext()
        ..useCertificateChain(cert)
        ..usePrivateKey(key);
      final server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        serverContext,
      );
      final trusted = SecurityContext(withTrustedRoots: false)
        ..setTrustedCertificates(cert);
      final captured = <Map<String, dynamic>>[];
      server.listen((request) async {
        final body = await utf8.decoder.bind(request).join();
        final parsed = body.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(body) as Map<String, dynamic>;
        captured.add({
          'method': request.method,
          'path': request.uri.path,
          'body': parsed,
        });
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode(
            request.method == 'DELETE'
                ? {'deleted': true}
                : request.uri.path.endsWith('/batch')
                ? {
                    'acceptedEventIds': (parsed['events'] as List)
                        .map((e) => e['eventId'])
                        .toList(),
                  }
                : {'registered': true},
          ),
        );
        await request.response.close();
      });
      await HttpOverrides.runWithHttpOverrides(
        () async {
          PackageInfo.setMockInitialValues(
            appName: 'Halladín',
            packageName: 'co.local.personas',
            version: '1.0.0',
            buildNumber: '21',
            buildSignature: '',
          );
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(
                const MethodChannel(
                  'dev.fluttercommunity.plus/connectivity_status',
                ),
                (_) async => null,
              );
          final store = await AnalyticsStore.open(
            factory: databaseFactoryFfi,
            path: '${folder.path}/metrics.db',
          );
          final service = AnalyticsService(
            store: store,
            vault: Vault(),
            transport: HttpAnalyticsTransport(
              'https://127.0.0.1:${server.port}',
            ),
          );
          final bridge = TestBridge();
          final controller = SearchController(bridge, analytics: service);
          Future<void> drain() async {
            for (var i = 0; i < 20; i++) {
              await service.flush();
              await Future<void>.delayed(const Duration(milliseconds: 10));
            }
          }

          Future<void> search() async {
            await controller.search();
            final run = bridge.calls
                .lastWhere((c) => c.$1 == 'search')
                .$2!['runId'];
            bridge.event({
              'type': 'photo',
              'runId': run,
              'id': 'QA_PRIVATE_PHOTO_ID',
              'outcome': 'match',
              'key': 'QA_PRIVATE_FACE_HASH',
            });
            bridge.event({'type': 'done', 'runId': run, 'cancelled': false});
            await drain();
          }

          try {
            final probe = HttpAnalyticsTransport(
              'https://127.0.0.1:${server.port}',
            );
            await probe.register(
              '00000000-0000-4000-8000-000000000001',
              'a' * 64,
            );
            captured.clear();
            await service.initialize();
            expect(service.ready, true);
            await controller.initialize();
            bridge.handlers['reference'] = (args) async =>
                reference('QA_PRIVATE_REFERENCE');
            await controller.useReference('QA_PRIVATE_REFERENCE');
            controller.addPhotos(['QA_PRIVATE_PHOTO_ID']);
            await search();
            expect(captured, isEmpty, reason: 'No consent means zero requests');
            await service.setConsent(true);
            expect(service.enabled, true, reason: service.status);
            await search();
            final batches = captured
                .where((r) => (r['path'] as String).endsWith('/batch'))
                .toList();
            expect(batches, isNotEmpty);
            final encoded = jsonEncode(captured);
            for (final forbidden in [
              'QA_PRIVATE_PHOTO_ID',
              'QA_PRIVATE_FACE_HASH',
              'QA_PRIVATE_REFERENCE',
              'embedding',
              'base64',
              'imageBytes',
            ]) {
              expect(encoded.contains(forbidden), false, reason: forbidden);
            }
            final terminal = batches
                .expand((r) => r['body']['events'] as List)
                .where((e) => e['type'] == 'search_completed');
            expect(terminal, isNotEmpty);
            await service.setConsent(false);
            await drain();
            expect(captured.any((r) => r['method'] == 'DELETE'), true);
            final before = captured.length;
            await search();
            expect(captured.length, before);
            final output = Platform.environment['HALLADIN_TLS_EVIDENCE'];
            if (output != null)
              await File(output).writeAsString(
                jsonEncode({
                  'scope':
                      'actual service/controller/SQLite/HTTPS transport on host; native photo bridge simulated; not device packet capture',
                  'tls': true,
                  'certificateValidation':
                      'QA-only exact server certificate pin to loopback host/port; production trust unchanged',
                  'noConsentRequests': 0,
                  'requests': captured
                      .map(
                        (r) => {
                          'method': r['method'],
                          'path': r['path'].toString().replaceAll(
                            RegExp(r'/[0-9a-f-]{36}$'),
                            '/<synthetic-installation>',
                          ),
                          'topLevelFields': (r['body'] as Map).keys.toList(),
                        },
                      )
                      .toList(),
                  'privateSentinelsAbsent': true,
                  'revocationObserved': true,
                  'requestsAfterRevocation': 0,
                }),
              );
          } finally {
            controller.dispose();
            await bridge.stream.close();
            service.dispose();
            await Future<void>.delayed(const Duration(milliseconds: 30));
            await store.close();
            await server.close(force: true);
            await folder.delete(recursive: true);
          }
        },
        _TrustedLocalCertificate(
          trusted,
          await File(cert).readAsString(),
          server.port,
        ),
      );
    },
  );
}
