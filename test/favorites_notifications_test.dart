import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/explore/data/sample_products_data.dart';
import 'package:tipido/features/favorites/models/favorite_product.dart';
import 'package:tipido/features/favorites/state/favorites_store.dart';
import 'package:tipido/features/notifications/models/notification_models.dart';
import 'package:tipido/features/notifications/services/notification_service.dart';
import 'package:tipido/features/notifications/state/notification_store.dart';
import 'package:tipido/features/shopping_list/models/shopping_list_models.dart';
import 'package:tipido/features/shopping_list/state/shopping_list_store.dart';

void main() {
  final refDate = DateTime(2026, 12, 16);

  group('FavoritesStore', () {
    test('saves, deduplicates, filters, sorts, and removes favorites cleanly',
        () {
      final store = FavoritesStore(initialFavorites: const []);
      final oil = SampleProductsData.products
          .firstWhere((item) => item.id == 'cooking-oil-1l');
      final rice = SampleProductsData.products
          .firstWhere((item) => item.id == 'jasmine-rice-5kg');
      final milk = SampleProductsData.products
          .firstWhere((item) => item.id == 'fresh-milk-1l');

      expect(store.toggleProduct(rice), isTrue);
      expect(store.toggleProduct(oil), isTrue);
      expect(store.toggleProduct(milk), isTrue);
      expect(store.count, 3);
      expect(store.isFavorite(oil.id), isTrue);
      expect(store.categories, containsAll(['Beverages', 'Groceries']));

      final sortedByPrice = store.filtered(
        sortOption: FavoriteSortOption.lowestPrice,
      );
      expect(sortedByPrice.last.productId, rice.id); // ₱245 highest of the 3

      final beveragesOnly = store.filtered(categoryLabel: 'Beverages');
      expect(beveragesOnly.length, 1);
      expect(beveragesOnly.first.productId, milk.id);

      // Remove and restore without duplicating.
      final removed = store.items.firstWhere((item) => item.productId == oil.id);
      store.removeFavorite(oil.id);
      expect(store.isFavorite(oil.id), isFalse);

      store.restoreFavorite(removed);
      store.restoreFavorite(removed);
      expect(store.count, 3);
    });
  });

  group('NotificationStore and LocalNotificationService', () {
    test('generates real budget, spending, and shopping alerts without duplicates or fake price alerts',
        () async {
      final budgetStore = BudgetStore(
        referenceDate: refDate,
        initialPlan: const BudgetPlan(
          dailyLimit: 300,
          weeklyLimit: 2000,
          monthlyLimit: 10000,
          remindersEnabled: true,
          reminderThresholdPercent: 80,
        ),
        initialExpenses: [
          BudgetExpense(
            id: 'e1',
            title: 'Groceries',
            amount: 350, // exceeds daily limit 300 by 50
            category: ExpenseCategory.groceries,
            date: refDate,
          ),
        ],
      );
      final shoppingStore = ShoppingListStore(
        initialItems: const [
          ShoppingListItem(
            id: 's1',
            name: '1L Milk',
            estimatedUnitPrice: 89,
            quantity: 2,
            isPurchased: false,
          ),
        ],
      );
      final notificationStore = NotificationStore(referenceDate: refDate);
      final service = LocalNotificationService(store: notificationStore);

      expect(service.isPushConfigured, isFalse);
      expect(await service.initializePushChannel(), isFalse);

      // Sync twice — must NOT produce duplicate notifications!
      service.syncAppEvents(
        budgetStore: budgetStore,
        shoppingListStore: shoppingStore,
      );
      service.syncAppEvents(
        budgetStore: budgetStore,
        shoppingListStore: shoppingStore,
      );

      final all = notificationStore.enabledNotifications;
      expect(
        all.where((n) => n.type == NotificationType.budgetLimit).length,
        1,
      );
      expect(
        all.where((n) => n.type == NotificationType.spendingReminder).length,
        1,
      );
      expect(
        all.where((n) => n.type == NotificationType.shoppingList).length,
        1,
      );
      // Zero fake price alerts!
      expect(
        all.where((n) => n.type == NotificationType.priceChange),
        isEmpty,
      );

      // Marking shopping item purchased removes the pending shopping reminder.
      shoppingStore.togglePurchased('s1');
      service.syncAppEvents(
        budgetStore: budgetStore,
        shoppingListStore: shoppingStore,
      );
      expect(
        notificationStore.enabledNotifications
            .where((n) => n.type == NotificationType.shoppingList),
        isEmpty,
      );
    });

    test('handles read status, preferences, and verified price update events',
        () async {
      final store = NotificationStore(referenceDate: refDate);
      final service = LocalNotificationService(store: store);

      // Unchanged price must NOT create an alert.
      final ignored = service.handlePriceUpdate(
        PriceUpdateEvent(
          productId: 'fresh-milk-1l',
          productName: '1L Milk',
          previousPrice: 89,
          newPrice: 89,
          storeName: 'Store B',
          updatedAt: refDate,
        ),
      );
      expect(ignored, isFalse);

      // Verified price drop creates a single deduplicated alert.
      final added = service.handlePriceUpdate(
        PriceUpdateEvent(
          productId: 'fresh-milk-1l',
          productName: '1L Milk',
          previousPrice: 95,
          newPrice: 85,
          storeName: 'Store B',
          updatedAt: refDate,
        ),
      );
      expect(added, isTrue);

      // Repeating exact same update does not create a duplicate.
      final duplicate = service.handlePriceUpdate(
        PriceUpdateEvent(
          productId: 'fresh-milk-1l',
          productName: '1L Milk',
          previousPrice: 95,
          newPrice: 85,
          storeName: 'Store B',
          updatedAt: refDate,
        ),
      );
      expect(duplicate, isFalse);
      expect(
        store.filtered(typeFilter: NotificationType.priceChange).length,
        1,
      );

      // Read/unread tracking.
      expect(store.unreadCount, 2); // welcome + price change
      store.markAllAsRead();
      expect(store.unreadCount, 0);

      // Disabling price alerts hides price notifications cleanly.
      await service.syncPreferences(
        store.preferences.copyWith(priceChangeAlertsEnabled: false),
      );
      expect(
        store.filtered(typeFilter: NotificationType.priceChange),
        isEmpty,
      );
    });
  });
}
