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
}
