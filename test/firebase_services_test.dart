import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/core/services/firebase_sync_coordinator.dart';
import 'package:tipido/core/services/firestore_client.dart';
import 'package:tipido/core/services/firestore_collections.dart';
import 'package:tipido/features/auth/models/auth_user.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/services/budget_data_service.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/compare/models/comparison_models.dart';
import 'package:tipido/features/compare/services/product_price_data_service.dart';
import 'package:tipido/features/compare/services/store_data_service.dart';
import 'package:tipido/features/compare/utils/price_comparison_calculator.dart';
import 'package:tipido/features/expenses/services/expense_data_service.dart';
import 'package:tipido/features/explore/services/product_data_service.dart';
import 'package:tipido/features/favorites/models/favorite_product.dart';
import 'package:tipido/features/favorites/services/favorites_data_service.dart';
import 'package:tipido/features/favorites/state/favorites_store.dart';
import 'package:tipido/features/notifications/models/notification_models.dart';
import 'package:tipido/features/notifications/services/notification_data_service.dart';
import 'package:tipido/features/notifications/state/notification_store.dart';
import 'package:tipido/features/profile/models/profile_models.dart';
import 'package:tipido/features/profile/services/profile_storage_service.dart';
import 'package:tipido/features/profile/services/user_data_service.dart';
import 'package:tipido/features/profile/state/profile_store.dart';
import 'package:tipido/features/shopping_list/models/shopping_list_models.dart';
import 'package:tipido/features/shopping_list/services/shopping_list_data_service.dart';
import 'package:tipido/features/shopping_list/state/shopping_list_store.dart';

class _InMemoryFirestoreClient implements FirestoreClient {
  _InMemoryFirestoreClient({this.available = true});

  final bool available;
  FirestoreFailure? simulatedError;
  final Map<String, Map<String, Map<String, dynamic>>> _db = {};

  @override
  bool get isAvailable => available;

  void _checkError() {
    if (simulatedError != null) {
      throw simulatedError!;
    }
  }

  int countInCollection(String collection) => _db[collection]?.length ?? 0;

  @override
  Future<FirestoreDocumentSnapshot?> getDocument(
    String collection,
    String docId,
  ) async {
    _checkError();
    final data = _db[collection]?[docId];
    if (data == null) {
      return null;
    }
    return FirestoreDocumentSnapshot(
      id: docId,
      data: Map<String, dynamic>.from(data),
    );
  }

  @override
  Future<void> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    _checkError();
    final col = _db.putIfAbsent(collection, () => {});
    if (merge && col.containsKey(docId)) {
      col[docId] = {
        ...col[docId]!,
        ...data,
      };
    } else {
      col[docId] = Map<String, dynamic>.from(data);
    }
  }

  @override
  Future<void> updateDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    _checkError();
    final col = _db[collection];
    if (col == null || !col.containsKey(docId)) {
      throw const FirestoreFailure(
        code: 'not-found',
        message: 'Document not found.',
      );
    }
    col[docId] = {
      ...col[docId]!,
      ...data,
    };
  }

  @override
  Future<void> deleteDocument(String collection, String docId) async {
    _checkError();
    _db[collection]?.remove(docId);
  }

  @override
  Future<List<FirestoreDocumentSnapshot>> queryCollection(
    String collection, {
    Map<String, Object?> equalsFilters = const {},
    String? orderByField,
    bool descending = false,
    int? limit,
  }) async {
    _checkError();
    final col = _db[collection];
    if (col == null) {
      return const [];
    }
    var entries = col.entries.where((entry) {
      for (final filter in equalsFilters.entries) {
        if (entry.value[filter.key] != filter.value) {
          return false;
        }
      }
      return true;
    }).map(
      (entry) => FirestoreDocumentSnapshot(
        id: entry.key,
        data: Map<String, dynamic>.from(entry.value),
      ),
    ).toList();

    if (orderByField != null) {
      entries.sort((a, b) {
        final av = a.data[orderByField];
        final bv = b.data[orderByField];
        if (av == null && bv == null) return 0;
        if (av == null) return 1;
        if (bv == null) return -1;
        final cmp = av is Comparable && bv is Comparable
            ? av.compareTo(bv)
            : av.toString().compareTo(bv.toString());
        return descending ? -cmp : cmp;
      });
    }

    if (limit != null && limit > 0 && entries.length > limit) {
      entries = entries.take(limit).toList();
    }

    return entries;
  }
}

