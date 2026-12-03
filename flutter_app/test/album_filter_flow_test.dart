import 'package:flutter/material.dart' hide SearchController;
import 'package:flutter_test/flutter_test.dart';
import 'dart:async';
import 'package:personas_flutter/main.dart';
import 'package:personas_flutter/album_period.dart';
import 'package:personas_flutter/native_bridge.dart';
import 'package:personas_flutter/search_controller.dart';
import 'search_controller_test.dart' show TestBridge, reference;

void main() {
  late TestBridge bridge;
  late SearchController c;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  setUp(() async {
    bridge = TestBridge();
    c = SearchController(bridge);
    await c.initialize();
    c.access = 'full';
    c.albums = [const Album('camera', 'QA Camera', 'cover', 10)];
    c.page = StepPage.albums;
    bridge.handlers['albumPhotos'] = (args) async {
      final from = args!['fromMs'] as int?;
      final until = args['untilMs'] as int?;
      final dates = [
        DateTime(2020),
        DateTime(today.year, today.month, today.day - 40),
        today,
        tomorrow,
      ];
      return [
        for (var i = 0; i < dates.length; i++)
          if ((from == null || dates[i].millisecondsSinceEpoch >= from) &&
              (until == null || dates[i].millisecondsSinceEpoch < until))
            'photo$i',
      ];
    };
  });
  tearDown(() async {
    c.dispose();
    await bridge.stream.close();
  });

  Finder inSheet(Finder matching) =>
      find.descendant(of: find.byType(PeriodSheet), matching: matching);
  Finder useButton() => inSheet(find.textContaining('Usar '));
  int albumQueries() => bridge.calls.where((e) => e.$1 == 'albumPhotos').length;

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(PersonasApp(controller: c));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Elegir álbum'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    for (
      var i = 0;
      i < 25 && find.text('Elegir álbum').hitTestable().evaluate().isEmpty;
      i++
    ) {
      final viewport = tester.getRect(find.byType(CustomScrollView));
      final dy =
          tester.getCenter(find.text('Elegir álbum')).dy > viewport.center.dy
          ? -60.0
          : 60.0;
      await tester.drag(find.byType(CustomScrollView), Offset(0, dy));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Elegir álbum'));
    await tester.pumpAndSettle();
    expect(find.byType(PeriodSheet), findsOneWidget);
  }

  Future<void> select(WidgetTester tester, String label) async {
    await tester.ensureVisible(inSheet(find.text(label)));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text(label)));
    await tester.pumpAndSettle();
  }

  Future<void> apply(WidgetTester tester) async {
    await tester.tap(useButton());
    await tester.pumpAndSettle();
  }

  testWidgets('sheet shows a visual card with a live count per period', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('¿Qué fotos quieres analizar?'), findsOneWidget);
    for (final option in [...quickPeriods, ...customPeriods]) {
      expect(inSheet(find.text(option.title)), findsOneWidget);
    }
    expect(inSheet(find.text('4 fotos')), findsOneWidget); // all
    expect(inSheet(find.text('Usar 4 fotos')), findsOneWidget);
    expect(inSheet(find.text('Elige el año')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final label in [
    'Todo el álbum',
    'Últimos 7 días',
    'Últimos 30 días',
    'Últimos 3 meses',
    'Últimos 6 meses',
    'Este año',
  ]) {
    testWidgets('choosing an album opens the sheet and applies $label', (
      tester,
    ) async {
      await open(tester);
      await select(tester, label);
      await apply(tester);
      if (label == 'Todo el álbum') {
        expect(c.fromDate, isNull);
        expect(c.photos.length, 4);
      } else {
        expect(c.fromDate, isNotNull);
        expect(c.photos, contains('photo2'));
        expect(c.photos, isNot(contains('photo0')));
        if (label != 'Este año') expect(c.photos, isNot(contains('photo3')));
      }
      expect(c.libraryError, false);
      expect(find.byType(PeriodSheet), findsNothing);
      expect(tester.takeException(), isNull);
      expect(bridge.calls.where((e) => e.$1 == 'search'), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }

  void onlyJanuary2020() => bridge.handlers['albumPhotos'] = (args) async {
    final from = args!['fromMs'] as int?;
    final until = args['untilMs'] as int?;
    final t = DateTime(2020, 1, 15).millisecondsSinceEpoch;
    return [
      if ((from == null || t >= from) && (until == null || t < until)) 'photo0',
    ];
  };

  for (final (label, expectedFrom, expectedUntil) in [
    ('Un año', DateTime(2020), DateTime(2021)),
    ('Un mes', DateTime(2020), DateTime(2020, 2)),
  ]) {
    testWidgets('$label opens a calendar on the album photos, no typing', (
      tester,
    ) async {
      onlyJanuary2020();
      await open(tester);
      await select(tester, label);
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Aplicar periodo'));
      await tester.pumpAndSettle();
      expect(inSheet(find.text('1 foto')), findsWidgets);
      await apply(tester);
      expect(c.fromDate, expectedFrom);
      expect(c.untilDate, expectedUntil);
      expect(c.photos, ['photo0']);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('range calendar starts on the album photos, inclusive end', (
    tester,
  ) async {
    onlyJanuary2020();
    await open(tester);
    expect(inSheet(find.textContaining('Fotos de ')), findsOneWidget);
    await select(tester, 'Entre fechas');
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Aplicar periodo'));
    await tester.pumpAndSettle();
    await apply(tester);
    expect(c.fromDate, DateTime(2020));
    expect(c.untilDate, DateTime(2020, 2));
    expect(c.photos, ['photo0']);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an empty chosen period says where the photos are', (
    tester,
  ) async {
    onlyJanuary2020();
    await open(tester);
    await tester.tap(inSheet(find.text('Cancelar')));
    await tester.pumpAndSettle();
    // A saved custom period without photos (e.g. October) reopens as chosen.
    c.fromDate = DateTime(2021, 10);
    c.untilDate = DateTime(2021, 11);
    await tester.ensureVisible(find.text('Cambiar periodo'));
    await tester.tap(find.text('Cambiar periodo'));
    await tester.pumpAndSettle();
    expect(inSheet(find.text('Este periodo no tiene fotos')), findsOneWidget);
    final hint = inSheet(find.textContaining('Este álbum tiene fotos de '));
    expect(hint, findsOneWidget);
    expect(inSheet(find.textContaining('Fotos de ')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('empty periods are marked and cannot be chosen', (tester) async {
    bridge.handlers['reference'] = (args) async => reference(args!['id']);
    await c.useReference('reference');
    c.page = StepPage.albums;
    bridge.handlers['albumPhotos'] = (args) async =>
        args!.containsKey('fromMs') ? <String>[] : ['old-photo'];
    await open(tester);
    expect(inSheet(find.text('Sin fotos')), findsNWidgets(5));
    await select(tester, 'Últimos 7 días');
    expect(inSheet(find.text('Usar 1 foto')), findsOneWidget);
    await apply(tester);
    expect(c.photos, ['old-photo']);
    expect(c.fromDate, isNull);
    expect(c.canSearch, true);
    await c.search();
    expect(bridge.calls.lastWhere((e) => e.$1 == 'search').$2!['ids'], [
      'old-photo',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('apply error stays visible in the sheet and retry recovers', (
    tester,
  ) async {
    await open(tester);
    await select(tester, 'Últimos 7 días');
    bridge.handlers['albumPhotos'] = (_) async =>
        throw StateError('access revoked');
    await apply(tester);
    expect(c.libraryError, true);
    expect(
      inSheet(find.textContaining('No pudimos consultar')).hitTestable(),
      findsOneWidget,
    );
    bridge.handlers['albumPhotos'] = (_) async => ['recovered'];
    await apply(tester);
    expect(c.photos, ['recovered']);
    expect(c.libraryError, false);
    expect(find.byType(PeriodSheet), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pending apply prevents a duplicate query', (tester) async {
    await open(tester);
    final before = albumQueries();
    final pending = Completer<List<String>>();
    bridge.handlers['albumPhotos'] = (_) => pending.future;
    await tester.tap(useButton());
    await tester.pump();
    expect(inSheet(find.text('Aplicando…')), findsOneWidget);
    await tester.tap(inSheet(find.text('Aplicando…')));
    await tester.pump();
    expect(albumQueries(), before + 1);
    pending.complete(['finished']);
    await tester.pumpAndSettle();
    expect(find.byType(PeriodSheet), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final label in ['Un año', 'Un mes', 'Entre fechas']) {
    testWidgets('cancelling the $label calendar keeps the selection', (
      tester,
    ) async {
      await open(tester);
      final before = List<String>.of(c.photos);
      final queries = albumQueries();
      await select(tester, label);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(PeriodSheet), findsOneWidget);
      expect(inSheet(find.text('Usar 4 fotos')), findsOneWidget);
      expect(c.fromDate, isNull);
      expect(c.photos, before);
      expect(albumQueries(), queries);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Cancelar closes the sheet without applying the choice', (
    tester,
  ) async {
    await open(tester);
    final queries = albumQueries();
    await select(tester, 'Últimos 7 días');
    await tester.tap(inSheet(find.text('Cancelar')));
    await tester.pumpAndSettle();
    expect(find.byType(PeriodSheet), findsNothing);
    expect(c.fromDate, isNull);
    expect(c.photos.length, 4);
    expect(albumQueries(), queries);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in [const Size(320, 640), const Size(360, 640)]) {
    testWidgets('200% text keeps cards and action usable at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      await c.selectAlbum(c.albums.single);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: AlbumPeriod(controller: c)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cambiar periodo'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(useButton().hitTestable(), findsOneWidget);
      expect(inSheet(find.text('Cancelar')).hitTestable(), findsOneWidget);
      await select(tester, 'Últimos 7 días');
      await apply(tester);
      expect(c.photos, ['photo2']);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('search receives only photos inside selected dates', (
    tester,
  ) async {
    bridge.handlers['reference'] = (args) async => reference(args!['id']);
    await c.useReference('reference');
    c.page = StepPage.albums;
    await open(tester);
    await select(tester, 'Últimos 7 días');
    await apply(tester);
    expect(c.photos, ['photo2']);
    expect(c.canSearch, true);
    await c.search();
    expect(bridge.calls.lastWhere((e) => e.$1 == 'search').$2!['ids'], [
      'photo2',
    ]);
    await tester.pumpWidget(const SizedBox());
  });
}
