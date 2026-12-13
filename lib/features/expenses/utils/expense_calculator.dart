import '../../budget/data/sample_budget_data.dart';
import '../../budget/utils/budget_calculator.dart';
import '../models/expense_models.dart';

class ExpenseCalculator {
  ExpenseCalculator._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static List<BudgetExpense> filterExpenses({
    required List<BudgetExpense> expenses,
    required DateTime referenceDate,
    ExpenseDateFilter dateFilter = ExpenseDateFilter.all,
    ExpenseCategory? categoryFilter,
    String searchQuery = '',
  }) {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    final filtered = expenses.where((expense) {
      if (categoryFilter != null && expense.category != categoryFilter) {
        return false;
      }

      switch (dateFilter) {
        case ExpenseDateFilter.all:
          break;
        case ExpenseDateFilter.today:
          if (!BudgetCalculator.isSameCalendarDay(expense.date, referenceDate)) {
            return false;
          }
        case ExpenseDateFilter.thisWeek:
          if (!BudgetCalculator.isInSameWeek(expense.date, referenceDate)) {
            return false;
          }
        case ExpenseDateFilter.thisMonth:
          if (!BudgetCalculator.isInSameMonth(expense.date, referenceDate)) {
            return false;
          }
      }

      if (normalizedQuery.isNotEmpty) {
        final inTitle = expense.title.toLowerCase().contains(normalizedQuery);
        final inCategory =
            expense.category.label.toLowerCase().contains(normalizedQuery);
        final inNote =
            expense.note?.toLowerCase().contains(normalizedQuery) ?? false;
        if (!inTitle && !inCategory && !inNote) {
          return false;
        }
      }

      return true;
    }).toList();

    filtered.sort((a, b) => dateOnly(b.date).compareTo(dateOnly(a.date)));
    return filtered;
  }

  static String formatGroupDateLabel(DateTime date, DateTime referenceDate) {
    final today = dateOnly(referenceDate);
    final target = dateOnly(date);
    final diffDays = today.difference(target).inDays;
    final shortMonthDay =
        '${SampleBudgetData.monthShortName(target.month)} ${target.day}';

    if (diffDays == 0) {
      return 'Today · $shortMonthDay';
    }
    if (diffDays == 1) {
      return 'Yesterday · $shortMonthDay';
    }
    if (target.year == today.year) {
      return shortMonthDay;
    }
    return '$shortMonthDay, ${target.year}';
  }

  static List<ExpenseDateGroup> groupExpensesByDate(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    final buckets = <DateTime, List<BudgetExpense>>{};

    for (final expense in expenses) {
      final key = dateOnly(expense.date);
      buckets.putIfAbsent(key, () => <BudgetExpense>[]).add(expense);
    }

    final sortedDates = buckets.keys.toList()..sort((a, b) => b.compareTo(a));

    return sortedDates.map((day) {
      final items = buckets[day]!;
      final dayTotal = BudgetCalculator.calculateTotalSpending(items);
      return ExpenseDateGroup(
        date: day,
        label: formatGroupDateLabel(day, referenceDate),
        expenses: items,
        dayTotal: dayTotal,
      );
    }).toList();
  }

  static double calculateDailySpending(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    final todayItems = BudgetCalculator.filterDailyExpenses(
      expenses,
      referenceDate,
    );
    return BudgetCalculator.calculateTotalSpending(todayItems);
  }

  static int countDailyExpenses(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    return BudgetCalculator.filterDailyExpenses(
      expenses,
      referenceDate,
    ).length;
  }

  static double calculateMonthlySpending(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    final monthItems = BudgetCalculator.filterMonthlyExpenses(
      expenses,
      referenceDate,
    );
    return BudgetCalculator.calculateTotalSpending(monthItems);
  }

  static int countMonthlyExpenses(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    return BudgetCalculator.filterMonthlyExpenses(
      expenses,
      referenceDate,
    ).length;
  }

  static ExpenseSummaryMetrics summarizeMetrics({
    required List<BudgetExpense> allExpenses,
    required List<BudgetExpense> filteredExpenses,
    required DateTime referenceDate,
  }) {
    final dailyItems = BudgetCalculator.filterDailyExpenses(
      allExpenses,
      referenceDate,
    );
    final monthlyItems = BudgetCalculator.filterMonthlyExpenses(
      allExpenses,
      referenceDate,
    );

    return ExpenseSummaryMetrics(
      dailyTotal: BudgetCalculator.calculateTotalSpending(dailyItems),
      dailyCount: dailyItems.length,
      monthlyTotal: BudgetCalculator.calculateTotalSpending(monthlyItems),
      monthlyCount: monthlyItems.length,
      filteredTotal: BudgetCalculator.calculateTotalSpending(filteredExpenses),
      filteredCount: filteredExpenses.length,
      categorySummaries: BudgetCalculator.calculateCategoryBreakdown(
        filteredExpenses,
      ),
    );
  }
}
