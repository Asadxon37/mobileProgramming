import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

Widget wrap(Widget child) => MaterialApp(home: child);

void main() {
  group('implicit and tween', () {
    testWidgets('box grows between 100 and 220, then settles at 220', (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // start the animation
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity reaches 1.0 after the tap', (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final fade = tester.widget<FadeTransition>(find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ));
      expect(fade.opacity.value, 1.0);
    });
  });

  group('explicit', () {
    testWidgets('Forward shows 50 % after one second', (tester) async {
      await tester.pumpWidget(wrap(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(wrap(const StaggeredDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('stagger-box'))).width, 200);
    });
  });

  group('hero and list', () {
    testWidgets('AnimatedList adds and removes Item 4', (tester) async {
      await tester.pumpWidget(wrap(const AnimatedListDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('Hero tap opens the detail page', (tester) async {
      await tester.pumpWidget(wrap(const HeroDemo()));
      await tester.tap(find.byKey(const Key('tile-0')));
      await tester.pumpAndSettle();
      expect(find.text('box-0'), findsOneWidget);
    });
  });

  group('custom', () {
    test('RingPainter.shouldRepaint only when progress changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo runs one second and paints a WavePainter', (tester) async {
      await tester.pumpWidget(wrap(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
        findsOneWidget,
      );
    });
  });

  test('Tween and Curve: linear is 150 at half time, easeIn is smaller', () {
    final tween = Tween<double>(begin: 100, end: 200);
    expect(tween.transform(Curves.linear.transform(0.5)), 150);
    expect(tween.transform(Curves.easeIn.transform(0.5)), lessThan(150));
  });
}
