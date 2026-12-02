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
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
  }

  for (final label in [
    'Álbum completo',
    'Últimos 7 días',
    'Últimos 30 días',
    'Últimos 3 meses',
    'Últimos 6 meses',
    'Año actual',
  ]) {
    testWidgets('full app automatically opens and applies $label', (
      tester,
    ) async {
      await open(tester);
      await choose(tester, label);
      if (label == 'Álbum completo') {
        expect(c.fromDate, isNull);
        expect(c.photos.length, 4);
      } else {
        expect(c.fromDate, isNotNull);
        expect(c.photos, contains('photo2'));
        expect(c.photos, isNot(contains('photo0')));
        if (label != 'Año actual') expect(c.photos, isNot(contains('photo3')));
      }
      expect(c.libraryError, false);
      expect(tester.takeException(), isNull);
      expect(bridge.calls.where((e) => e.$1 == 'search'), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }
  for (final label in ['Seleccionar año', 'Seleccionar mes']) {
    testWidgets('full app $label opens picker and applies exact dates', (
      tester,
    ) async {
      await open(tester);
      await choose(tester, label);
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('${today.year - 1}'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        '15/02/${today.year - 1}',
      );
      await tester.tap(find.text('Aplicar periodo'));
      await tester.pumpAndSettle();
      expect(
        c.fromDate,
        DateTime(today.year - 1, label == 'Seleccionar año' ? 1 : 2),
      );
      expect(
        c.untilDate,
        label == 'Seleccionar año'
            ? DateTime(today.year)
            : DateTime(today.year - 1, 3),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('full app range picker applies inclusive final day', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, 'Rango personalizado');
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '01/02/${today.year - 1}');
    await tester.enterText(fields.at(1), '15/02/${today.year - 1}');
    await tester.tap(find.text('Aplicar periodo'));
    await tester.pumpAndSettle();
    expect(c.fromDate, DateTime(today.year - 1, 2));
    expect(c.untilDate, DateTime(today.year - 1, 2, 16));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('empty 7 days explains blocked search and full album recovers', (
    tester,
  ) async {
    bridge.handlers['reference'] = (args) async => reference(args!['id']);
    await c.useReference('reference');
    c.page = StepPage.albums;
    bridge.handlers['albumPhotos'] = (args) async =>
        args!.containsKey('fromMs') ? <String>[] : ['old-photo'];
    await open(tester);
    await choose(tester, 'Últimos 7 días');
    expect(c.photos, isEmpty);
    expect(c.canSearch, false);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('No hay fotos en este periodo.'),
      ),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Elegir álbum completo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(c.photos, ['old-photo']);
    expect(c.fromDate, isNull);
    expect(c.canSearch, true);
    expect(find.byType(AlertDialog), findsNothing);
    await c.search();
    expect(bridge.calls.lastWhere((e) => e.$1 == 'search').$2!['ids'], [
      'old-photo',
    ]);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('query error is visible and retry recovers', (tester) async {
    await open(tester);
    bridge.handlers['albumPhotos'] = (_) async =>
        throw StateError('access revoked');
    await choose(tester, 'Últimos 7 días');
    expect(c.libraryError, true);
    expect(
      find.textContaining('No pudimos consultar las fotos.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    bridge.handlers['albumPhotos'] = (_) async => ['recovered'];
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(c.photos, ['recovered']);
    expect(c.libraryError, false);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('pending query prevents duplicate apply', (tester) async {
    await open(tester);
    final pending = Completer<List<String>>();
    bridge.handlers['albumPhotos'] = (_) => pending.future;
    await tester.tap(find.text('Aplicar'));
    await tester.pump();
    await tester.tap(find.text('Aplicar'));
    await tester.pump();
    expect(bridge.calls.where((e) => e.$1 == 'albumPhotos').length, 2);
    pending.complete(['finished']);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  for (final label in [
    'Seleccionar año',
    'Seleccionar mes',
    'Rango personalizado',
  ]) {
    testWidgets('cancelling $label preserves dates and photos', (tester) async {
      await open(tester);
      final before = List<String>.of(c.photos);
      final calls = bridge.calls.where((e) => e.$1 == 'albumPhotos').length;
      await choose(tester, label);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(c.fromDate, isNull);
      expect(c.photos, before);
      expect(bridge.calls.where((e) => e.$1 == 'albumPhotos').length, calls);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('cancelling dropdown choice does not apply it', (tester) async {
    await open(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Últimos 7 días').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(c.fromDate, isNull);
    expect(c.photos.length, 4);
    expect(bridge.calls.where((e) => e.$1 == 'albumPhotos').length, 1);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('compact dialog supports large text without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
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
        home: Scaffold(body: AlbumPeriod(controller: c)),
      ),
    );
    await tester.tap(find.text('Elegir periodo ▾'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(
      find.byType(DropdownButtonFormField<String>).hitTestable(),
      findsOneWidget,
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('large text scrolls empty-period feedback into view', (
    tester,
  ) async {
    // Same logical size as the 720x1280 QA emulator (360x640 dp).
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    bridge.handlers['albumPhotos'] = (args) async =>
        args!.containsKey('fromMs') ? <String>[] : ['old-photo'];
    await c.selectAlbum(c.albums.single);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AlbumPeriod(controller: c)),
      ),
    );
    await tester.tap(find.text('Elegir periodo ▾'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await choose(tester, 'Últimos 7 días');
    expect(tester.takeException(), isNull);
    final feedback = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.textContaining('No hay fotos en este periodo.'),
    );
    expect(feedback.hitTestable(), findsOneWidget);
    final dialog = tester.getRect(find.byType(AlertDialog));
    expect(tester.getRect(feedback).top, greaterThanOrEqualTo(dialog.top));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('search receives only photos inside selected dates', (
    tester,
  ) async {
    bridge.handlers['reference'] = (args) async => reference(args!['id']);
    await c.useReference('reference');
    c.page = StepPage.albums;
    await open(tester);
    await choose(tester, 'Últimos 7 días');
    expect(c.photos, ['photo2']);
    expect(c.canSearch, true);
    await c.search();
    expect(bridge.calls.lastWhere((e) => e.$1 == 'search').$2!['ids'], [
      'photo2',
    ]);
    await tester.pumpWidget(const SizedBox());
  });
}
