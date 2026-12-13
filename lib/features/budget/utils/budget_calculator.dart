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

  static DateTime startOfWeek(DateTime date) {
    final normalized = dateOnly(date);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  static DateTime endOfWeek(DateTime date) {
    return startOfWeek(date).add(const Duration(days: 6));
  }

  static bool isInSameWeek(DateTime date, DateTime referenceDate) {
    final target = dateOnly(date);
    final weekStart = startOfWeek(referenceDate);
    final weekEnd = endOfWeek(referenceDate);
    return !target.isBefore(weekStart) && !target.isAfter(weekEnd);
  }

  static List<BudgetExpense> filterWeeklyExpenses(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    return expenses.where((e) => isInSameWeek(e.date, referenceDate)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static String weeklyWindowLabel(DateTime referenceDate) {
    final start = startOfWeek(referenceDate);
    final end = endOfWeek(referenceDate);
    return '${SampleBudgetData.monthShortName(start.month)} ${start.day} – '
        '${SampleBudgetData.monthShortName(end.month)} ${end.day}';
  }

  static String weeklyTimeRemainingLabel(DateTime referenceDate) {
    final daysLeft = endOfWeek(referenceDate).difference(dateOnly(referenceDate)).inDays;
    if (daysLeft <= 0) {
      return 'Last day this week';
    }
    return '$daysLeft day${daysLeft == 1 ? '' : 's'} left';
  }

  static List<BudgetHistoryBar> buildWeeklyHistoryBars(
    List<BudgetExpense> expenses,
    DateTime referenceDate, {
    int weeks = 6,
  }) {
    final currentWeekStart = startOfWeek(referenceDate);
    final bars = <BudgetHistoryBar>[];
    for (var offset = weeks - 1; offset >= 0; offset--) {
      final weekStart = currentWeekStart.subtract(Duration(days: offset * 7));
      final weekEnd = weekStart.add(const Duration(days: 6));
      final total = expenses
          .where((e) {
            final d = dateOnly(e.date);
            return !d.isBefore(weekStart) && !d.isAfter(weekEnd);
          })
          .fold<double>(0, (sum, e) => sum + e.amount);
      final label = offset == 0 ? 'Now' : 'W-$offset';
      bars.add(
        BudgetHistoryBar(
          label: label,
          amount: total,
          isCurrent: offset == 0,
        ),
      );
    }
    return bars;
  }
}
