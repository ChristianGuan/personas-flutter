import 'package:flutter/material.dart' hide SearchController;
import 'package:flutter_test/flutter_test.dart';
import 'package:personas_flutter/main.dart';
import 'package:personas_flutter/reference_guidance.dart';
import 'package:personas_flutter/search_controller.dart';
import 'search_controller_test.dart' show TestBridge, reference;

/// KI-018: children need several references, and every reference must be the
/// same person. Age is asked, never inferred; sameness is a native decision.
void main() {
  late TestBridge bridge;
  late SearchController c;
  setUp(() async {
    bridge = TestBridge();
    c = SearchController(bridge);
    await c.initialize();
    bridge.handlers['reference'] = (a) async => reference(a!['id']);
    bridge.handlers['referenceDecision'] = (_) async => 'match';
  });
  tearDown(() async {
    c.dispose();
    await bridge.stream.close();
  });

  group('controller', () {
    test(
      'main reference asks once about a child; appended ones do not',
      () async {
        await c.useReference('girl');
        expect(c.childPromptPending, true);
        c.answerChildPrompt(child: true);
        expect(c.childPromptPending, false);
        expect(c.searchingChild, true);
        await c.useReference('girl-pool', append: true);
        expect(c.childPromptPending, false);
        expect(c.searchingChild, true);
        expect(c.examples.length, 1);
      },
    );

    test('a multi-face main reference asks after the face is chosen', () async {
      bridge.handlers['reference'] = (a) async => reference(a!['id'], count: 2);
      await c.useReference('family');
      expect(c.childPromptPending, false);
      c.choose(c.reference!.faces.last);
      expect(c.childPromptPending, true);
    });

    test(
      'a different-looking reference is flagged and can be dropped',
      () async {
        await c.useReference('girl');
        bridge.handlers['referenceDecision'] = (_) async => 'none';
        await c.useReference('adult', append: true);
        await pumpEventQueue();
        final call = bridge.calls.lastWhere((e) => e.$1 == 'referenceDecision');
        expect(call.$2!['face'], 'adult:0');
        expect(call.$2!['faces'], ['girl:0']);
        expect(c.otherPersonPending, true);
        c.discardNewestReference();
        expect(c.otherPersonPending, false);
        expect(c.reference!.token, 'girl');
        expect(c.chosen!.id, 'girl:0');
        expect(c.examples, isEmpty);
        expect(
          bridge.calls
              .where((e) => e.$1 == 'releaseReference')
              .last
              .$2!['token'],
          'adult',
        );
      },
    );

    test(
      'keeping a different-looking reference keeps every reference',
      () async {
        await c.useReference('girl');
        bridge.handlers['referenceDecision'] = (_) async => 'none';
        await c.useReference('girl-cap', append: true);
        await pumpEventQueue();
        c.keepOtherPerson();
        expect(c.otherPersonPending, false);
        expect(c.examples.single.face.id, 'girl:0');
        expect(c.chosen!.id, 'girl-cap:0');
      },
    );

    test('similar references and native errors raise no warning', () async {
      await c.useReference('girl');
      await c.useReference('girl-2', append: true);
      await pumpEventQueue();
      expect(c.otherPersonPending, false);
      bridge.handlers['referenceDecision'] = (_) async =>
          throw StateError('expired');
      await c.useReference('girl-3', append: true);
      await pumpEventQueue();
      expect(c.otherPersonPending, false);
      expect(c.examples.length, 2);
    });
  });

  group('dialogs', () {
    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> show(WidgetTester tester) async {
      await tester.pumpWidget(PersonasApp(controller: c));
      await tester.pumpAndSettle();
    }

    testWidgets('child prompt offers to add more references', (tester) async {
      await show(tester);
      await tester.runAsync(() => c.useReference('girl'));
      await tester.pumpAndSettle();
      expect(find.text('¿Buscas a un niño o una niña?'), findsOneWidget);
      bridge.handlers['pick'] = (_) async => <String>[];
      await tapText(tester, 'Sí, añadir más fotos');
      expect(c.searchingChild, true);
      expect(bridge.calls.where((e) => e.$1 == 'pick'), isNotEmpty);
      await tester.scrollUntilVisible(
        find.textContaining('Con niños conviene usar 3 o 4'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Llevas 1.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('adult answer closes the prompt without hints', (tester) async {
      await show(tester);
      await tester.runAsync(() => c.useReference('adult'));
      await tester.pumpAndSettle();
      await tapText(tester, 'No, es un adulto');
      expect(c.searchingChild, false);
      expect(find.text('¿Buscas a un niño o una niña?'), findsNothing);
      expect(find.textContaining('Con niños conviene'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('other-person warning drops the photo by default', (
      tester,
    ) async {
      await show(tester);
      await tester.runAsync(() => c.useReference('girl'));
      await tester.pumpAndSettle();
      await tapText(tester, 'No, es un adulto');
      bridge.handlers['referenceDecision'] = (_) async => 'none';
      await tester.runAsync(() async {
        await c.useReference('adult', append: true);
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();
      expect(find.text('¿Es la misma persona?'), findsOneWidget);
      await tapText(tester, 'No, quitar esta foto');
      expect(c.reference!.token, 'girl');
      expect(c.examples, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('other-person sheet compares both faces and can keep', (
      tester,
    ) async {
      await show(tester);
      await tester.runAsync(() => c.useReference('girl'));
      await tester.pumpAndSettle();
      await tapText(tester, 'No, es un adulto');
      bridge.handlers['referenceDecision'] = (_) async => 'none';
      await tester.runAsync(() async {
        await c.useReference('girl-cap', append: true);
        await pumpEventQueue();
      });
      await tester.pumpAndSettle();
      expect(find.text('Tu referencia'), findsOneWidget);
      expect(find.text('Foto nueva'), findsOneWidget);
      final crops = bridge.calls
          .where((e) => e.$1 == 'image' && e.$2!['crop'] != null)
          .map((e) => e.$2!['id']);
      expect(crops, containsAll(['girl', 'girl-cap']));
      await tapText(tester, 'Sí, es la misma persona');
      expect(c.otherPersonPending, false);
      expect(c.examples.single.face.id, 'girl:0');
      expect(c.chosen!.id, 'girl-cap:0');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('dialogs fit 200 % text on a small phone', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: PersonasApp(controller: c),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() => c.useReference('girl'));
      await tester.pumpAndSettle();
      expect(find.text('¿Buscas a un niño o una niña?'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Sí, añadir más fotos'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(ChildPromptSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Sí, añadir más fotos').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
