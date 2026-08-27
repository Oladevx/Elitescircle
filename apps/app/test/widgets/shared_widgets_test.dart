import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';

Widget createTestWrapper(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('Design System Shared Widgets Tests', () {
    testWidgets('ECButton renders label and handles tap event', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        createTestWrapper(
          ECButton(
            label: 'Enroll in Program',
            onPressed: () {
              tapped = true;
            },
          ),
        ),
      );

      expect(find.text('Enroll in Program'), findsOneWidget);
      await tester.tap(find.byType(ECButton));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('ECButton shows loading indicator when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWrapper(
          ECButton(
            label: 'Processing...',
            isLoading: true,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('ECEmptyState displays title, message and fires action callback', (WidgetTester tester) async {
      bool actionTriggered = false;

      await tester.pumpWidget(
        createTestWrapper(
          ECEmptyState(
            title: 'No Cohorts Found',
            message: 'You have not enrolled in any fellowship cohorts yet.',
            actionLabel: 'Browse Mentors',
            onAction: () {
              actionTriggered = true;
            },
          ),
        ),
      );

      expect(find.text('No Cohorts Found'), findsOneWidget);
      expect(find.text('You have not enrolled in any fellowship cohorts yet.'), findsOneWidget);
      expect(find.text('Browse Mentors'), findsOneWidget);

      await tester.tap(find.text('Browse Mentors'));
      await tester.pumpAndSettle();

      expect(actionTriggered, isTrue);
    });

    testWidgets('ECBadge renders label accurately with variant', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWrapper(
          const ECBadge(
            label: 'VERIFIED MENTOR',
            variant: ECBadgeVariant.success,
          ),
        ),
      );

      expect(find.text('VERIFIED MENTOR'), findsOneWidget);
    });

    testWidgets('ECCard wraps children and supports tap callbacks', (WidgetTester tester) async {
      bool cardTapped = false;

      await tester.pumpWidget(
        createTestWrapper(
          ECCard(
            onTap: () {
              cardTapped = true;
            },
            child: const Text('Spiritual Mentorship Cohort 2026'),
          ),
        ),
      );

      expect(find.text('Spiritual Mentorship Cohort 2026'), findsOneWidget);
      await tester.tap(find.byType(ECCard));
      await tester.pumpAndSettle();

      expect(cardTapped, isTrue);
    });
  });
}
