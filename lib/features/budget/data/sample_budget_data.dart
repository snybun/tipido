import '../models/budget_models.dart';

/// Temporary sample budget plan and expense history for Phase 07.
/// All totals, remaining balances, progress bars, and alerts are calculated
/// dynamically from these records (and any new expenses the user adds).
class SampleBudgetData {
  SampleBudgetData._();

  static const BudgetPlan defaultPlan = BudgetPlan(
    dailyLimit: 600,
    weeklyLimit: 3500,
    monthlyLimit: 12000,
    remindersEnabled: true,
    reminderThresholdPercent: 80,
  );

  static List<BudgetExpense> initialExpenses(DateTime referenceDate) {
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );

    DateTime daysAgo(int days) => today.subtract(Duration(days: days));

    DateTime sameMonthDay(int day) {
      final clampedDay = day < 1 ? 1 : day;
      final candidate = DateTime(today.year, today.month, clampedDay);
      if (candidate.isAfter(today)) {
        return today;
      }
      return candidate;
    }

    DateTime monthsAgo(int months, {int day = 15}) {
      final targetMonth = DateTime(today.year, today.month - months, 1);
      final lastDay = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
      return DateTime(
        targetMonth.year,
        targetMonth.month,
        day > lastDay ? lastDay : day,
      );
    }

    final expenses = <BudgetExpense>[
      // Today's sample expenses (affect Daily, Weekly, and Monthly)
      BudgetExpense(
        id: 'exp-today-1',
        title: 'Fresh Market Groceries',
        amount: 245,
        category: ExpenseCategory.groceries,
        date: today,
        note: 'Sample rice and vegetables',
      ),
      BudgetExpense(
        id: 'exp-today-2',
        title: '1L Milk & Coffee',
        amount: 140,
        category: ExpenseCategory.beverages,
        date: today,
        note: 'Sample morning essentials',
      ),
      // Earlier this week (only within current week if weekday > 1)
      if (today.weekday > 1)
        BudgetExpense(
          id: 'exp-week-1',
          title: 'Weekly Pantry Refill',
          amount: 1260,
          category: ExpenseCategory.groceries,
          date: daysAgo(1),
          note: 'Sample cooking oil and pantry staples',
        ),
      if (today.weekday > 2)
        BudgetExpense(
          id: 'exp-week-2',
          title: 'Laundry & Dish Soap',
          amount: 420,
          category: ExpenseCategory.cleaning,
          date: daysAgo(2),
          note: 'Sample cleaning essentials',
        ),
      // Earlier in the current month (outside today/week when day > 7)
      if (today.day > 7)
        BudgetExpense(
          id: 'exp-month-1',
          title: 'Monthly Rice & Dry Goods',
          amount: 2850,
          category: ExpenseCategory.groceries,
          date: sameMonthDay(2),
          note: 'Sample bulk monthly stock',
        ),
      if (today.day > 8)
        BudgetExpense(
          id: 'exp-month-2',
          title: 'Personal Care & Toiletries',
          amount: 1480,
          category: ExpenseCategory.personalCare,
          date: sameMonthDay(4),
          note: 'Sample toiletries pack',
        ),
      if (today.day > 9)
        BudgetExpense(
          id: 'exp-month-3',
          title: 'Household Supplies & Snacks',
          amount: 2025,
          category: ExpenseCategory.household,
          date: sameMonthDay(6),
          note: 'Sample home items',
        ),
      // Past 5 months sample history for the 6-month chart
      BudgetExpense(
        id: 'exp-prev-1',
        title: 'Previous Month Household Groceries',
        amount: 8900,
        category: ExpenseCategory.groceries,
        date: monthsAgo(1, day: 14),
      ),
      BudgetExpense(
        id: 'exp-prev-2',
        title: 'Two Months Ago Essentials',
        amount: 10600,
        category: ExpenseCategory.household,
        date: monthsAgo(2, day: 12),
      ),
      BudgetExpense(
        id: 'exp-prev-3',
        title: 'Three Months Ago Groceries',
        amount: 8100,
        category: ExpenseCategory.groceries,
        date: monthsAgo(3, day: 10),
      ),
      BudgetExpense(
        id: 'exp-prev-4',
        title: 'Four Months Ago Pantry & Supplies',
        amount: 9500,
        category: ExpenseCategory.foodSnacks,
        date: monthsAgo(4, day: 16),
      ),
      BudgetExpense(
        id: 'exp-prev-5',
        title: 'Five Months Ago Monthly Basics',
        amount: 7400,
        category: ExpenseCategory.groceries,
        date: monthsAgo(5, day: 18),
      ),
    ];

    return expenses;
  }

  static String formatPeso(double amount) {
    final isNegative = amount < 0;
    final whole = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[i]);
    }
    return isNegative ? '-₱$buffer' : '₱$buffer';
  }

  static String formatCompactPeso(double amount) {
    if (amount >= 1000) {
      final thousands = amount / 1000;
      final formatted = thousands == thousands.roundToDouble()
          ? thousands.toStringAsFixed(0)
          : thousands.toStringAsFixed(1);
      return '${formatted}k';
    }
    return amount.round().toString();
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdayNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String monthShortName(int month) => _monthNames[(month - 1) % 12];

  static String weekdayShortName(int weekday) =>
      _weekdayNames[(weekday - 1) % 7];

  static String formatShortDate(DateTime date, DateTime referenceDate) {
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) {
      return 'Today';
    }
    if (diffDays == 1) {
      return 'Yesterday';
    }
    return '${monthShortName(date.month)} ${date.day}';
  }
}
