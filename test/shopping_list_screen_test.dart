import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/shopping_list/models/shopping_list_models.dart';
import 'package:tipido/features/shopping_list/state/shopping_list_store.dart';

void main() {
  testWidgets(
      'shopping list updates quantities, purchase status, totals, and budget impact at 393x852',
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
        weeklyLimit: 2000,
        monthlyLimit: 5000,
      ),
      initialExpenses: [
        BudgetExpense(
          id: 'e1',
          title: 'Morning Coffee',
          amount: 100,
          category: ExpenseCategory.beverages,
          date: refDate,
        ),
      ],
    );

    final shoppingStore = ShoppingListStore(
      initialItems: const [
        ShoppingListItem(
          id: 'item-milk',
          productId: 'fresh-milk-1l',
          name: '1L Milk',
          brand: 'Meadow Pure',
          unit: '1 L',
          estimatedUnitPrice: 89,
          storeName: 'Store B',
          quantity: 2,
          isPurchased: false,
        ),
        ShoppingListItem(
          id: 'item-soap',
          productId: 'dish-liquid-500ml',
          name: 'Dish Liquid 500ml',
          brand: 'Sparkle Lemon',
          unit: '500 ml',
          estimatedUnitPrice: 64,
          storeName: 'Store A',
          quantity: 1,
          isPurchased: true,
        ),
      ],
    );

    await tester.pumpWidget(
      TipidoApp(
        budgetStore: budgetStore,
        shoppingListStore: shoppingStore,
        initialRoute: AppRoutes.shoppingList,
      ),
    );

    // Initial totals: 1L Milk (2*89=178) unpurchased + Dish Liquid (64) purchased = 242.
    expect(find.text('Shopping List'), findsOneWidget);
    expect(find.text('ESTIMATED LIST TOTAL'), findsOneWidget);
    expect(find.text('₱242'), findsOneWidget);
    expect(find.text('1/2 purchased'), findsOneWidget);
    expect(find.text('To Buy (1)'), findsOneWidget);
    expect(find.text('Purchased (1)'), findsOneWidget);

    // Monthly remaining before = 5000 - 100 = 4900; after 178 planned = 4722.
    expect(find.text('₱4,722'), findsOneWidget);
    expect(find.text('Within Budget'), findsOneWidget);

    // Increment 1L Milk qty from 2 -> 3 (+89 => planned 267, total 331).
    await tester.scrollUntilVisible(
      find.byTooltip('Increase quantity for 1L Milk'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Increase quantity for 1L Milk'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('ESTIMATED LIST TOTAL'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('₱331'), findsOneWidget);
    expect(find.text('₱4,633'), findsOneWidget);

    // Switch budget comparison to Daily (available 200 - planned 267 = -67 -> Over by ₱67).
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('-₱67'), findsOneWidget);
    expect(find.text('Over by ₱67'), findsOneWidget);

    // Mark 1L Milk as purchased -> planned becomes ₱0, both items in Purchased (2).
    await tester.scrollUntilVisible(
      find.byTooltip('Mark 1L Milk as purchased'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Mark 1L Milk as purchased'));
    await tester.pumpAndSettle();

    expect(find.text('To Buy (0)'), findsOneWidget);
    expect(find.text('Purchased (2)'), findsOneWidget);
    expect(find.text('All items purchased'), findsOneWidget);
  });

  testWidgets('adding products from Explore and Product Details updates shared shopping list',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final shoppingStore = ShoppingListStore(initialItems: const []);

    await tester.pumpWidget(
      TipidoApp(
        shoppingListStore: shoppingStore,
        initialRoute: AppRoutes.explore,
      ),
    );

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('1 Liter Cooking Oil'),
      250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();

    // Add directly from Explore ProductCard (+ List pill).
    await tester.tap(find.text('+ List').first);
    await tester.pumpAndSettle();

    expect(shoppingStore.items.length, 1);
    expect(shoppingStore.items.first.name, '1 Liter Cooking Oil');
    expect(shoppingStore.items.first.estimatedUnitPrice, 89);

    // Open Product Details and add +1 from Product Details screen.
    await tester.tap(find.text('1 Liter Cooking Oil').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Add +1 (In List: 1)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add +1 (In List: 1)'));
    await tester.pumpAndSettle();

    expect(shoppingStore.items.length, 1);
    expect(shoppingStore.items.first.quantity, 2);
  });
}
