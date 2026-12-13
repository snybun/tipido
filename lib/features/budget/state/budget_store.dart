import 'package:material_ui/material_ui.dart';

import '../../../core/services/firestore_client.dart';
import '../../expenses/services/expense_data_service.dart';
import '../data/sample_budget_data.dart';
import '../models/budget_models.dart';
import '../services/budget_data_service.dart';

class BudgetStore extends ChangeNotifier {
  BudgetStore({
    BudgetPlan? initialPlan,
    List<BudgetExpense>? initialExpenses,
    DateTime? referenceDate,
    BudgetDataService? budgetDataService,
    ExpenseDataService? expenseDataService,
  })  : _referenceDate = _dateOnly(referenceDate ?? DateTime.now()),
        _plan = initialPlan ?? SampleBudgetData.defaultPlan,
        _budgetDataService = budgetDataService,
        _expenseDataService = expenseDataService,
        _expenses = List<BudgetExpense>.from(
          initialExpenses ??
              SampleBudgetData.initialExpenses(referenceDate ?? DateTime.now()),
        );

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  final DateTime _referenceDate;
  final BudgetDataService? _budgetDataService;
  final ExpenseDataService? _expenseDataService;
  BudgetPlan _plan;
  final List<BudgetExpense> _expenses;
  int _expenseCounter = 1;
  String? _activeUid;
  bool _isLoading = false;
  String? _errorMessage;

  DateTime get referenceDate => _referenceDate;
  BudgetPlan get plan => _plan;
  List<BudgetExpense> get expenses => List.unmodifiable(_expenses);
  String? get activeUid => _activeUid;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void bindUser(String? uid) {
    final normalized = (uid != null && uid.trim().isNotEmpty) ? uid.trim() : null;
    if (_activeUid == normalized) {
      return;
    }
    _activeUid = normalized;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadBudgetFromCloud(String uid) async {
    final budgetService = _budgetDataService;
    final expenseService = _expenseDataService;
    final canFetchBudget = budgetService != null && budgetService.isAvailable;
    final canFetchExpenses =
        expenseService != null && expenseService.isAvailable;
    if (!canFetchBudget && !canFetchExpenses) {
      return;
    }

    _activeUid = uid.trim();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (canFetchBudget) {
        final remotePlan = await budgetService.fetchBudgetPlan(_activeUid!);
        if (remotePlan != null) {
          _plan = remotePlan;
        }
      }
      if (canFetchExpenses) {
        final remoteExpenses =
            await expenseService.fetchUserExpenses(_activeUid!);
        if (remoteExpenses.isNotEmpty) {
          _expenses
            ..clear()
            ..addAll(remoteExpenses);
        }
      }
    } on FirestoreFailure catch (error) {
      _errorMessage = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearOnSignOut() {
    _activeUid = null;
    _errorMessage = null;
    _plan = SampleBudgetData.defaultPlan;
    _expenses
      ..clear()
      ..addAll(SampleBudgetData.initialExpenses(_referenceDate));
    notifyListeners();
  }

  void _persistPlanIfConnected() {
    final service = _budgetDataService;
    final uid = _activeUid;
    if (service == null || !service.isAvailable || uid == null || uid.isEmpty) {
      return;
    }
    service.saveBudgetPlan(uid: uid, plan: _plan).catchError((Object error) {
      if (error is FirestoreFailure) {
        _errorMessage = error.message;
        notifyListeners();
      }
    });
  }

  void updatePlan(BudgetPlan newPlan) {
    _plan = newPlan;
    notifyListeners();
    _persistPlanIfConnected();
  }

  void setPeriodLimit(BudgetPeriod period, double? limit) {
    _plan = _plan.withLimit(period, limit);
    notifyListeners();
    _persistPlanIfConnected();
  }

  void clearPeriodLimit(BudgetPeriod period) {
    _plan = _plan.withLimit(period, null);
    notifyListeners();
    _persistPlanIfConnected();
  }

  void clearAllBudgets() {
    _plan = BudgetPlan(
      dailyLimit: null,
      weeklyLimit: null,
      monthlyLimit: null,
      remindersEnabled: _plan.remindersEnabled,
      reminderThresholdPercent: _plan.reminderThresholdPercent,
    );
    notifyListeners();
    _persistPlanIfConnected();
  }

  void updateReminderSettings({
    bool? enabled,
    int? thresholdPercent,
  }) {
    _plan = _plan.copyWithReminders(
      remindersEnabled: enabled,
      reminderThresholdPercent: thresholdPercent,
    );
    notifyListeners();
    _persistPlanIfConnected();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
    String? note,
  }) {
    if (title.trim().isEmpty || amount <= 0) {
      return;
    }
    final expense = BudgetExpense(
      id: 'exp-user-${_expenseCounter++}',
      title: title.trim(),
      amount: amount,
      category: category,
      date: _dateOnly(date ?? _referenceDate),
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
    _expenses.insert(0, expense);
    notifyListeners();
    _persistExpenseIfConnected(expense);
  }

  void _persistExpenseIfConnected(BudgetExpense expense) {
    final service = _expenseDataService;
    final uid = _activeUid;
    if (service == null || !service.isAvailable || uid == null || uid.isEmpty) {
      return;
    }
    service.saveExpense(uid: uid, expense: expense).catchError((Object error) {
      if (error is FirestoreFailure) {
        _errorMessage = error.message;
        notifyListeners();
      }
    });
  }

  bool updateExpense({
    required String id,
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String? note,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty || amount <= 0) {
      return false;
    }
    final index = _expenses.indexWhere((item) => item.id == id);
    if (index == -1) {
      return false;
    }
    final trimmedNote = note?.trim();
    final updated = _expenses[index].copyWith(
      title: trimmed,
      amount: amount,
      category: category,
      date: _dateOnly(date),
      note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
      clearNote: trimmedNote == null || trimmedNote.isEmpty,
    );
    _expenses[index] = updated;
    notifyListeners();
    _persistExpenseIfConnected(updated);
    return true;
  }

  void removeExpense(String id) {
    final before = _expenses.length;
    _expenses.removeWhere((item) => item.id == id);
    if (_expenses.length != before) {
      notifyListeners();
      final service = _expenseDataService;
      final uid = _activeUid;
      if (service != null && service.isAvailable && uid != null && uid.isNotEmpty) {
        service.deleteExpense(uid: uid, expenseId: id).catchError((Object error) {
          if (error is FirestoreFailure) {
            _errorMessage = error.message;
            notifyListeners();
          }
        });
      }
    }
  }

  void restoreExpense(BudgetExpense expense) {
    if (_expenses.any((item) => item.id == expense.id)) {
      return;
    }
    _expenses.insert(0, expense);
    notifyListeners();
    _persistExpenseIfConnected(expense);
  }
}

class BudgetStoreScope extends InheritedNotifier<BudgetStore> {
  const BudgetStoreScope({
    super.key,
    required BudgetStore store,
    required super.child,
  }) : super(notifier: store);

  static BudgetStore? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<BudgetStoreScope>()
        ?.notifier;
  }

  static BudgetStore of(BuildContext context) {
    final store = maybeOf(context);
    assert(store != null, 'No BudgetStoreScope found in widget tree.');
    return store!;
  }
}
