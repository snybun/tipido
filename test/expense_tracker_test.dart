import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/budget/utils/budget_calculator.dart';
import 'package:tipido/features/expenses/models/expense_models.dart';
import 'package:tipido/features/expenses/utils/expense_calculator.dart';
import 'package:tipido/features/expenses/utils/expense_validators.dart';

void main() {
  // Reference date: Wednesday, Dec 16, 2026 (week: Mon Dec 14 – Sun Dec 20)
  final refDate = DateTime(2026, 12, 16);

  group('ExpenseValidators', () {
    test('validates required title, positive amount, and non-future date', () {
      expect(ExpenseValidators.validateTitle('   '), isNotNull);
      expect(ExpenseValidators.validateTitle('1L Milk'), isNull);

      expect(ExpenseValidators.validateAmount(''), isNotNull);
      expect(ExpenseValidators.validateAmount('0'), isNotNull);
      expect(ExpenseValidators.validateAmount('-50'), isNotNull);
      expect(ExpenseValidators.validateAmount('abc'), isNotNull);
      expect(ExpenseValidators.validateAmount('₱1,250.50'), isNull);
      expect(ExpenseValidators.parseAmount('₱1,250.50'), 1250.5);

      expect(
        ExpenseValidators.validateDate(DateTime(2026, 12, 17), refDate),
        isNotNull,
      );
      expect(
        ExpenseValidators.validateDate(DateTime(2026, 12, 16), refDate),
        isNull,
      );
    });
  });

  group('ExpenseCalculator', () {
    final expenses = [
      BudgetExpense(
        id: 'e1',
        title: 'Fresh Milk 1L',
        amount: 89,
        category: ExpenseCategory.beverages,
        date: DateTime(2026, 12, 16),
        note: 'Store B',
      ),
      BudgetExpense(
        id: 'e2',
        title: 'Vegetables',
        amount: 211,
        category: ExpenseCategory.groceries,
        date: DateTime(2026, 12, 16),
      ),
      BudgetExpense(
        id: 'e3',
        title: 'Cooking Oil',
        amount: 100,
        category: ExpenseCategory.groceries,
        date: DateTime(2026, 12, 15),
      ),
      BudgetExpense(
        id: 'e4',
        title: 'Early Dec Rice',
        amount: 600,
        category: ExpenseCategory.groceries,
        date: DateTime(2026, 12, 2),
      ),
      BudgetExpense(
        id: 'e5',
        title: 'November Pantry',
        amount: 2500,
        category: ExpenseCategory.household,
        date: DateTime(2026, 11, 20),
      ),
    ];

    test('calculates daily and monthly spending accurately', () {
      expect(ExpenseCalculator.calculateDailySpending(expenses, refDate), 300);
      expect(ExpenseCalculator.countDailyExpenses(expenses, refDate), 2);

      // Monthly excludes November: 89 + 211 + 100 + 600 = 1000
      expect(
        ExpenseCalculator.calculateMonthlySpending(expenses, refDate),
        1000,
      );
      expect(ExpenseCalculator.countMonthlyExpenses(expenses, refDate), 4);
    });

    test('filters by date range, category, and search query', () {
      final todayOnly = ExpenseCalculator.filterExpenses(
        expenses: expenses,
        referenceDate: refDate,
        dateFilter: ExpenseDateFilter.today,
      );
      expect(todayOnly.length, 2);

      final weekOnly = ExpenseCalculator.filterExpenses(
        expenses: expenses,
        referenceDate: refDate,
        dateFilter: ExpenseDateFilter.thisWeek,
      );
      expect(weekOnly.length, 3);

      final groceriesInMonth = ExpenseCalculator.filterExpenses(
        expenses: expenses,
        referenceDate: refDate,
        dateFilter: ExpenseDateFilter.thisMonth,
        categoryFilter: ExpenseCategory.groceries,
      );
      expect(groceriesInMonth.length, 3);

      final storeBMatch = ExpenseCalculator.filterExpenses(
        expenses: expenses,
        referenceDate: refDate,
        searchQuery: 'store b',
      );
      expect(storeBMatch.length, 1);
      expect(storeBMatch.first.id, 'e1');
    });

    test('groups expenses chronologically by date with daily subtotals', () {
      final monthItems = ExpenseCalculator.filterExpenses(
        expenses: expenses,
        referenceDate: refDate,
        dateFilter: ExpenseDateFilter.thisMonth,
      );
      final groups = ExpenseCalculator.groupExpensesByDate(monthItems, refDate);

      expect(groups.length, 3);
      expect(groups[0].label, 'Today · Dec 16');
      expect(groups[0].dayTotal, 300);
      expect(groups[0].expenses.length, 2);

      expect(groups[1].label, 'Yesterday · Dec 15');
      expect(groups[1].dayTotal, 100);

      expect(groups[2].label, 'Dec 2');
      expect(groups[2].dayTotal, 600);
    });
  });

  group('Budget synchronization without double-counting', () {
    test('create, edit, delete, and undo update budget totals cleanly', () {
      final store = BudgetStore(
        referenceDate: refDate,
        initialPlan: const BudgetPlan(
          dailyLimit: 500,
          weeklyLimit: 2000,
          monthlyLimit: 10000,
        ),
        initialExpenses: [
          BudgetExpense(
            id: 'base-1',
            title: 'Lunch',
            amount: 150,
            category: ExpenseCategory.foodSnacks,
            date: refDate,
          ),
        ],
      );

      // 1. Add expense (₱100 today) -> daily 250, monthly 250.
      store.addExpense(
        title: 'Coffee & Milk',
        amount: 100,
        category: ExpenseCategory.beverages,
        date: refDate,
      );
      expect(store.expenses.length, 2);
      var daily = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.daily,
        referenceDate: refDate,
      );
      expect(daily.totalExpenses, 250);
      expect(daily.remainingBalance, 250);

      // 2. Edit added expense in-place from ₱100 -> ₱220 (must NOT double-count!).
      final addedId = store.expenses.first.id;
      final edited = store.updateExpense(
        id: addedId,
        title: 'Coffee & Milk Pack',
        amount: 220,
        category: ExpenseCategory.groceries,
        date: refDate,
      );
      expect(edited, isTrue);
      expect(store.expenses.length, 2);
      daily = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.daily,
        referenceDate: refDate,
      );
      expect(daily.totalExpenses, 370); // 150 + 220, NOT 150 + 100 + 220
      expect(daily.remainingBalance, 130);

      // 3. Move expense date to Yesterday (Dec 15) -> leaves Daily, stays in Weekly & Monthly.
      store.updateExpense(
        id: addedId,
        title: 'Coffee & Milk Pack',
        amount: 220,
        category: ExpenseCategory.groceries,
        date: DateTime(2026, 12, 15),
      );
      daily = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.daily,
        referenceDate: refDate,
      );
      final weekly = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.weekly,
        referenceDate: refDate,
      );
      expect(daily.totalExpenses, 150);
      expect(daily.remainingBalance, 350);
      expect(weekly.totalExpenses, 370);
      expect(weekly.remainingBalance, 1630);

      // 4. Delete and test deduplicated restore (Undo).
      final removed = store.expenses.firstWhere((e) => e.id == addedId);
      store.removeExpense(addedId);
      expect(store.expenses.length, 1);
      expect(
        BudgetCalculator.summarizePeriod(
          plan: store.plan,
          expenses: store.expenses,
          period: BudgetPeriod.monthly,
          referenceDate: refDate,
        ).totalExpenses,
        150,
      );

      store.restoreExpense(removed);
      store.restoreExpense(removed); // Calling twice must NOT duplicate!
      expect(store.expenses.length, 2);
      expect(
        BudgetCalculator.summarizePeriod(
          plan: store.plan,
          expenses: store.expenses,
          period: BudgetPeriod.monthly,
          referenceDate: refDate,
        ).totalExpenses,
        370,
      );
    });
  });
}
