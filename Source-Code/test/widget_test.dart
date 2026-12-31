import 'package:flutter_test/flutter_test.dart';

import 'package:budget_heaven/app.dart';

void main() {
  testWidgets('Budget Heaven app shell renders navigation', (tester) async {
    await tester.pumpWidget(const BudgetHeavenApp());
    expect(find.text('Budget Heaven'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Budgets'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
  });
}