void main() {
  const userA = AuthUser(
    uid: 'uid-alice',
    email: 'alice@tipido.app',
    displayName: 'Alice Cruz',
  );
  const userB = AuthUser(
    uid: 'uid-bob',
    email: 'bob@tipido.app',
    displayName: 'Bob Santos',
  );

  group('Users collection and ProfileStorageService', () {
    test('creates user doc once without password fields and syncs edits',
        () async {
      final client = _InMemoryFirestoreClient();
      final userService = UserDataService(client: client);
      final profileStore = ProfileStore(userDataService: userService);

      await profileStore.syncFromCloud(userA);
      final rawDoc = await client.getDocument(
        FirestoreCollections.users,
        userA.uid,
      );
      expect(rawDoc, isNotNull);
      expect(rawDoc!.data['uid'], userA.uid);
      expect(rawDoc.data['fullName'], 'Alice Cruz');
      expect(rawDoc.data.containsKey('password'), isFalse);
      expect(rawDoc.data.containsKey('rawPassword'), isFalse);

      // Update profile via storage service and verify Firestore sync.
      final storageService = FirebaseProfileStorageService(
        userDataService: userService,
      );
      final syncMsg = await storageService.syncUserDetails(
        uid: userA.uid,
        fullName: 'Alice Marie Cruz',
      );
      expect(syncMsg, contains('Cloud Firestore'));

      final avatarResult = await storageService.uploadProfileImage(
        uid: userA.uid,
        selection: const ProfileImageSelection.preset(
          ProfileAvatarPreset.sageLeaf,
        ),
      );
      expect(avatarResult.isRemoteUploaded, isTrue);

      // Calling ensureUserDocument again must NOT overwrite customized name.
      final ensured = await userService.ensureUserDocument(userA);
      expect(ensured?.fullName, 'Alice Marie Cruz');
      expect(ensured?.avatarPreset, ProfileAvatarPreset.sageLeaf);
      expect(client.countInCollection(FirestoreCollections.users), 1);
    });
  });

  group('Products, Stores, and Product Prices collections', () {
    test('joins Firestore catalog and calculates lowest price without duplicates',
        () async {
      final client = _InMemoryFirestoreClient();
      final productService = ProductDataService(client: client);
      final storeService = StoreDataService(client: client);
      final priceService = ProductPriceDataService(client: client);

      // Upsert product twice -> deterministic ID avoids duplicate docs.
      const milkProduct = FirestoreProductRecord(
        id: 'milk-1l',
        name: '1L Milk',
        brand: 'Meadow Pure',
        unit: '1 L carton',
        size: '1 L',
        quantity: 1,
        variant: 'Full Cream',
        description: 'Sample database milk product.',
        categoryId: 'beverages',
        isSampleData: true,
      );
      await productService.upsertProduct(milkProduct);
      await productService.upsertProduct(milkProduct);
      expect(client.countInCollection(FirestoreCollections.products), 1);

      await storeService.upsertStore(
        const FirestoreStoreRecord(
          id: 'store-a',
          name: 'Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
        ),
      );
      await storeService.upsertStore(
        const FirestoreStoreRecord(
          id: 'store-b',
          name: 'Store B',
          branchLabel: 'Central Market',
          distanceKm: 0.5,
        ),
      );

      await priceService.upsertPriceRecord(
        FirestoreProductPriceRecord(
          id: FirestoreProductPriceRecord.compositeId('milk-1l', 'store-a'),
          productId: 'milk-1l',
          storeId: 'store-a',
          storeName: 'Store A',
          price: 95,
          size: '1 L',
          variant: 'Full Cream',
          availability: StoreAvailability.inStock,
        ),
      );
      await priceService.upsertPriceRecord(
        FirestoreProductPriceRecord(
          id: FirestoreProductPriceRecord.compositeId('milk-1l', 'store-b'),
          productId: 'milk-1l',
          storeId: 'store-b',
          storeName: 'Store B',
          price: 89,
          size: '1 L',
          variant: 'Full Cream',
          availability: StoreAvailability.inStock,
        ),
      );
      // Updating same composite ID overwrites instead of duplicating.
      await priceService.upsertPriceRecord(
        FirestoreProductPriceRecord(
          id: FirestoreProductPriceRecord.compositeId('milk-1l', 'store-b'),
          productId: 'milk-1l',
          storeId: 'store-b',
          storeName: 'Store B',
          price: 87,
          size: '1 L',
          variant: 'Full Cream',
          availability: StoreAvailability.inStock,
        ),
      );
      expect(client.countInCollection(FirestoreCollections.productPrices), 2);

      final catalog = await priceService.loadComparableCatalogOrFallback(
        productService: productService,
        storeService: storeService,
      );
      expect(catalog.isUsingSampleFallback, isFalse);
      expect(catalog.products.length, 1);

      final summary = PriceComparisonCalculator.summarize(
        catalog.products.first.listings,
      );
      expect(summary.lowestPrice, 87);
      expect(summary.highestPrice, 95);
      expect(summary.potentialSavings, 8);
    });

    test('falls back cleanly to sample catalog when Firestore is unavailable',
        () async {
      final offlineClient = _InMemoryFirestoreClient(available: false);
      final productService = ProductDataService(client: offlineClient);
      final storeService = StoreDataService(client: offlineClient);
      final priceService = ProductPriceDataService(client: offlineClient);

      final catalog = await priceService.loadComparableCatalogOrFallback(
        productService: productService,
        storeService: storeService,
      );
      expect(catalog.isUsingSampleFallback, isTrue);
      expect(catalog.products, isNotEmpty);
    });
  });

  group('UID-isolated Budgets, Expenses, Shopping Lists, Favorites, and Notifications',
      () {
    test('persists and isolates user budgets and expenses cleanly', () async {
      final client = _InMemoryFirestoreClient();
      final budgetService = BudgetDataService(client: client);
      final expenseService = ExpenseDataService(client: client);
      final refDate = DateTime(2026, 12, 16);

      await budgetService.saveBudgetPlan(
        uid: userA.uid,
        plan: const BudgetPlan(
          dailyLimit: 700,
          weeklyLimit: 4000,
          monthlyLimit: 15000,
        ),
      );
      await expenseService.saveExpense(
        uid: userA.uid,
        expense: BudgetExpense(
          id: 'exp-a1',
          title: 'Alice Groceries',
          amount: 250,
          category: ExpenseCategory.groceries,
          date: refDate,
        ),
      );
      await expenseService.saveExpense(
        uid: userB.uid,
        expense: BudgetExpense(
          id: 'exp-b1',
          title: 'Bob Private Expense',
          amount: 999,
          category: ExpenseCategory.other,
          date: refDate,
        ),
      );

      final storeA = BudgetStore(
        referenceDate: refDate,
        budgetDataService: budgetService,
        expenseDataService: expenseService,
      );
      await storeA.loadBudgetFromCloud(userA.uid);

      expect(storeA.plan.monthlyLimit, 15000);
      expect(storeA.expenses.length, 1);
      expect(storeA.expenses.first.title, 'Alice Groceries');

      // Editing updates in-place without duplicating Firestore records.
      storeA.updateExpense(
        id: 'exp-a1',
        title: 'Alice Updated Groceries',
        amount: 310,
        category: ExpenseCategory.groceries,
        date: refDate,
      );
      await Future<void>.delayed(Duration.zero);

      final aliceRemote = await expenseService.fetchUserExpenses(userA.uid);
      expect(aliceRemote.length, 1);
      expect(aliceRemote.first.amount, 310);

      // User B's data remains strictly separate.
      final bobRemote = await expenseService.fetchUserExpenses(userB.uid);
      expect(bobRemote.length, 1);
      expect(bobRemote.first.title, 'Bob Private Expense');
    });

    test('persists shopping lists, favorites, and deduplicated notifications per UID',
        () async {
      final client = _InMemoryFirestoreClient();
      final shoppingService = ShoppingListDataService(client: client);
      final favoritesService = FavoritesDataService(client: client);
      final notificationService = NotificationDataService(client: client);
      final now = DateTime(2026, 12, 16);

      // Shopping list
      await shoppingService.upsertItem(
        uid: userA.uid,
        item: const ShoppingListItem(
          id: 's1',
          name: '1L Milk',
          estimatedUnitPrice: 89,
          quantity: 2,
        ),
      );
      final shoppingStore = ShoppingListStore(
        initialItems: const [],
        dataService: shoppingService,
      );
      await shoppingStore.loadFromCloud(userA.uid);
      expect(shoppingStore.items.length, 1);
      expect(shoppingStore.items.first.quantity, 2);

      shoppingStore.incrementQuantity('s1');
      await Future<void>.delayed(Duration.zero);
      final reloadedShopping = await shoppingService.fetchItems(userA.uid);
      expect(reloadedShopping.first.quantity, 3);

      // Favorites (zero duplicates on repeated save)
      final favItem = FavoriteProduct(
        productId: 'cooking-oil-1l',
        name: '1 Liter Cooking Oil',
        brand: 'Golden Harvest',
        unit: '1 L bottle',
        categoryLabel: 'Groceries',
        imageAsset: 'assets/images/product_cooking_oil.svg',
        lowestSamplePrice: 89,
        storeName: 'Store C',
        savedAt: now,
      );
      await favoritesService.saveFavorite(uid: userA.uid, item: favItem);
      await favoritesService.saveFavorite(uid: userA.uid, item: favItem);
      expect(client.countInCollection(FirestoreCollections.favorites), 1);

      final favoritesStore = FavoritesStore(
        initialFavorites: const [],
        dataService: favoritesService,
      );
      await favoritesStore.loadFromCloud(userA.uid);
      expect(favoritesStore.count, 1);
      expect(favoritesStore.isFavorite('cooking-oil-1l'), isTrue);

      // Notifications (dedupeKey prevents duplicates + read state persists)
      final alert = AppNotification(
        id: 'n1',
        dedupeKey: 'budget-limit:daily:over',
        type: NotificationType.budgetLimit,
        severity: NotificationSeverity.alert,
        title: 'Daily budget limit exceeded',
        message: 'Exceeded daily budget.',
        createdAt: now,
      );
      await notificationService.upsertNotification(
        uid: userA.uid,
        notification: alert,
      );
      await notificationService.upsertNotification(
        uid: userA.uid,
        notification: alert,
      );
      expect(client.countInCollection(FirestoreCollections.notifications), 1);

      final notificationStore = NotificationStore(
        initialNotifications: const [],
        dataService: notificationService,
      );
      await notificationStore.loadFromCloud(userA.uid);
      expect(notificationStore.unreadCount, 1);

      notificationStore.markAsRead('n1');
      await Future<void>.delayed(Duration.zero);
      final reloadedNotifs =
          await notificationService.fetchNotifications(userA.uid);
      expect(reloadedNotifs.first.isRead, isTrue);
    });

    test('handles database errors gracefully and validates security rule files',
        () async {
      final client = _InMemoryFirestoreClient()
        ..simulatedError = FirestoreFailure(
          code: 'permission-denied',
          message: FirestoreFailure.mapErrorCode('permission-denied'),
        );

      final coordinator = TipidoFirebaseSyncCoordinator(
        firestoreClient: client,
      );

      await coordinator.syncForUser(
        userA,
        onSignedInSync: (user) async {
          await UserDataService(client: client).fetchUser(user.uid);
        },
      );

      expect(coordinator.isSyncing, isFalse);
      expect(coordinator.lastError, contains('Access denied'));

      // Verify security rules and index configuration files are present and sound.
      final firestoreRules = File('firestore.rules').readAsStringSync();
      expect(firestoreRules, contains('hasNoPasswordField()'));
      expect(firestoreRules, contains('match /users/{userId}'));
      expect(firestoreRules, contains('match /budgets/{userId}'));
      expect(firestoreRules, contains('match /expenses/{expenseId}'));
      expect(firestoreRules, contains('match /shopping_lists/{itemId}'));
      expect(firestoreRules, contains('match /favorites/{favoriteId}'));
      expect(firestoreRules, contains('match /notifications/{notificationId}'));
      expect(firestoreRules, contains('match /products/{productId}'));
      expect(firestoreRules, contains('match /stores/{storeId}'));
      expect(firestoreRules, contains('match /product_prices/{priceId}'));

      final storageRules = File('storage.rules').readAsStringSync();
      expect(storageRules, contains('match /users/{userId}/profile/{fileName}'));
      expect(storageRules, contains('request.auth.uid == userId'));

      final indexesJson = File('firestore.indexes.json').readAsStringSync();
      expect(indexesJson, contains('"collectionGroup": "expenses"'));
      expect(indexesJson, contains('"collectionGroup": "product_prices"'));
    });
  });
}
