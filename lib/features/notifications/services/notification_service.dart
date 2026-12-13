import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../core/services/firebase_setup.dart';
import '../../budget/state/budget_store.dart';
import '../../shopping_list/state/shopping_list_store.dart';
import '../models/notification_models.dart';
import '../state/notification_store.dart';

/// Firebase-ready contract for local in-app and FCM push notifications.
abstract class NotificationService {
  bool get isPushConfigured;

  String get pushStatusMessage;

  Future<bool> initializePushChannel();

  Future<String?> fetchDeviceToken();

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
      FirebaseSetup.isMessagingAvailable && _pushInitialized;

  @override
  String get pushStatusMessage => isPushConfigured
      ? 'Firebase Cloud Messaging push notifications connected.'
      : 'In-app alerts are active. Add Firebase config files to activate FCM push delivery.';

  @override
  Future<bool> initializePushChannel() async {
    if (!FirebaseSetup.isMessagingAvailable) {
      _pushInitialized = false;
      return false;
    }
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      _pushInitialized =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      if (_pushInitialized) {
        await FirebaseMessaging.instance.register();
      }
      return _pushInitialized;
    } catch (_) {
      _pushInitialized = false;
      return false;
    }
  }

  @override
  Future<String?> fetchDeviceToken() async {
    if (!FirebaseSetup.isMessagingAvailable) {
      return null;
    }
    try {
      await FirebaseMessaging.instance.register();
      return await FirebaseMessaging.instance.onRegistered.first.timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {
      return null;
    }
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
