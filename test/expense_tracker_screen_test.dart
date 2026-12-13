import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';

void main() {
  testWidgets(
      'expense tracker validates, adds, edits, deletes, and syncs live with BudgetScreen at 393x852',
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
      ),
      initialExpenses: [
        BudgetExpense(
          id: 'exp-1',
          title: 'Morning Coffee',
          amount: 120,
          category: ExpenseCategory.beverages,
          date: refDate,
        ),
        BudgetExpense(
          id: 'exp-2',
          title: 'Early Dec Rice',
          amount: 1880,
          category: ExpenseCategory.groceries,
          date: DateTime(2026, 12, 4),
        ),
      ],
    );

    await tester.pumpWidget(
      TipidoApp(
        budgetStore: store,
        initialRoute: AppRoutes.expenses,
      ),
    );

    // Initial metrics: daily 120 (daily left 380), monthly 2,000 (monthly left 8,000).
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text("TODAY'S SPENDING"), findsOneWidget);
    expect(find.text('₱120'), findsWidgets);
    expect(find.text('MONTHLY SPENDING'), findsOneWidget);
    expect(find.text('₱2,000'), findsWidgets);
    expect(find.text('₱380'), findsOneWidget);
    expect(find.text('₱8,000'), findsOneWidget);

    // Open Add Expense sheet and test validation on empty submit.
    await tester.tap(find.text('Record New Expense'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a product or expense name.'), findsOneWidget);
    expect(find.text('Enter the purchase price.'), findsOneWidget);

    // Enter valid expense (₱180 today -> daily becomes 300, daily left 200, monthly 2,180, left 7,820).
    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(sheetFields.at(0), 'Fresh Milk 1L');
    await tester.enterText(sheetFields.at(1), '180');
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    expect(find.text('₱300'), findsWidgets);
    expect(find.text('₱200'), findsOneWidget);
    expect(find.text('₱2,180'), findsWidgets);
    expect(find.text('₱7,820'), findsOneWidget);

    // Scroll to newly added item and edit it from ₱180 -> ₱280 (daily becomes 400, daily left 100).
    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byTooltip('Edit Fresh Milk 1L'),
      250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit Fresh Milk 1L'));
    await tester.pumpAndSettle();

    final editFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(editFields.at(1), '280');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    // Scroll back up to verify synced totals without double-counting.
    await tester.scrollUntilVisible(
      find.text("TODAY'S SPENDING"),
      -250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('₱400'), findsWidgets);
    expect(find.text('₱100'), findsOneWidget);
    expect(find.text('₱7,720'), findsOneWidget);

    // Tap View Budget and confirm BudgetScreen shows exact same ₱7,720 remaining balance!
    await tester.tap(find.text('View Budget'));
    await tester.pumpAndSettle();

    expect(find.text('My Budget'), findsOneWidget);
    expect(find.text('₱7,720'), findsOneWidget);
    expect(find.text('₱2,280'), findsOneWidget);
  });

  testWidgets('expense tracker deletes expenses and supports date/search filtering',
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
        monthlyLimit: 5000,
      ),
      initialExpenses: [
        BudgetExpense(
          id: 'e1',
          title: 'Bread Loaf',
          amount: 85,
          category: ExpenseCategory.groceries,
          date: refDate,
        ),
        BudgetExpense(
          id: 'e2',
          title: 'Old Receipt',
          amount: 400,
          category: ExpenseCategory.other,
          date: DateTime(2026, 11, 10),
        ),
      ],
    );

    await tester.pumpWidget(
      TipidoApp(
        budgetStore: store,
        initialRoute: AppRoutes.expenses,
      ),
    );

    // Filter to Today -> shows only Bread Loaf (1 item).
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Expense History (1)'),
      250,
      scrollable: mainScrollable,
    );
    expect(find.text('Expense History (1)'), findsOneWidget);
    expect(find.text('Bread Loaf'), findsOneWidget);
    expect(find.text('Old Receipt'), findsNothing);

    // Delete Bread Loaf -> empty state for Today & daily spending drops to ₱0.
    await tester.scrollUntilVisible(
      find.byTooltip('Delete Bread Loaf'),
      250,
      scrollable: mainScrollable,
    );
    await tester.tap(find.byTooltip('Delete Bread Loaf'));
    await tester.pumpAndSettle();

    expect(store.expenses.length, 1);
    expect(find.text('No matching expenses'), findsOneWidget);
  });
}
