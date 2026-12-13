import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/favorites/state/favorites_store.dart';
import 'package:tipido/features/notifications/models/notification_models.dart';
import 'package:tipido/features/notifications/state/notification_store.dart';
import 'package:tipido/features/shopping_list/models/shopping_list_models.dart';
import 'package:tipido/features/shopping_list/state/shopping_list_store.dart';

void main() {
  testWidgets(
      'favorites stay consistent across Explore, Favorites, Details, and Compare at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final favoritesStore = FavoritesStore(initialFavorites: const []);

    await tester.pumpWidget(
      TipidoApp(
        favoritesStore: favoritesStore,
        initialRoute: AppRoutes.explore,
      ),
    );

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byTooltip('Save 1 Liter Cooking Oil to favorites'),
      250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();

    // Save product from Explore.
    await tester.tap(find.byTooltip('Save 1 Liter Cooking Oil to favorites'));
    await tester.pumpAndSettle();
    expect(favoritesStore.isFavorite('cooking-oil-1l'), isTrue);

    // Scroll back up to top bar and open Favorites from drawer.
    await tester.scrollUntilVisible(
      find.byTooltip('Open navigation menu'),
      -300,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final drawerList = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Favorites'),
      120,
      scrollable: drawerList,
    );
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('1 Saved Product'), findsOneWidget);
    expect(find.text('1 Liter Cooking Oil'), findsOneWidget);

    // Jump straight to Compare from saved product card and confirm Saved state matches.
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('Compare Prices'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    // Pop back to Favorites and remove saved product.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byTooltip('Remove 1 Liter Cooking Oil from favorites'),
    );
    await tester.pumpAndSettle();
    expect(find.text('No saved products yet'), findsOneWidget);
  });

  testWidgets(
      'notifications screen displays real reminders, tracks read status, avoids fake price alerts, and saves preferences at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final refDate = DateTime(2026, 12, 16);
    final budgetStore = BudgetStore(
      referenceDate: refDate,
      initialPlan: const BudgetPlan(
        dailyLimit: 300,
        monthlyLimit: 10000,
        remindersEnabled: true,
      ),
      initialExpenses: [
        BudgetExpense(
          id: 'e1',
          title: 'Daily Market',
          amount: 340,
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
          quantity: 1,
          isPurchased: false,
        ),
      ],
    );
    final notificationStore = NotificationStore(referenceDate: refDate);

    await tester.pumpWidget(
      TipidoApp(
        budgetStore: budgetStore,
        shoppingListStore: shoppingStore,
        notificationStore: notificationStore,
        initialRoute: AppRoutes.notifications,
      ),
    );

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Daily budget limit exceeded'), findsOneWidget);
    expect(find.text("Today's spending summary"), findsOneWidget);
    expect(find.text('Shopping list reminder'), findsOneWidget);

    // Price Alert filter must honestly show no live alerts (no fake price alerts).
    await tester.scrollUntilVisible(
      find.text('Price Alert'),
      150,
      scrollable: find.byType(Scrollable).at(1),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price Alert'));
    await tester.pumpAndSettle();
    expect(find.text('No live price alerts yet'), findsOneWidget);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();

    // Mark all read updates unread banner cleanly.
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    expect(notificationStore.unreadCount, 0);

    // Open preferences sheet and disable Shopping List Reminders.
    await tester.tap(find.byTooltip('Notification preferences'));
    await tester.pumpAndSettle();
    expect(find.text('Notification Preferences'), findsOneWidget);

    // Toggle 3rd switch (Shopping List Reminders) and save.
    final switches = find.byType(Switch);
    await tester.ensureVisible(switches.at(2));
    await tester.tap(switches.at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Preferences'));
    await tester.pumpAndSettle();

    expect(
      notificationStore.preferences.shoppingRemindersEnabled,
      isFalse,
    );
    expect(find.text('Shopping list reminder'), findsNothing);

    // Delivering a real verified PriceUpdateEvent appears cleanly.
    notificationStore.recordPriceUpdate(
      PriceUpdateEvent(
        productId: 'fresh-milk-1l',
        productName: '1L Milk',
        previousPrice: 95,
        newPrice: 85,
        storeName: 'Store B',
        updatedAt: refDate,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1L Milk price dropped'), findsOneWidget);
  });
}
