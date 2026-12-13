import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_routes.dart';
import '../../budget/state/budget_store.dart';
import '../../shopping_list/state/shopping_list_store.dart';
import '../models/notification_models.dart';
import '../utils/notification_generator.dart';

class NotificationStore extends ChangeNotifier {
  NotificationStore({
    List<AppNotification>? initialNotifications,
    NotificationPreferences? initialPreferences,
    DateTime? referenceDate,
  })  : _referenceDate = referenceDate ?? DateTime.now(),
        _preferences = initialPreferences ?? const NotificationPreferences(),
        _notifications = List<AppNotification>.from(
          initialNotifications ??
              [
                AppNotification(
                  id: 'notif-welcome',
                  dedupeKey: 'announcement:welcome-v1',
                  type: NotificationType.announcement,
                  severity: NotificationSeverity.info,
                  title: 'Welcome to Tipido',
                  message:
                      'Compare sample store prices, plan your shopping list, and keep daily and monthly budgets on track.',
                  createdAt: referenceDate ?? DateTime.now(),
                  isRead: false,
                  actionLabel: 'Explore Products',
                  actionRoute: AppRoutes.explore,
                ),
              ],
        );

  final DateTime _referenceDate;
  NotificationPreferences _preferences;
  final List<AppNotification> _notifications;
  final Set<String> _dismissedKeys = {};

  DateTime get referenceDate => _referenceDate;
  NotificationPreferences get preferences => _preferences;

  List<AppNotification> get allNotifications =>
      List.unmodifiable(_notifications);

  List<AppNotification> get enabledNotifications => _notifications
      .where((item) => _preferences.isEnabledFor(item.type))
      .toList();

  int get unreadCount =>
      enabledNotifications.where((item) => !item.isRead).length;

  List<AppNotification> filtered({
    NotificationType? typeFilter,
    bool unreadOnly = false,
  }) {
    final matches = enabledNotifications.where((item) {
      if (typeFilter != null && item.type != typeFilter) {
        return false;
      }
      if (unreadOnly && item.isRead) {
        return false;
      }
      return true;
    }).toList();

    matches.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matches;
  }

  /// Inserts or updates a notification by [AppNotification.dedupeKey] so
  /// repeated triggers never produce duplicate alerts.
  bool upsertNotification(AppNotification incoming) {
    if (_dismissedKeys.contains(incoming.dedupeKey)) {
      return false;
    }

    final index = _notifications.indexWhere(
      (item) => item.dedupeKey == incoming.dedupeKey,
    );

    if (index == -1) {
      _notifications.insert(0, incoming);
      notifyListeners();
      return true;
    }

    final existing = _notifications[index];
    if (existing.title == incoming.title &&
        existing.message == incoming.message &&
        existing.severity == incoming.severity) {
      return false;
    }

    _notifications[index] = existing.copyWith(
      title: incoming.title,
      message: incoming.message,
      severity: incoming.severity,
      createdAt: incoming.createdAt,
    );
    notifyListeners();
    return true;
  }

  /// Syncs a category of generated app-event notifications while avoiding
  /// duplicates and removing stale alerts whose condition has resolved.
  void replaceGeneratedGroup({
    required String dedupePrefix,
    required List<AppNotification> generated,
    bool notify = true,
  }) {
    var changed = false;
    final activeKeys = generated.map((item) => item.dedupeKey).toSet();

    final beforeLen = _notifications.length;
    _notifications.removeWhere(
      (item) =>
          item.dedupeKey.startsWith(dedupePrefix) &&
          !activeKeys.contains(item.dedupeKey),
    );
    if (_notifications.length != beforeLen) {
      changed = true;
    }

    for (final incoming in generated) {
      if (_dismissedKeys.contains(incoming.dedupeKey)) {
        continue;
      }
      final index = _notifications.indexWhere(
        (item) => item.dedupeKey == incoming.dedupeKey,
      );
      if (index == -1) {
        _notifications.insert(0, incoming);
        changed = true;
      } else {
        final existing = _notifications[index];
        if (existing.title != incoming.title ||
            existing.message != incoming.message ||
            existing.severity != incoming.severity) {
          _notifications[index] = existing.copyWith(
            title: incoming.title,
            message: incoming.message,
            severity: incoming.severity,
            createdAt: incoming.createdAt,
          );
          changed = true;
        }
      }
    }

    if (changed && notify) {
      notifyListeners();
    }
  }

  void updatePreferences(NotificationPreferences updated) {
    _preferences = updated;
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || _notifications[index].isRead) {
      return;
    }
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAsUnread(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || !_notifications[index].isRead) {
      return;
    }
    _notifications[index] = _notifications[index].copyWith(isRead: false);
    notifyListeners();
  }

  void toggleRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    final current = _notifications[index];
    _notifications[index] = current.copyWith(isRead: !current.isRead);
    notifyListeners();
  }

  void markAllAsRead() {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead &&
          _preferences.isEnabledFor(_notifications[i].type)) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void dismissNotification(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    _dismissedKeys.add(_notifications[index].dedupeKey);
    _notifications.removeAt(index);
    notifyListeners();
  }

  void syncBudgetNotifications(
    BudgetStore budgetStore, {
    bool notify = true,
  }) {
    final limitReminders = NotificationGenerator.buildBudgetLimitReminders(
      plan: budgetStore.plan,
      expenses: budgetStore.expenses,
      referenceDate: budgetStore.referenceDate,
    );
    replaceGeneratedGroup(
      dedupePrefix: NotificationGenerator.budgetLimitPrefix,
      generated: limitReminders,
      notify: notify,
    );

    final spendingReminders = NotificationGenerator.buildSpendingReminders(
      plan: budgetStore.plan,
      expenses: budgetStore.expenses,
      referenceDate: budgetStore.referenceDate,
    );
    replaceGeneratedGroup(
      dedupePrefix: NotificationGenerator.spendingPrefix,
      generated: spendingReminders,
      notify: notify,
    );
  }

  void syncShoppingNotifications({
    required ShoppingListStore shoppingListStore,
    required BudgetStore budgetStore,
    bool notify = true,
  }) {
    final shoppingReminders = NotificationGenerator.buildShoppingListReminders(
      items: shoppingListStore.items,
      plan: budgetStore.plan,
      expenses: budgetStore.expenses,
      referenceDate: budgetStore.referenceDate,
    );
    replaceGeneratedGroup(
      dedupePrefix: NotificationGenerator.shoppingPrefix,
      generated: shoppingReminders,
      notify: notify,
    );
  }

  void syncFromAppState({
    required BudgetStore budgetStore,
    required ShoppingListStore shoppingListStore,
    bool notify = true,
  }) {
    syncBudgetNotifications(budgetStore, notify: notify);
    syncShoppingNotifications(
      shoppingListStore: shoppingListStore,
      budgetStore: budgetStore,
      notify: notify,
    );
  }

  /// Records a verified price change update when live/updated price data arrives.
  bool recordPriceUpdate(PriceUpdateEvent event) {
    final notification = NotificationGenerator.buildPriceChangeNotification(
      event,
    );
    if (notification == null) {
      return false;
    }
    return upsertNotification(notification);
  }
}

class NotificationStoreScope extends InheritedNotifier<NotificationStore> {
  const NotificationStoreScope({
    super.key,
    required NotificationStore store,
    required super.child,
  }) : super(notifier: store);

  static NotificationStore? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<NotificationStoreScope>()
        ?.notifier;
  }

  static NotificationStore of(BuildContext context) {
    final store = maybeOf(context);
    assert(store != null, 'No NotificationStoreScope found in widget tree.');
    return store!;
  }
}
