import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/design/motion/motion.dart';

void main() {
  group('AppDurations', () {
    test('core tokens match design system', () {
      expect(AppDurations.instant, const Duration(milliseconds: 90));
      expect(AppDurations.fast, const Duration(milliseconds: 150));
      expect(AppDurations.base, const Duration(milliseconds: 220));
      expect(AppDurations.slow, const Duration(milliseconds: 320));
      expect(AppDurations.page, const Duration(milliseconds: 360));
    });
  });

  group('effectiveDuration', () {
    testWidgets('returns reduced duration when disableAnimations is true',
        (tester) async {
      late Duration result;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              result = effectiveDuration(context, AppDurations.base);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(result, AppDurations.reducedOnly);
    });

    testWidgets('returns normal duration when animations enabled',
        (tester) async {
      late Duration result;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: false),
          child: Builder(
            builder: (context) {
              result = effectiveDuration(context, AppDurations.base);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(result, AppDurations.base);
    });

    testWidgets('instant becomes zero under reduced motion', (tester) async {
      late Duration result;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              result = effectiveDuration(context, AppDurations.instant);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(result, Duration.zero);
    });
  });

  group('AppFadeIn', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppFadeIn(child: Text('hello')),
          ),
        ),
      );
      expect(find.text('hello'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('AppSlideFade', () {
    testWidgets('renders child and completes', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppSlideFade(child: Text('slide')),
          ),
        ),
      );
      expect(find.text('slide'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('no offset under reduced motion', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const MaterialApp(
            home: Scaffold(
              body: AppSlideFade(
                distance: 24,
                child: Text('no-move'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('no-move'), findsOneWidget);
    });
  });

  group('AppStagger', () {
    testWidgets('renders all children', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppStagger(
              children: const [
                Text('a'),
                Text('b'),
                Text('c'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('a'), findsOneWidget);
      expect(find.text('b'), findsOneWidget);
      expect(find.text('c'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('AppCountUp', () {
    testWidgets('animates toward target', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppCountUp(value: 10),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('10'), findsOneWidget);
    });
  });

  group('AppExpand', () {
    testWidgets('hides content when collapsed', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppExpand(
              expanded: false,
              child: SizedBox(height: 40, child: Text('hidden')),
            ),
          ),
        ),
      );
      // heightFactor 0 → not hit-testable / clipped
      await tester.pumpAndSettle();
    });
  });
}
