import 'package:material_ui/material_ui.dart';

enum BudgetPeriod {
  daily,
  weekly,
  monthly;

  String get label {
    switch (this) {
      case BudgetPeriod.daily:
        return 'Daily';
      case BudgetPeriod.weekly:
        return 'Weekly';
      case BudgetPeriod.monthly:
        return 'Monthly';
    }
  }

  String get availableBudgetLabel {
    switch (this) {
      case BudgetPeriod.daily:
        return 'Available Daily Budget';
      case BudgetPeriod.weekly:
        return 'Available Weekly Budget';
      case BudgetPeriod.monthly:
        return 'Available Monthly Budget';
    }
  }

  String get historyTitle {
    switch (this) {
      case BudgetPeriod.daily:
        return 'Daily Spending';
      case BudgetPeriod.weekly:
        return 'Weekly Spending';
      case BudgetPeriod.monthly:
        return 'Monthly Spending';
    }
  }
}

enum ExpenseCategory {
  groceries,
  beverages,
  foodSnacks,
  personalCare,
  household,
  schoolSupplies,
  cleaning,
  other;

  String get label {
    switch (this) {
      case ExpenseCategory.groceries:
        return 'Groceries';
      case ExpenseCategory.beverages:
        return 'Beverages';
      case ExpenseCategory.foodSnacks:
        return 'Food & Snacks';
      case ExpenseCategory.personalCare:
        return 'Personal Care';
      case ExpenseCategory.household:
        return 'Household';
      case ExpenseCategory.schoolSupplies:
        return 'School Supplies';
      case ExpenseCategory.cleaning:
        return 'Cleaning';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.groceries:
        return Icons.shopping_basket_outlined;
      case ExpenseCategory.beverages:
        return Icons.local_cafe_outlined;
      case ExpenseCategory.foodSnacks:
        return Icons.restaurant_outlined;
      case ExpenseCategory.personalCare:
        return Icons.spa_outlined;
      case ExpenseCategory.household:
        return Icons.home_outlined;
      case ExpenseCategory.schoolSupplies:
        return Icons.menu_book_outlined;
      case ExpenseCategory.cleaning:
        return Icons.cleaning_services_outlined;
      case ExpenseCategory.other:
        return Icons.receipt_long_outlined;
    }
  }
}

enum BudgetLimitStatus {
  noBudget,
  onTrack,
  nearLimit,
  overBudget,
}

enum BudgetReminderLevel {
  info,
  warning,
  danger,
}

class BudgetExpense {
  const BudgetExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;

  BudgetExpense copyWith({
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
    bool clearNote = false,
  }) {
    return BudgetExpense(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: clearNote ? null : (note ?? this.note),
    );
  }
}

class BudgetPlan {
  const BudgetPlan({
    this.dailyLimit,
    this.weeklyLimit,
    this.monthlyLimit,
    this.remindersEnabled = true,
    this.reminderThresholdPercent = 80,
  });

  final double? dailyLimit;
  final double? weeklyLimit;
  final double? monthlyLimit;
  final bool remindersEnabled;
  final int reminderThresholdPercent;

  static const empty = BudgetPlan(
    dailyLimit: null,
    weeklyLimit: null,
    monthlyLimit: null,
    remindersEnabled: true,
    reminderThresholdPercent: 80,
  );

  double? limitFor(BudgetPeriod period) {
    switch (period) {
      case BudgetPeriod.daily:
        return dailyLimit;
      case BudgetPeriod.weekly:
        return weeklyLimit;
      case BudgetPeriod.monthly:
        return monthlyLimit;
    }
  }

  bool get hasAnyBudget =>
      (dailyLimit != null && dailyLimit! > 0) ||
      (weeklyLimit != null && weeklyLimit! > 0) ||
      (monthlyLimit != null && monthlyLimit! > 0);

  BudgetPlan withLimit(BudgetPeriod period, double? limit) {
    final normalized = (limit != null && limit > 0) ? limit : null;
    switch (period) {
      case BudgetPeriod.daily:
        return BudgetPlan(
          dailyLimit: normalized,
          weeklyLimit: weeklyLimit,
          monthlyLimit: monthlyLimit,
          remindersEnabled: remindersEnabled,
          reminderThresholdPercent: reminderThresholdPercent,
        );
      case BudgetPeriod.weekly:
        return BudgetPlan(
          dailyLimit: dailyLimit,
          weeklyLimit: normalized,
          monthlyLimit: monthlyLimit,
          remindersEnabled: remindersEnabled,
          reminderThresholdPercent: reminderThresholdPercent,
        );
      case BudgetPeriod.monthly:
        return BudgetPlan(
          dailyLimit: dailyLimit,
          weeklyLimit: weeklyLimit,
          monthlyLimit: normalized,
          remindersEnabled: remindersEnabled,
          reminderThresholdPercent: reminderThresholdPercent,
        );
    }
  }

  BudgetPlan copyWithReminders({
    bool? remindersEnabled,
    int? reminderThresholdPercent,
  }) {
    return BudgetPlan(
      dailyLimit: dailyLimit,
      weeklyLimit: weeklyLimit,
      monthlyLimit: monthlyLimit,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderThresholdPercent:
          reminderThresholdPercent ?? this.reminderThresholdPercent,
    );
  }
}

class CategorySpend {
  const CategorySpend({
    required this.category,
    required this.amount,
    required this.shareRatio,
    required this.transactionCount,
  });

  final ExpenseCategory category;
  final double amount;
  final double shareRatio;
  final int transactionCount;
}

class BudgetHistoryBar {
  const BudgetHistoryBar({
    required this.label,
    required this.amount,
    required this.isCurrent,
  });

  final String label;
  final double amount;
  final bool isCurrent;
}

class BudgetPeriodSummary {
  const BudgetPeriodSummary({
    required this.period,
    required this.limit,
    required this.totalExpenses,
    required this.remainingBalance,
    required this.usedRatio,
    required this.usedPercent,
    required this.overBudgetAmount,
    required this.status,
    required this.timeRemainingLabel,
    required this.windowLabel,
    required this.expenseCount,
  });

  final BudgetPeriod period;
  final double? limit;
  final double totalExpenses;
  final double? remainingBalance;
  final double usedRatio;
  final int usedPercent;
  final double overBudgetAmount;
  final BudgetLimitStatus status;
  final String timeRemainingLabel;
  final String windowLabel;
  final int expenseCount;

  bool get hasBudget => limit != null && limit! > 0;
  bool get isOverBudget => status == BudgetLimitStatus.overBudget;
}

class BudgetReminder {
  const BudgetReminder({
    required this.period,
    required this.title,
    required this.message,
    required this.level,
  });

  final BudgetPeriod period;
  final String title;
  final String message;
  final BudgetReminderLevel level;
}
