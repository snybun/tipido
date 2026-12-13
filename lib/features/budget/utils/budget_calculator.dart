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

  static bool isInSameMonth(DateTime date, DateTime referenceDate) {
    return date.year == referenceDate.year && date.month == referenceDate.month;
  }

  static List<BudgetExpense> filterMonthlyExpenses(
    List<BudgetExpense> expenses,
    DateTime referenceDate,
  ) {
    return expenses.where((e) => isInSameMonth(e.date, referenceDate)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static String monthlyWindowLabel(DateTime referenceDate) {
    return '${SampleBudgetData.monthShortName(referenceDate.month)} ${referenceDate.year}';
  }

  static String monthlyTimeRemainingLabel(DateTime referenceDate) {
    final lastDay = DateTime(referenceDate.year, referenceDate.month + 1, 0).day;
    final daysLeft = lastDay - referenceDate.day;
    if (daysLeft <= 0) {
      return 'Last day this month';
    }
    return '$daysLeft day${daysLeft == 1 ? '' : 's'} left';
  }

  static List<BudgetHistoryBar> buildMonthlyHistoryBars(
    List<BudgetExpense> expenses,
    DateTime referenceDate, {
    int months = 6,
  }) {
    final bars = <BudgetHistoryBar>[];
    for (var offset = months - 1; offset >= 0; offset--) {
      final monthDate = DateTime(
        referenceDate.year,
        referenceDate.month - offset,
        1,
      );
      final total = expenses
          .where((e) => isInSameMonth(e.date, monthDate))
          .fold<double>(0, (sum, e) => sum + e.amount);
      bars.add(
        BudgetHistoryBar(
          label: SampleBudgetData.monthShortName(monthDate.month),
          amount: total,
          isCurrent: offset == 0,
        ),
      );
    }
    return bars;
  }

  static List<BudgetExpense> filterExpensesForPeriod(
    List<BudgetExpense> expenses,
    BudgetPeriod period,
    DateTime referenceDate,
  ) {
    switch (period) {
      case BudgetPeriod.daily:
        return filterDailyExpenses(expenses, referenceDate);
      case BudgetPeriod.weekly:
        return filterWeeklyExpenses(expenses, referenceDate);
      case BudgetPeriod.monthly:
        return filterMonthlyExpenses(expenses, referenceDate);
    }
  }

  static String windowLabelForPeriod(
    BudgetPeriod period,
    DateTime referenceDate,
  ) {
    switch (period) {
      case BudgetPeriod.daily:
        return dailyWindowLabel(referenceDate);
      case BudgetPeriod.weekly:
        return weeklyWindowLabel(referenceDate);
      case BudgetPeriod.monthly:
        return monthlyWindowLabel(referenceDate);
    }
  }

  static String timeRemainingForPeriod(
    BudgetPeriod period,
    DateTime referenceDate,
  ) {
    switch (period) {
      case BudgetPeriod.daily:
        return dailyTimeRemainingLabel();
      case BudgetPeriod.weekly:
        return weeklyTimeRemainingLabel(referenceDate);
      case BudgetPeriod.monthly:
        return monthlyTimeRemainingLabel(referenceDate);
    }
  }

  static List<BudgetHistoryBar> buildHistoryBarsForPeriod(
    List<BudgetExpense> expenses,
    BudgetPeriod period,
    DateTime referenceDate,
  ) {
    switch (period) {
      case BudgetPeriod.daily:
        return buildDailyHistoryBars(expenses, referenceDate);
      case BudgetPeriod.weekly:
        return buildWeeklyHistoryBars(expenses, referenceDate);
      case BudgetPeriod.monthly:
        return buildMonthlyHistoryBars(expenses, referenceDate);
    }
  }

  static double calculateTotalSpending(List<BudgetExpense> expenses) {
    return expenses.fold<double>(
      0,
      (sum, item) => item.amount > 0 ? sum + item.amount : sum,
    );
  }

  static double calculateTotalSpendingForPeriod(
    List<BudgetExpense> expenses,
    BudgetPeriod period,
    DateTime referenceDate,
  ) {
    final matching = filterExpensesForPeriod(expenses, period, referenceDate);
    return calculateTotalSpending(matching);
  }

  static List<CategorySpend> calculateCategoryBreakdown(
    List<BudgetExpense> periodExpenses,
  ) {
    final total = calculateTotalSpending(periodExpenses);
    if (total <= 0) {
      return const [];
    }

    final amounts = <ExpenseCategory, double>{};
    final counts = <ExpenseCategory, int>{};

    for (final expense in periodExpenses) {
      if (expense.amount <= 0) {
        continue;
      }
      amounts[expense.category] =
          (amounts[expense.category] ?? 0) + expense.amount;
      counts[expense.category] = (counts[expense.category] ?? 0) + 1;
    }

    final items = amounts.entries.map((entry) {
      return CategorySpend(
        category: entry.key,
        amount: entry.value,
        shareRatio: (entry.value / total).clamp(0.0, 1.0),
        transactionCount: counts[entry.key] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return items;
  }

  static double? calculateRemainingBalance({
    required double? limit,
    required double totalExpenses,
  }) {
    if (limit == null || limit <= 0) {
      return null;
    }
    return limit - totalExpenses;
  }

  static double calculateOverBudgetAmount({
    required double? limit,
    required double totalExpenses,
  }) {
    if (limit == null || limit <= 0 || totalExpenses <= limit) {
      return 0;
    }
    return totalExpenses - limit;
  }

  static double calculateUsedRatio({
    required double? limit,
    required double totalExpenses,
  }) {
    if (limit == null || limit <= 0 || totalExpenses <= 0) {
      return 0;
    }
    return (totalExpenses / limit).clamp(0.0, 1.0);
  }

  static int calculateUsedPercent({
    required double? limit,
    required double totalExpenses,
  }) {
    if (limit == null || limit <= 0 || totalExpenses <= 0) {
      return 0;
    }
    return ((totalExpenses / limit) * 100).round();
  }

  static BudgetLimitStatus evaluateLimitStatus({
    required double? limit,
    required double totalExpenses,
    int warningThresholdPercent = 80,
  }) {
    if (limit == null || limit <= 0) {
      return BudgetLimitStatus.noBudget;
    }
    if (totalExpenses > limit) {
      return BudgetLimitStatus.overBudget;
    }
    final clampedThreshold = warningThresholdPercent.clamp(1, 100);
    final usedPercent = calculateUsedPercent(
      limit: limit,
      totalExpenses: totalExpenses,
    );
    if (usedPercent >= clampedThreshold) {
      return BudgetLimitStatus.nearLimit;
    }
    return BudgetLimitStatus.onTrack;
  }

  static BudgetPeriodSummary summarizePeriod({
    required BudgetPlan plan,
    required List<BudgetExpense> expenses,
    required BudgetPeriod period,
    required DateTime referenceDate,
  }) {
    final periodExpenses = filterExpensesForPeriod(
      expenses,
      period,
      referenceDate,
    );
    final limit = plan.limitFor(period);
    final totalSpent = calculateTotalSpending(periodExpenses);
    final remaining = calculateRemainingBalance(
      limit: limit,
      totalExpenses: totalSpent,
    );
    final overAmount = calculateOverBudgetAmount(
      limit: limit,
      totalExpenses: totalSpent,
    );
    final usedRatio = calculateUsedRatio(
      limit: limit,
      totalExpenses: totalSpent,
    );
    final usedPercent = calculateUsedPercent(
      limit: limit,
      totalExpenses: totalSpent,
    );
    final status = evaluateLimitStatus(
      limit: limit,
      totalExpenses: totalSpent,
      warningThresholdPercent: plan.reminderThresholdPercent,
    );

    return BudgetPeriodSummary(
      period: period,
      limit: (limit != null && limit > 0) ? limit : null,
      totalExpenses: totalSpent,
      remainingBalance: remaining,
      usedRatio: usedRatio,
      usedPercent: usedPercent,
      overBudgetAmount: overAmount,
      status: status,
      timeRemainingLabel: timeRemainingForPeriod(period, referenceDate),
      windowLabel: windowLabelForPeriod(period, referenceDate),
      expenseCount: periodExpenses.length,
    );
  }

  static List<BudgetReminder> evaluateReminders({
    required BudgetPlan plan,
    required List<BudgetPeriodSummary> summaries,
  }) {
    if (!plan.remindersEnabled || !plan.hasAnyBudget) {
      return const [];
    }

    final reminders = <BudgetReminder>[];

    for (final summary in summaries) {
      if (!summary.hasBudget) {
        continue;
      }
      if (summary.status == BudgetLimitStatus.overBudget) {
        reminders.add(
          BudgetReminder(
            period: summary.period,
            title: '${summary.period.label} budget exceeded',
            message:
                'Spent ${SampleBudgetData.formatPeso(summary.totalExpenses)} — '
                '${SampleBudgetData.formatPeso(summary.overBudgetAmount)} over your '
                '${SampleBudgetData.formatPeso(summary.limit!)} limit.',
            level: BudgetReminderLevel.danger,
          ),
        );
      } else if (summary.status == BudgetLimitStatus.nearLimit) {
        final remaining = summary.remainingBalance ?? 0;
        reminders.add(
          BudgetReminder(
            period: summary.period,
            title: 'Approaching ${summary.period.label.toLowerCase()} limit',
            message:
                '${summary.usedPercent}% of your ${SampleBudgetData.formatPeso(summary.limit!)} '
                'budget used (${SampleBudgetData.formatPeso(remaining)} left).',
            level: BudgetReminderLevel.warning,
          ),
        );
      }
    }

    if (reminders.isEmpty) {
      reminders.add(
        BudgetReminder(
          period: BudgetPeriod.monthly,
          title: 'Budget reminders active',
          message:
              'Alerts trigger automatically at ${plan.reminderThresholdPercent}% of any daily, weekly, or monthly limit.',
          level: BudgetReminderLevel.info,
        ),
      );
    }

    return reminders;
  }
}
