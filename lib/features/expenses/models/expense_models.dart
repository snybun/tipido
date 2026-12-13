import '../../budget/models/budget_models.dart';

export '../../budget/models/budget_models.dart'
    show BudgetExpense, CategorySpend, ExpenseCategory;

enum ExpenseDateFilter {
  all,
  today,
  thisWeek,
  thisMonth;

  String get label {
    switch (this) {
      case ExpenseDateFilter.all:
        return 'All';
      case ExpenseDateFilter.today:
        return 'Today';
      case ExpenseDateFilter.thisWeek:
        return 'This Week';
      case ExpenseDateFilter.thisMonth:
        return 'This Month';
    }
  }
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;
}

class ExpenseDateGroup {
  const ExpenseDateGroup({
    required this.date,
    required this.label,
    required this.expenses,
    required this.dayTotal,
  });

  final DateTime date;
  final String label;
  final List<BudgetExpense> expenses;
  final double dayTotal;
}

class ExpenseValidationResult {
  const ExpenseValidationResult({
    this.titleError,
    this.amountError,
    this.dateError,
  });

  final String? titleError;
  final String? amountError;
  final String? dateError;

  bool get isValid =>
      titleError == null && amountError == null && dateError == null;
}

class ExpenseSummaryMetrics {
  const ExpenseSummaryMetrics({
    required this.dailyTotal,
    required this.dailyCount,
    required this.monthlyTotal,
    required this.monthlyCount,
    required this.filteredTotal,
    required this.filteredCount,
    required this.categorySummaries,
  });

  final double dailyTotal;
  final int dailyCount;
  final double monthlyTotal;
  final int monthlyCount;
  final double filteredTotal;
  final int filteredCount;
  final List<CategorySpend> categorySummaries;
}
