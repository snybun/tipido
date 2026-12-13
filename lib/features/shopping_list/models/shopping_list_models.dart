import '../../budget/models/budget_models.dart';

class ResolvedPriceEstimate {
  const ResolvedPriceEstimate({
    required this.unitPrice,
    this.storeName,
    this.isFromComparison = false,
  });

  final double? unitPrice;
  final String? storeName;
  final bool isFromComparison;

  bool get hasValidPrice => unitPrice != null && unitPrice! > 0;
}

class ShoppingListItem {
  const ShoppingListItem({
    required this.id,
    this.productId,
    required this.name,
    this.brand,
    this.unit,
    this.categoryLabel,
    this.imageAsset,
    required this.estimatedUnitPrice,
    this.storeName,
    this.quantity = 1,
    this.isPurchased = false,
  });

  final String id;
  final String? productId;
  final String name;
  final String? brand;
  final String? unit;
  final String? categoryLabel;
  final String? imageAsset;
  final double? estimatedUnitPrice;
  final String? storeName;
  final int quantity;
  final bool isPurchased;

  bool get hasValidPrice =>
      estimatedUnitPrice != null && estimatedUnitPrice! > 0;

  double? get estimatedLineTotal =>
      hasValidPrice ? estimatedUnitPrice! * quantity : null;

  ShoppingListItem copyWith({
    int? quantity,
    bool? isPurchased,
    double? estimatedUnitPrice,
    String? storeName,
  }) {
    return ShoppingListItem(
      id: id,
      productId: productId,
      name: name,
      brand: brand,
      unit: unit,
      categoryLabel: categoryLabel,
      imageAsset: imageAsset,
      estimatedUnitPrice: estimatedUnitPrice ?? this.estimatedUnitPrice,
      storeName: storeName ?? this.storeName,
      quantity: quantity ?? this.quantity,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }
}

class ShoppingListTotals {
  const ShoppingListTotals({
    required this.itemCount,
    required this.unpurchasedCount,
    required this.purchasedCount,
    required this.totalUnits,
    required this.unpurchasedUnits,
    required this.estimatedTotalCost,
    required this.estimatedUnpurchasedCost,
    required this.estimatedPurchasedCost,
    required this.unpricedItemCount,
    required this.unpricedUnpurchasedCount,
  });

  final int itemCount;
  final int unpurchasedCount;
  final int purchasedCount;
  final int totalUnits;
  final int unpurchasedUnits;
  final double estimatedTotalCost;
  final double estimatedUnpurchasedCost;
  final double estimatedPurchasedCost;
  final int unpricedItemCount;
  final int unpricedUnpurchasedCount;

  bool get isEmpty => itemCount == 0;
  bool get hasUnpricedItems => unpricedItemCount > 0;
}

class ShoppingBudgetComparison {
  const ShoppingBudgetComparison({
    required this.period,
    required this.hasBudget,
    required this.budgetLimit,
    required this.currentExpenses,
    required this.availableBudgetBefore,
    required this.plannedShoppingCost,
    required this.remainingAfterPlanned,
    required this.exceedsBudget,
    required this.shortfallAmount,
  });

  final BudgetPeriod period;
  final bool hasBudget;
  final double? budgetLimit;
  final double currentExpenses;
  final double? availableBudgetBefore;
  final double plannedShoppingCost;
  final double? remainingAfterPlanned;
  final bool exceedsBudget;
  final double shortfallAmount;
}
