import '../../../core/services/firebase_setup.dart';
import '../../budget/state/budget_store.dart';
import '../../shopping_list/state/shopping_list_store.dart';
import '../models/notification_models.dart';
import '../state/notification_store.dart';

/// Firebase-ready contract for local in-app and future FCM push notifications.
abstract class NotificationService {
  bool get isPushConfigured;

  String get pushStatusMessage;

  Future<bool> initializePushChannel();

  Future<void> syncPreferences(NotificationPreferences preferences);

  void syncAppEvents({
    required BudgetStore budgetStore,
    required ShoppingListStore shoppingListStore,
  });

  bool handlePriceUpdate(PriceUpdateEvent event);
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    required this.store,
  });

  final NotificationStore store;
  bool _pushInitialized = false;

  @override
  bool get isPushConfigured =>
      FirebaseSetup.isInitialized && _pushInitialized;

  @override
  String get pushStatusMessage => isPushConfigured
      ? 'Firebase push notifications connected.'
      : 'In-app alerts are active. Push notifications will connect during Firebase integration.';

  @override
  Future<bool> initializePushChannel() async {
    if (!FirebaseSetup.isInitialized) {
      _pushInitialized = false;
      return false;
    }
    _pushInitialized = true;
    return true;
  }

  @override
  Future<void> syncPreferences(NotificationPreferences preferences) async {
    store.updatePreferences(preferences);
  }

  @override
  void syncAppEvents({
    required BudgetStore budgetStore,
    required ShoppingListStore shoppingListStore,
  }) {
    store.syncFromAppState(
      budgetStore: budgetStore,
      shoppingListStore: shoppingListStore,
    );
  }

  @override
  bool handlePriceUpdate(PriceUpdateEvent event) {
    if (!store.preferences.priceChangeAlertsEnabled) {
      return false;
    }
    return store.recordPriceUpdate(event);
  }
}
