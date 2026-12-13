import '../../compare/data/sample_comparison_data.dart';
import '../models/shopping_list_models.dart';
import '../utils/shopping_price_resolver.dart';

/// Temporary sample shopping list starter items for Phase 08.
/// All estimated prices are derived dynamically from the lowest valid
/// comparison sample price — never hardcoded or claimed to be real-time.
class SampleShoppingListData {
  SampleShoppingListData._();

  static List<ShoppingListItem> initialItems() {
    final starterIds = [
      ('fresh-milk-1l', 2, false),
      ('cooking-oil-1l', 1, false),
      ('dish-liquid-500ml', 1, true),
    ];

    final items = <ShoppingListItem>[];
    for (final (productId, qty, purchased) in starterIds) {
      final comparable = ShoppingPriceResolver.findComparableById(productId);
      if (comparable == null) {
        continue;
      }
      final estimate = ShoppingPriceResolver.fromComparable(comparable);
      items.add(
        ShoppingListItem(
          id: 'shop-${comparable.id}',
          productId: comparable.id,
          name: comparable.name,
          brand: comparable.brand,
          unit: comparable.spec.summaryLabel,
          categoryLabel: comparable.categoryLabel,
          imageAsset: comparable.imageAsset,
          estimatedUnitPrice: estimate.unitPrice,
          storeName: estimate.storeName,
          quantity: qty,
          isPurchased: purchased,
        ),
      );
    }
    return items;
  }

  static String formatPeso(double amount) {
    final isNegative = amount < 0;
    final whole = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[i]);
    }
    return isNegative ? '-₱$buffer' : '₱$buffer';
  }

  static String? get sampleDisclaimer =>
      'Estimated costs use the lowest valid sample comparison price when available — prices are not real-time.';

  static int get comparableCatalogCount => SampleComparisonData.products.length;
}
