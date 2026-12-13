import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';

void main() {
  testWidgets(
      'budget screen switches daily/weekly/monthly, adds expense dynamically, and triggers reminder at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final refDate = DateTime(2026, 12, 16);
    final store = BudgetStore(
      referenceDate: refDate,
      initialPlan: const BudgetPlan(
        dailyLimit: 500,
        weeklyLimit: 2500,
        monthlyLimit: 10000,
        remindersEnabled: true,
        reminderThresholdPercent: 80,
      ),
      initialExpenses: [
        BudgetExpense(
          id: 'e1',
          title: 'Morning Coffee & Milk',
          amount: 200,
          category: ExpenseCategory.beverages,
          date: DateTime(2026, 12, 16),
        ),
        BudgetExpense(
          id: 'e2',
          title: 'Monday Market',
          amount: 800,
          category: ExpenseCategory.groceries,
          date: DateTime(2026, 12, 14),
        ),
        BudgetExpense(
          id: 'e3',
          title: 'Early Dec Groceries',
          amount: 3000,
          category: ExpenseCategory.groceries,
          date: DateTime(2026, 12, 3),
        ),
      ],
    );

    await tester.pumpWidget(
      TipidoApp(
        budgetStore: store,
        initialRoute: AppRoutes.budget,
      ),
    );

    // Monthly view by default: spent 4,000 of 10,000 -> remaining 6,000.
    expect(find.text('My Budget'), findsOneWidget);
    expect(find.text('REMAINING BALANCE'), findsOneWidget);
    expect(find.text('₱6,000'), findsOneWidget);
    expect(find.text('₱4,000'), findsOneWidget);

    // Switch to Weekly: spent 1,000 of 2,500 -> remaining 1,500.
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.text('Available Weekly Budget'), findsOneWidget);
    expect(find.text('₱1,500'), findsOneWidget);
    expect(find.text('₱1,000'), findsOneWidget);

    // Switch to Daily: spent 200 of 500 -> remaining 300.
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('Available Daily Budget'), findsOneWidget);
    expect(find.text('₱300'), findsOneWidget);
    expect(find.text('₱200'), findsOneWidget);

    // Scroll to Add Expense button and add a ₱350 expense (pushing daily to ₱550 -> over by ₱50).
    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Add Expense'),
      250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Expense'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Lunch Combo');
    await tester.enterText(find.byType(TextField).at(1), '350');
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    // Scroll back up to verify automatic balance & reminder updates.
    await tester.scrollUntilVisible(
      find.text('REMAINING BALANCE'),
      -250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('-₱50'), findsWidgets);
    expect(find.text('Over by ₱50'), findsOneWidget);
    expect(find.text('Daily budget exceeded'), findsOneWidget);
  });

  testWidgets('budget screen shows empty state when no budget is created and supports editing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = BudgetStore(
      referenceDate: DateTime(2026, 12, 16),
      initialPlan: BudgetPlan.empty,
      initialExpenses: const [],
    );

    await tester.pumpWidget(
      TipidoApp(
        budgetStore: store,
        initialRoute: AppRoutes.budget,
      ),
    );

    expect(find.text('No budget created yet'), findsOneWidget);
    expect(find.text('Create Budget'), findsOneWidget);

    await tester.tap(find.text('Create Budget'));
    await tester.pumpAndSettle();

    // Fill daily, weekly, and monthly budget fields.
    await tester.enterText(find.byType(TextField).at(0), '400');
    await tester.enterText(find.byType(TextField).at(1), '2500');
    await tester.enterText(find.byType(TextField).at(2), '9000');
    await tester.tap(find.text('Save Budgets'));
    await tester.pumpAndSettle();

    expect(find.text('No budget created yet'), findsNothing);
    expect(find.text('REMAINING BALANCE'), findsOneWidget);
    expect(find.text('₱9,000'), findsWidgets);
  });
}
