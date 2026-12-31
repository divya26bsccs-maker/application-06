import 'package:flutter_test/flutter_test.dart';

import 'package:budget_heaven/app.dart';

void main() {
  testWidgets('Onboarding shows first step and skips to main navigation', (tester) async {
    await tester.pumpWidget(const BudgetHeavenApp(initialOnboardingComplete: false));
    expect(find.text('Monthly Budget'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Budget'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('App shell renders 5 navigation tabs when onboarding is complete', (tester) async {
    await tester.pumpWidget(const BudgetHeavenApp(initialOnboardingComplete: true));
    expect(find.text('Budget Heaven'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Budget'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
