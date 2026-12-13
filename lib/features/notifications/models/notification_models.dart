import 'package:material_ui/material_ui.dart';

enum NotificationType {
  budgetLimit,
  spendingReminder,
  shoppingList,
  priceChange,
  announcement;

  String get label {
    switch (this) {
      case NotificationType.budgetLimit:
        return 'Budget Limit';
      case NotificationType.spendingReminder:
        return 'Spending';
      case NotificationType.shoppingList:
        return 'Shopping List';
      case NotificationType.priceChange:
        return 'Price Alert';
      case NotificationType.announcement:
        return 'Announcement';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.budgetLimit:
        return Icons.warning_amber_rounded;
      case NotificationType.spendingReminder:
        return Icons.insights_outlined;
      case NotificationType.shoppingList:
        return Icons.shopping_cart_outlined;
      case NotificationType.priceChange:
        return Icons.trending_down_rounded;
      case NotificationType.announcement:
        return Icons.campaign_outlined;
    }
  }
}

enum NotificationSeverity {
  info,
  warning,
  alert,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.dedupeKey,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.actionLabel,
    this.actionRoute,
    this.actionArgument,
  });

  final String id;
  final String dedupeKey;
  final NotificationType type;
  final NotificationSeverity severity;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? actionLabel;
  final String? actionRoute;
  final Object? actionArgument;

  AppNotification copyWith({
    String? title,
    String? message,
    NotificationSeverity? severity,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id,
      dedupeKey: dedupeKey,
      type: type,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      actionLabel: actionLabel,
      actionRoute: actionRoute,
      actionArgument: actionArgument,
    );
  }
}

class NotificationPreferences {
  const NotificationPreferences({
    this.budgetRemindersEnabled = true,
    this.spendingRemindersEnabled = true,
    this.shoppingRemindersEnabled = true,
    this.priceChangeAlertsEnabled = true,
    this.announcementsEnabled = true,
  });

  final bool budgetRemindersEnabled;
  final bool spendingRemindersEnabled;
  final bool shoppingRemindersEnabled;
  final bool priceChangeAlertsEnabled;
  final bool announcementsEnabled;

  bool isEnabledFor(NotificationType type) {
    switch (type) {
      case NotificationType.budgetLimit:
        return budgetRemindersEnabled;
      case NotificationType.spendingReminder:
        return spendingRemindersEnabled;
      case NotificationType.shoppingList:
        return shoppingRemindersEnabled;
      case NotificationType.priceChange:
        return priceChangeAlertsEnabled;
      case NotificationType.announcement:
        return announcementsEnabled;
    }
  }

  NotificationPreferences copyWith({
    bool? budgetRemindersEnabled,
    bool? spendingRemindersEnabled,
    bool? shoppingRemindersEnabled,
    bool? priceChangeAlertsEnabled,
    bool? announcementsEnabled,
  }) {
    return NotificationPreferences(
      budgetRemindersEnabled:
          budgetRemindersEnabled ?? this.budgetRemindersEnabled,
      spendingRemindersEnabled:
          spendingRemindersEnabled ?? this.spendingRemindersEnabled,
      shoppingRemindersEnabled:
          shoppingRemindersEnabled ?? this.shoppingRemindersEnabled,
      priceChangeAlertsEnabled:
          priceChangeAlertsEnabled ?? this.priceChangeAlertsEnabled,
      announcementsEnabled: announcementsEnabled ?? this.announcementsEnabled,
    );
  }
}

/// Represents a verified price update from an updated data source.
/// Price change notifications are only created when a real PriceUpdateEvent
/// with valid differing prices is reported.
class PriceUpdateEvent {
  const PriceUpdateEvent({
    required this.productId,
    required this.productName,
    required this.previousPrice,
    required this.newPrice,
    required this.storeName,
    required this.updatedAt,
  });

  final String productId;
  final String productName;
  final double previousPrice;
  final double newPrice;
  final String storeName;
  final DateTime updatedAt;

  bool get hasMeaningfulChange =>
      previousPrice > 0 && newPrice > 0 && newPrice != previousPrice;

  bool get isPriceDrop => newPrice < previousPrice;

  double get difference => (previousPrice - newPrice).abs();
}
