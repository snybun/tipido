import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/utils/budget_calculator.dart';
import 'package:tipido/features/compare/data/sample_comparison_data.dart';
import 'package:tipido/features/explore/data/sample_products_data.dart';
import 'package:tipido/features/shopping_list/models/shopping_list_models.dart';
import 'package:tipido/features/shopping_list/state/shopping_list_store.dart';
import 'package:tipido/features/shopping_list/utils/shopping_list_calculator.dart';
import 'package:tipido/features/shopping_list/utils/shopping_price_resolver.dart';

void main() {
  group('ShoppingPriceResolver', () {
    test('uses lowest valid comparison price and ignores mismatched listings',
        () {
      final milk = SampleComparisonData.products
          .firstWhere((item) => item.id == 'fresh-milk-1l');
      final estimate = ShoppingPriceResolver.fromComparable(milk);

      // Must pick Store B ₱89 (1L), NOT Store D ₱52 (500 ml mismatch).
      expect(estimate.hasValidPrice, isTrue);
      expect(estimate.unitPrice, 89);
      expect(estimate.storeName, 'Store B');
      expect(estimate.isFromComparison, isTrue);
    });

    test('returns null price when comparison listings lack valid prices', () {
      final oatMilk = SampleComparisonData.products
          .firstWhere((item) => item.id == 'oat-milk-1l');
      final estimate = ShoppingPriceResolver.fromComparable(oatMilk);

      expect(estimate.hasValidPrice, isFalse);
      expect(estimate.unitPrice, isNull);
    });

    test('resolves lowest price for Explore products cleanly', () {
      final oil = SampleProductsData.products
          .firstWhere((item) => item.id == 'cooking-oil-1l');
      final estimate = ShoppingPriceResolver.fromProduct(oil);

      expect(estimate.hasValidPrice, isTrue);
      expect(estimate.unitPrice, 89);
      expect(estimate.storeName, 'Store C');
    });
  });

  group('ShoppingListStore and ShoppingListCalculator', () {
    test('adds, updates quantities, toggles purchase status, and removes items',
        () {
      final store = ShoppingListStore(initialItems: const []);
      final oil = SampleProductsData.products
          .firstWhere((item) => item.id == 'cooking-oil-1l');
      final oatMilk = SampleComparisonData.products
          .firstWhere((item) => item.id == 'oat-milk-1l');

      final addedOil = store.addProduct(oil);
      expect(addedOil.quantity, 1);
      expect(addedOil.estimatedUnitPrice, 89);

      // Adding the same unpurchased product increments quantity cleanly.
      store.addProduct(oil, quantity: 2);
      expect(store.items.length, 1);
      expect(store.items.first.quantity, 3);

      // Decrementing stops at 1.
      store.setQuantity(addedOil.id, 1);
      store.decrementQuantity(addedOil.id);
      expect(store.items.first.quantity, 1);

      store.incrementQuantity(addedOil.id);
      expect(store.items.first.quantity, 2);

      // Add missing-price item and verify unpriced count.
      final addedOat = store.addComparableProduct(oatMilk);
      final totalsBefore = ShoppingListCalculator.calculateTotals(store.items);
      expect(totalsBefore.itemCount, 2);
      expect(totalsBefore.unpurchasedCount, 2);
      expect(totalsBefore.purchasedCount, 0);
      expect(totalsBefore.estimatedUnpurchasedCost, 178); // 2 * 89
      expect(totalsBefore.estimatedTotalCost, 178);
      expect(totalsBefore.unpricedItemCount, 1);
      expect(totalsBefore.unpricedUnpurchasedCount, 1);

      // Marking oil as purchased moves it out of planned unpurchased total.
      store.togglePurchased(addedOil.id);
      expect(store.purchasedItems.length, 1);
      expect(store.unpurchasedItems.length, 1);

      final totalsAfter = ShoppingListCalculator.calculateTotals(store.items);
      expect(totalsAfter.estimatedPurchasedCost, 178);
      expect(totalsAfter.estimatedUnpurchasedCost, 0);
      expect(totalsAfter.estimatedTotalCost, 178);

      // Removing items updates list cleanly.
      store.removeItem(addedOat.id);
      expect(store.items.length, 1);
      store.removePurchased();
      expect(store.items, isEmpty);
    });

    test('compares planned shopping cost against available budget accurately',
        () {
      final refDate = DateTime(2026, 12, 16);
      const plan = BudgetPlan(
        dailyLimit: 300,
        weeklyLimit: 2000,
        monthlyLimit: 10000,
      );
      final expenses = [
        BudgetExpense(
          id: 'e1',
          title: 'Breakfast',
          amount: 100,
          category: ExpenseCategory.foodSnacks,
          date: refDate,
        ),
      ];

      final items = [
        const ShoppingListItem(
          id: 'i1',
          name: '1L Milk',
          estimatedUnitPrice: 89,
          quantity: 3, // 267 planned
          isPurchased: false,
        ),
        const ShoppingListItem(
          id: 'i2',
          name: 'Dish Liquid',
          estimatedUnitPrice: 64,
          quantity: 1, // 64 already purchased
          isPurchased: true,
        ),
      ];

      final totals = ShoppingListCalculator.calculateTotals(items);
      expect(totals.estimatedUnpurchasedCost, 267);
      expect(totals.estimatedPurchasedCost, 64);
      expect(totals.estimatedTotalCost, 331);

      // Daily remaining before = 300 - 100 = 200; planned = 267 -> exceeds by 67.
      final dailySummary = BudgetCalculator.summarizePeriod(
        plan: plan,
        expenses: expenses,
        period: BudgetPeriod.daily,
        referenceDate: refDate,
      );
      final dailyComparison = ShoppingListCalculator.compareWithBudget(
        totals: totals,
        budgetSummary: dailySummary,
      );
      expect(dailyComparison.hasBudget, isTrue);
      expect(dailyComparison.availableBudgetBefore, 200);
      expect(dailyComparison.remainingAfterPlanned, -67);
      expect(dailyComparison.exceedsBudget, isTrue);
      expect(dailyComparison.shortfallAmount, 67);

      // Monthly remaining before = 10000 - 100 = 9900; after 267 = 9633 -> within budget.
      final monthlySummary = BudgetCalculator.summarizePeriod(
        plan: plan,
        expenses: expenses,
        period: BudgetPeriod.monthly,
        referenceDate: refDate,
      );
      final monthlyComparison = ShoppingListCalculator.compareWithBudget(
        totals: totals,
        budgetSummary: monthlySummary,
      );
      expect(monthlyComparison.remainingAfterPlanned, 9633);
      expect(monthlyComparison.exceedsBudget, isFalse);

      // Empty budget handles gracefully.
      final emptySummary = BudgetCalculator.summarizePeriod(
        plan: BudgetPlan.empty,
        expenses: expenses,
        period: BudgetPeriod.monthly,
        referenceDate: refDate,
      );
      final emptyComparison = ShoppingListCalculator.compareWithBudget(
        totals: totals,
        budgetSummary: emptySummary,
      );
      expect(emptyComparison.hasBudget, isFalse);
      expect(emptyComparison.remainingAfterPlanned, isNull);
    });
  });
}
