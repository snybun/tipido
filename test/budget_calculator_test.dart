import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/budget/utils/budget_calculator.dart';

void main() {
  // Reference date: Wednesday, Dec 16, 2026 (Mon Dec 14 – Sun Dec 20).
  final refDate = DateTime(2026, 12, 16);

  const testPlan = BudgetPlan(
    dailyLimit: 500,
    weeklyLimit: 2000,
    monthlyLimit: 10000,
    remindersEnabled: true,
    reminderThresholdPercent: 80,
  );

  final sampleExpenses = [
    BudgetExpense(
      id: 'today-1',
      title: 'Milk & Bread',
      amount: 200,
      category: ExpenseCategory.groceries,
      date: DateTime(2026, 12, 16),
    ),
    BudgetExpense(
      id: 'week-1',
      title: 'Monday Market',
      amount: 900,
      category: ExpenseCategory.groceries,
      date: DateTime(2026, 12, 14),
    ),
    BudgetExpense(
      id: 'month-1',
      title: 'Early Dec Supplies',
      amount: 3500,
      category: ExpenseCategory.household,
      date: DateTime(2026, 12, 3),
    ),
    BudgetExpense(
      id: 'prev-month-1',
      title: 'November Groceries',
      amount: 7200,
      category: ExpenseCategory.groceries,
      date: DateTime(2026, 11, 18),
    ),
  ];

  group('BudgetCalculator period separation', () {
    test('calculates daily, weekly, and monthly totals independently', () {
      final daily = BudgetCalculator.summarizePeriod(
        plan: testPlan,
        expenses: sampleExpenses,
        period: BudgetPeriod.daily,
        referenceDate: refDate,
      );
      final weekly = BudgetCalculator.summarizePeriod(
        plan: testPlan,
        expenses: sampleExpenses,
        period: BudgetPeriod.weekly,
        referenceDate: refDate,
      );
      final monthly = BudgetCalculator.summarizePeriod(
        plan: testPlan,
        expenses: sampleExpenses,
        period: BudgetPeriod.monthly,
        referenceDate: refDate,
      );

      // Daily: only Dec 16 (200)
      expect(daily.totalExpenses, 200);
      expect(daily.remainingBalance, 300);
      expect(daily.usedPercent, 40);
      expect(daily.status, BudgetLimitStatus.onTrack);

      // Weekly: Dec 14 + Dec 16 (900 + 200 = 1100)
      expect(weekly.totalExpenses, 1100);
      expect(weekly.remainingBalance, 900);
      expect(weekly.usedPercent, 55);
      expect(weekly.status, BudgetLimitStatus.onTrack);

      // Monthly: Dec 3 + Dec 14 + Dec 16 (3500 + 900 + 200 = 4600; excludes Nov)
      expect(monthly.totalExpenses, 4600);
      expect(monthly.remainingBalance, 5400);
      expect(monthly.usedPercent, 46);
      expect(monthly.status, BudgetLimitStatus.onTrack);
    });

    test('updates remaining balance automatically when new expense is added', () {
      final store = BudgetStore(
        initialPlan: testPlan,
        initialExpenses: sampleExpenses,
        referenceDate: refDate,
      );

      store.addExpense(
        title: 'Dinner & Coffee',
        amount: 250,
        category: ExpenseCategory.foodSnacks,
      );

      final daily = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.daily,
        referenceDate: store.referenceDate,
      );
      final weekly = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.weekly,
        referenceDate: store.referenceDate,
      );
      final monthly = BudgetCalculator.summarizePeriod(
        plan: store.plan,
        expenses: store.expenses,
        period: BudgetPeriod.monthly,
        referenceDate: store.referenceDate,
      );

      expect(daily.totalExpenses, 450);
      expect(daily.remainingBalance, 50);
      expect(daily.usedPercent, 90);
      expect(daily.status, BudgetLimitStatus.nearLimit);

      expect(weekly.totalExpenses, 1350);
      expect(weekly.remainingBalance, 650);

      expect(monthly.totalExpenses, 4850);
      expect(monthly.remainingBalance, 5150);
    });
  });

  group('BudgetCalculator limits, categories, history, and reminders', () {
    test('detects over-budget spending and generates reminders', () {
      final store = BudgetStore(
        initialPlan: testPlan,
        initialExpenses: sampleExpenses,
        referenceDate: refDate,
      );

      // Push daily over 500 (200 + 420 = 620 -> over by 120)
      store.addExpense(
        title: 'Big Grocery Run',
        amount: 420,
        category: ExpenseCategory.groceries,
      );

      final summaries = BudgetPeriod.values
          .map(
            (p) => BudgetCalculator.summarizePeriod(
              plan: store.plan,
              expenses: store.expenses,
              period: p,
              referenceDate: refDate,
            ),
          )
          .toList();

      final daily = summaries.first;
      expect(daily.isOverBudget, isTrue);
      expect(daily.overBudgetAmount, 120);
      expect(daily.remainingBalance, -120);
      expect(daily.usedRatio, 1.0);

      final reminders = BudgetCalculator.evaluateReminders(
        plan: store.plan,
        summaries: summaries,
      );
      expect(
        reminders.any(
          (r) =>
              r.period == BudgetPeriod.daily &&
              r.level == BudgetReminderLevel.danger,
        ),
        isTrue,
      );

      // Pausing reminders returns empty list.
      store.updateReminderSettings(enabled: false);
      expect(
        BudgetCalculator.evaluateReminders(
          plan: store.plan,
          summaries: summaries,
        ),
        isEmpty,
      );
    });

    test('handles empty budget safely without division by zero', () {
      final summary = BudgetCalculator.summarizePeriod(
        plan: BudgetPlan.empty,
        expenses: sampleExpenses,
        period: BudgetPeriod.monthly,
        referenceDate: refDate,
      );

      expect(summary.hasBudget, isFalse);
      expect(summary.remainingBalance, isNull);
      expect(summary.usedRatio, 0);
      expect(summary.usedPercent, 0);
      expect(summary.status, BudgetLimitStatus.noBudget);
      expect(summary.totalExpenses, 4600);
    });

    test('groups expenses by category with accurate percentages', () {
      final monthlyExpenses = BudgetCalculator.filterMonthlyExpenses(
        sampleExpenses,
        refDate,
      );
      final categories = BudgetCalculator.calculateCategoryBreakdown(
        monthlyExpenses,
      );

      expect(categories.length, 2);
      expect(categories.first.category, ExpenseCategory.household);
      expect(categories.first.amount, 3500);
      expect(categories.last.category, ExpenseCategory.groceries);
      expect(categories.last.amount, 1100);
    });

    test('builds period history bars accurately', () {
      final dailyBars = BudgetCalculator.buildDailyHistoryBars(
        sampleExpenses,
        refDate,
      );
      expect(dailyBars.length, 7);
      expect(dailyBars.last.isCurrent, isTrue);
      expect(dailyBars.last.amount, 200);

      final monthlyBars = BudgetCalculator.buildMonthlyHistoryBars(
        sampleExpenses,
        refDate,
      );
      expect(monthlyBars.length, 6);
      expect(monthlyBars.last.label, 'Dec');
      expect(monthlyBars.last.amount, 4600);
      expect(monthlyBars[4].label, 'Nov');
      expect(monthlyBars[4].amount, 7200);
    });
  });
}
