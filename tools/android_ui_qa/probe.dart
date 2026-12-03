// QA entry point only: never imported by lib/main.dart or the release candidate.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:personas_flutter/main.dart';
import 'package:personas_flutter/native_bridge.dart';
import 'package:personas_flutter/search_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final c = SearchController(NativePhotoBridge());
  runApp(PersonasApp(controller: c));
  await c.initialize();
  c.notificationsAsked = true;
  final folder = Directory('${Directory.systemTemp.parent.path}/cache/qa-ui');
  await folder.create(recursive: true);
  final mode = File('${folder.path}/mode');
  if (mode.existsSync() && mode.readAsStringSync().trim() == 'recover') {
    final snapshot = await c.bridge.call('searchSnapshot');
    await File('${folder.path}/recover.json').writeAsString(
      jsonEncode({
        'busy': c.busy,
        'page': c.page.name,
        'processed': c.processed,
        'cancelled': c.cancelled,
        'message': c.message,
        'nativeActive': snapshot is Map ? snapshot['active'] : null,
        'referenceAvailable': snapshot is Map
            ? snapshot['referencesAvailable']
            : null,
      }),
    );
    return;
  }
  final marker = File('${folder.path}/ready');
  while (!marker.existsSync()) {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  await c.clear();
  await c.useReference(File('${folder.path}/reference.png').uri.toString());
  if (c.chosen == null && c.reference!.faces.isNotEmpty)
    c.choose(c.reference!.faces.first);
  final countFile = File('${folder.path}/count');
  final count = countFile.existsSync()
      ? int.parse(countFile.readAsStringSync().trim())
      : 1000;
  final contentIds = File('${folder.path}/ids.json');
  final ids = contentIds.existsSync()
      ? List<String>.from(jsonDecode(contentIds.readAsStringSync()) as List)
      : List.generate(count, (i) => File('${folder.path}/$i.jpg').uri.toString());
  c.addPhotos(ids);
  await File('${folder.path}/initialized').writeAsString('ready');
  final timings = <FrameTiming>[];
  WidgetsBinding.instance.addTimingsCallback(timings.addAll);
  var round = 0;
  Future<void> scan() async {
    if (c.busy) return;
    c.album = null;
    c.addPhotos(ids);
    timings.clear();
    round++;
    final ioBefore = await File('/proc/self/io').readAsString();
    final clock = Stopwatch()..start();
    await c.search();
    final deadline = DateTime.now().add(const Duration(minutes: 10));
    while (c.busy && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    clock.stop();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final total = timings.map((f) => f.totalSpan.inMicroseconds / 1000).toList()
      ..sort();
    final ioAfter = await File('/proc/self/io').readAsString();
    int ioValue(String text, String key) => int.parse(
      RegExp(
        '^' + key + r':\s*(\d+)',
        multiLine: true,
      ).firstMatch(text)!.group(1)!,
    );
    final report = {
      'scope': 'real Flutter UI and native pipeline in profile QA package; emulator, unique synthetic load fixtures',
      'writeBytes':
          ioValue(ioAfter, 'write_bytes') - ioValue(ioBefore, 'write_bytes'),
      'writeCalls': ioValue(ioAfter, 'syscw') - ioValue(ioBefore, 'syscw'),
      'round': round,
      'elapsedMs': clock.elapsedMilliseconds,
      'processed': c.processed,
      'total': c.photos.length,
      'matches': c.results.length,
      'skipped': c.skipped,
      'busy': c.busy,
      'frames': total.length,
      'frameTotalP95Ms': total.isEmpty
          ? null
          : total[((total.length - 1) * .95).floor()],
      'framesOver32Ms': total.where((d) => d > 32).length,
      'maxRssBytes': ProcessInfo.maxRss,
      'currentRssBytes': ProcessInfo.currentRss,
    };
    await File('${folder.path}/scan-$round.json')
        .writeAsString(jsonEncode(report));
  }

  var previous = '';
  while (true) {
    final command = File('${folder.path}/command');
    final value = command.existsSync() ? command.readAsStringSync().trim() : '';
    if (value.isNotEmpty && value != previous) {
      previous = value;
      if (value == 'person2') {
        await c.useReference(
          File('${folder.path}/reference2.png').uri.toString(),
        );
        await scan();
      } else if (value == 'coldsearch') {
        await c.clear();
        await c.useReference(
          File('${folder.path}/reference.png').uri.toString(),
        );
        await scan();
      } else if (value.startsWith('search')) {
        await scan();
      } else if (!c.busy) {
        if (value == 'albums-real') {
          // Real MediaStore albums (grant READ_MEDIA_IMAGES to this QA
          // package first); tapping an album runs the production flow.
          c.album = null;
          c.page = StepPage.albums;
          await c.refreshAlbums();
          c.choose(c.chosen!);
        } else if (value == 'albums') {
          final album = Album(
            'qa',
            'Álbum sintético de prueba',
            File('${folder.path}/0.jpg').uri.toString(),
            1000,
          );
          c.access = 'full';
          c.album = album;
          c.albums = [album];
          c.page = StepPage.albums;
          c.choose(c.chosen!);
        } else if (value == 'reference') {
          c.album = null;
          c.page = StepPage.reference;
          c.choose(c.chosen!);
        } else if (value == 'home') {
          c.album = null;
          c.page = StepPage.home;
          c.choose(c.chosen!);
        } else if (value == 'results') {
          c.navigate(StepPage.results);
        }
      }
      await File('${folder.path}/stage').writeAsString(value);
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
