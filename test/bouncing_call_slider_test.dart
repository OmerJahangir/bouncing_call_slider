import 'package:bouncing_call_slider/bouncing_call_slider.dart';
// The SDK Material library is used on purpose, to test apps that have not
// migrated to material_ui yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BouncingCallSlider', () {
    // pump() instead of pumpAndSettle(): the bounce animation repeats forever.
    Future<void> pumpSlider(
      WidgetTester tester, {
      required BouncingCallSlider slider,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: slider)),
        ),
      );
      await tester.pump();
    }

    // Drags the call button by [dy] in small steps, then releases it.
    Future<void> dragButton(WidgetTester tester, double dy) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.call)),
      );
      const steps = 10;
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(Offset(0, dy / steps));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();
    }

    testWidgets('renders default labels and icon', (tester) async {
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(onAccept: () {}, onDecline: () {}),
      );

      expect(find.text('Swipe up to answer'), findsOneWidget);
      expect(find.text('Swipe down to decline'), findsOneWidget);
      expect(find.byIcon(Icons.call), findsOneWidget);
    });

    testWidgets('renders custom labels', (tester) async {
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(
          onAccept: () {},
          onDecline: () {},
          acceptText: 'Answer',
          declineText: 'Reject',
        ),
      );

      expect(find.text('Answer'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);
    });

    testWidgets('fires onAccept when dragged to the top', (tester) async {
      var accepted = false;
      var declined = false;
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(
          onAccept: () => accepted = true,
          onDecline: () => declined = true,
        ),
      );

      await dragButton(tester, -400);

      expect(accepted, isTrue);
      expect(declined, isFalse);
    });

    testWidgets('fires onDecline when dragged to the bottom', (tester) async {
      var accepted = false;
      var declined = false;
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(
          onAccept: () => accepted = true,
          onDecline: () => declined = true,
        ),
      );

      await dragButton(tester, 400);

      expect(declined, isTrue);
      expect(accepted, isFalse);
    });

    testWidgets('short drag fires nothing', (tester) async {
      var fired = false;
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(
          onAccept: () => fired = true,
          onDecline: () => fired = true,
        ),
      );

      await dragButton(tester, -30);
      await dragButton(tester, 30);

      expect(fired, isFalse);
    });

    testWidgets('shows custom accept icon while dragging up', (tester) async {
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(
          onAccept: () {},
          onDecline: () {},
          acceptIcon: const Icon(Icons.check),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.call)),
      );
      await gesture.moveBy(const Offset(0, -20));
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();

      expect(find.byIcon(Icons.check), findsOneWidget);
      await gesture.up();
    });

    testWidgets('button returns to rest after release', (tester) async {
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(onAccept: () {}, onDecline: () {}),
      );

      await dragButton(tester, 50);
      await tester.pump(const Duration(milliseconds: 300));

      // Back at rest the idle icon is shown again.
      expect(find.byIcon(Icons.call), findsOneWidget);
      expect(find.byIcon(Icons.call_end), findsNothing);
    });

    testWidgets('exposes accept/decline as semantics actions', (tester) async {
      final handle = tester.ensureSemantics();
      var accepted = false;
      var declined = false;
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(
          onAccept: () => accepted = true,
          onDecline: () => declined = true,
        ),
      );

      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Swipe up to answer')),
      );
      for (final label in ['Swipe up to answer', 'Swipe down to decline']) {
        final action = CustomSemanticsAction(label: label);
        tester.binding.performSemanticsAction(
          SemanticsActionEvent(
            type: SemanticsAction.customAction,
            nodeId: node.id,
            viewId: tester.view.viewId,
            arguments: CustomSemanticsAction.getIdentifier(action),
          ),
        );
      }

      expect(accepted, isTrue);
      expect(declined, isTrue);
      handle.dispose();
    });

    testWidgets('disposes cleanly', (tester) async {
      await pumpSlider(
        tester,
        slider: BouncingCallSlider(onAccept: () {}, onDecline: () {}),
      );
      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
    });

    testWidgets('works inside an unmigrated SDK MaterialApp', (tester) async {
      await tester.pumpWidget(
        sdk.MaterialApp(
          home: sdk.Scaffold(
            body: Center(
              child: BouncingCallSlider(onAccept: () {}, onDecline: () {}),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(BouncingCallSlider), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
