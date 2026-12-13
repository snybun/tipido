import '../../budget/models/budget_models.dart';
import '../models/shopping_list_models.dart';

class ShoppingListCalculator {
  ShoppingListCalculator._();

  static double? calculateItemEstimatedCost(ShoppingListItem item) {
    if (!item.hasValidPrice || item.quantity <= 0) {
      return null;
    }
    return item.estimatedUnitPrice! * item.quantity;
  }

  static ShoppingListTotals calculateTotals(List<ShoppingListItem> items) {
    var unpurchasedCount = 0;
    var purchasedCount = 0;
    var totalUnits = 0;
    var unpurchasedUnits = 0;
    var estimatedTotalCost = 0.0;
    var estimatedUnpurchasedCost = 0.0;
    var estimatedPurchasedCost = 0.0;
    var unpricedItemCount = 0;
    var unpricedUnpurchasedCount = 0;

    for (final item in items) {
      final qty = item.quantity > 0 ? item.quantity : 0;
      totalUnits += qty;
      final lineCost = calculateItemEstimatedCost(item);

      if (item.isPurchased) {
        purchasedCount++;
        if (lineCost != null) {
          estimatedPurchasedCost += lineCost;
          estimatedTotalCost += lineCost;
        } else {
          unpricedItemCount++;
        }
      } else {
        unpurchasedCount++;
        unpurchasedUnits += qty;
        if (lineCost != null) {
          estimatedUnpurchasedCost += lineCost;
          estimatedTotalCost += lineCost;
        } else {
          unpricedItemCount++;
          unpricedUnpurchasedCount++;
        }
      }
    }

    return ShoppingListTotals(
      itemCount: items.length,
      unpurchasedCount: unpurchasedCount,
      purchasedCount: purchasedCount,
      totalUnits: totalUnits,
      unpurchasedUnits: unpurchasedUnits,
      estimatedTotalCost: estimatedTotalCost,
      estimatedUnpurchasedCost: estimatedUnpurchasedCost,
      estimatedPurchasedCost: estimatedPurchasedCost,
      unpricedItemCount: unpricedItemCount,
      unpricedUnpurchasedCount: unpricedUnpurchasedCount,
    );
  }

  static ShoppingBudgetComparison compareWithBudget({
    required ShoppingListTotals totals,
    required BudgetPeriodSummary budgetSummary,
  }) {
    final plannedCost = totals.estimatedUnpurchasedCost;

    if (!budgetSummary.hasBudget || budgetSummary.remainingBalance == null) {
      return ShoppingBudgetComparison(
        period: budgetSummary.period,
        hasBudget: false,
        budgetLimit: null,
        currentExpenses: budgetSummary.totalExpenses,
        availableBudgetBefore: null,
        plannedShoppingCost: plannedCost,
        remainingAfterPlanned: null,
        exceedsBudget: false,
        shortfallAmount: 0,
      );
    }

    final availableBefore = budgetSummary.remainingBalance!;
    final remainingAfter = availableBefore - plannedCost;
    final exceeds = remainingAfter < 0;

    return ShoppingBudgetComparison(
      period: budgetSummary.period,
      hasBudget: true,
      budgetLimit: budgetSummary.limit,
      currentExpenses: budgetSummary.totalExpenses,
      availableBudgetBefore: availableBefore,
      plannedShoppingCost: plannedCost,
      remainingAfterPlanned: remainingAfter,
      exceedsBudget: exceeds,
      shortfallAmount: exceeds ? -remainingAfter : 0,
    );
  }
}
