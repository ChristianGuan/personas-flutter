import 'package:flutter/material.dart' hide SearchController;
import 'package:flutter_test/flutter_test.dart';
import 'package:personas_flutter/album_period.dart';
import 'package:personas_flutter/native_bridge.dart';
import 'package:personas_flutter/search_controller.dart';
import 'search_controller_test.dart' show TestBridge, reference;

void main() {
  late TestBridge bridge;
  late SearchController c;
  setUp(() async {
    bridge = TestBridge();
    c = SearchController(bridge);
    await c.initialize();
    bridge.handlers['albumPhotos'] = (args) async =>
        args!.containsKey('fromMs') ? ['recent'] : ['old', 'recent'];
    await c.selectAlbum(const Album('album', 'Cámara', 'recent', 2));
  });
  tearDown(() async {
    c.dispose();
    await bridge.stream.close();
  });
  test(
    'native date bounds survive refresh and full album removes them',
    () async {
      final start = DateTime(2026, 1, 1), end = DateTime(2027, 1, 1);
      await c.filterAlbum(start, end);
      expect(c.photos, ['recent']);
      expect(bridge.calls.last.$2!['untilMs'], end.millisecondsSinceEpoch);
      bridge.handlers['albums'] = (_) async => {
        'access': 'full',
        'albums': [c.album!.toJson()],
      };
      await c.refreshAlbums();
      expect(c.photos, ['recent']);
      await c.filterAlbum(null, null);
      expect(c.photos, ['old', 'recent']);
      expect(bridge.calls.last.$2!.containsKey('fromMs'), false);
    },
  );
  test('invalid and failed filters preserve the prior selection', () async {
    final start = DateTime(2026);
    await c.filterAlbum(start, start);
    expect(c.photos.length, 2);
    bridge.handlers['albumPhotos'] = (_) async =>
        throw StateError('unavailable');
    await c.filterAlbum(start, DateTime(2027));
    expect(c.photos.length, 2);
    expect(c.fromDate, null);
    expect(c.libraryError, true);
  });
  test('manual selection remains usable after an album read fails', () async {
    bridge.handlers['reference'] = (args) async => reference(args!['id']);
    await c.useReference('ref');
    bridge.handlers['albumPhotos'] = (_) async => throw StateError('revoked');
    await c.filterAlbum(DateTime(2026), DateTime(2027));
    expect(c.canSearch, false);
    c.addPhotos(['explicit-picker-selection']);
    expect(c.libraryError, false);
    expect(c.canSearch, true);
    expect(c.album, null);
  });

  test(
    'unknown and duplicate events cannot change progress on a large album',
    () async {
      bridge.handlers['reference'] = (args) async => reference(args!['id']);
      await c.useReference('ref');
      c.addPhotos(List.generate(20000, (i) => 'photo$i'));
      await c.search();
      final run = bridge.calls
          .lastWhere((call) => call.$1 == 'search')
          .$2!['runId'];
      void emit(String id) => bridge.event({
        'type': 'photo',
        'runId': run,
        'id': id,
        'outcome': 'none',
      });
      emit('unknown');
      for (var i = 0; i < 20000; i++) {
        emit('photo$i');
        emit('photo$i');
      }
      expect(c.processed, 20000);
      expect(c.reviews.length, 20000);
    },
  );
  test(
    'elapsed processing time is available without analytics and freezes at completion',
    () async {
      bridge.handlers['reference'] = (args) async => reference(args!['id']);
      await c.useReference('ref');
      c.addPhotos(['one']);
      await c.search();
      expect(c.processingElapsed, isNotNull);
      final run = bridge.calls
          .lastWhere((call) => call.$1 == 'search')
          .$2!['runId'];
      bridge.event({'type': 'done', 'runId': run, 'cancelled': false});
      final finished = c.processingElapsed;
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(c.processingElapsed, finished);
    },
  );

  Finder inSheet(Finder matching) =>
      find.descendant(of: find.byType(PeriodSheet), matching: matching);

  for (final label in [
    'Últimos 7 días',
    'Últimos 30 días',
    'Últimos 3 meses',
    'Últimos 6 meses',
    'Este año',
  ]) {
    testWidgets('period sheet applies $label without starting recognition', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AlbumPeriod(controller: c)),
        ),
      );
      await tester.tap(find.text('Cambiar periodo'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(inSheet(find.text(label)));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(find.text(label)));
      await tester.pumpAndSettle();
      expect(c.fromDate, isNull);
      await tester.tap(inSheet(find.text('Usar 1 foto')));
      await tester.pumpAndSettle();
      expect(c.fromDate, isNotNull);
      expect(c.untilDate!.isAfter(c.fromDate!), true);
      expect(c.photos, ['recent']);
      expect(bridge.calls.where((call) => call.$1 == 'search'), isEmpty);
    });
  }

  testWidgets('empty filtered albums still expose the full album choice', (
    tester,
  ) async {
    bridge.handlers['albumPhotos'] = (_) async => <String>[];
    await c.filterAlbum(DateTime(2026), DateTime(2027));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AlbumPeriod(controller: c)),
      ),
    );
    expect(find.textContaining('No hay fotos'), findsOneWidget);
    bridge.handlers['albumPhotos'] = (args) async =>
        args!.containsKey('fromMs') ? <String>[] : ['old'];
    await tester.tap(find.text('Cambiar periodo'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text('Todo el álbum')));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text('Usar 1 foto')));
    await tester.pumpAndSettle();
    expect(c.fromDate, null);
    expect(c.photos, ['old']);
  });

  test('photo counts are grouped and singular', () {
    expect(photoCount(1), '1 foto');
    expect(photoCount(0), '0 fotos');
    expect(photoCount(20000), '20.000 fotos');
    expect(photoCount(1234567), '1.234.567 fotos');
  });
}
