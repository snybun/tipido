import '../data/sample_budget_data.dart';
import '../models/budget_models.dart';

class BudgetCalculator {
  BudgetCalculator._();

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static List<BudgetExpense> filterDailyExpenses(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    final target = dateOnly(referenceDate);
    return expenses.where((e) => isSameCalendarDay(e.date, target)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static String dailyWindowLabel(DateTime referenceDate) {
    return '${SampleBudgetData.monthShortName(referenceDate.month)} ${referenceDate.day}, ${referenceDate.year}';
  }

  static String dailyTimeRemainingLabel() => 'Today';

  static List<BudgetHistoryBar> buildDailyHistoryBars(
    List<BudgetExpense> expenses,
    DateTime referenceDate, {
    int days = 7,
  }) {
    final today = dateOnly(referenceDate);
    final bars = <BudgetHistoryBar>[];
    for (var offset = days - 1; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final total = expenses
          .where((e) => isSameCalendarDay(e.date, day))
          .fold<double>(0, (sum, e) => sum + e.amount);
      bars.add(
        BudgetHistoryBar(
          label: SampleBudgetData.weekdayShortName(day.weekday),
          amount: total,
          isCurrent: offset == 0,
        ),
      );
    }
    return bars;
  }
}
