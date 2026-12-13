import '../../compare/data/sample_comparison_data.dart';
import '../../compare/models/comparison_models.dart';
import '../../compare/utils/price_comparison_calculator.dart';
import '../../compare/utils/product_equivalence_validator.dart';
import '../../explore/data/sample_products_data.dart';
import '../../explore/models/product.dart';
import '../../shopping_list/utils/shopping_price_resolver.dart';
import '../models/favorite_product.dart';

/// Sample saved products preloaded for Phase 10 preview.
/// All displayed prices are computed dynamically from sample catalog/comparison data.
class SampleFavoritesData {
  SampleFavoritesData._();

  static FavoriteProduct fromProduct(Product product, {DateTime? savedAt}) {
    final estimate = ShoppingPriceResolver.fromProduct(product);
    final categoryName =
        SampleProductsData.categoryById(product.categoryId)?.name ?? 'General';
    final comparable = ShoppingPriceResolver.findComparableById(product.id);
    double savings = product.potentialSavings;
    if (comparable != null) {
      final eq = ProductEquivalenceValidator.partitionListings(comparable);
      savings = PriceComparisonCalculator.calculatePotentialSavings(
        eq.matching,
      );
    }

    return FavoriteProduct(
      productId: product.id,
      name: product.name,
      brand: product.brand,
      unit: product.unit,
      categoryLabel: categoryName,
      imageAsset: product.imageAsset,
      lowestSamplePrice: estimate.unitPrice,
      storeName: estimate.storeName,
      potentialSavings: savings,
      savedAt: savedAt ?? DateTime.now(),
    );
  }

  static FavoriteProduct fromComparable(
    ComparableProduct product, {
    DateTime? savedAt,
  }) {
    final estimate = ShoppingPriceResolver.fromComparable(product);
    final eq = ProductEquivalenceValidator.partitionListings(product);
    final savings = PriceComparisonCalculator.calculatePotentialSavings(
      eq.matching,
    );

    return FavoriteProduct(
      productId: product.id,
      name: product.name,
      brand: product.brand,
      unit: product.spec.displayLabel,
      categoryLabel: product.categoryLabel,
      imageAsset: product.imageAsset,
      lowestSamplePrice: estimate.unitPrice,
      storeName: estimate.storeName,
      potentialSavings: savings,
      savedAt: savedAt ?? DateTime.now(),
    );
  }

  static Product? findExploreProductById(String productId) {
    for (final product in SampleProductsData.products) {
      if (product.id == productId) {
        return product;
      }
    }
    return null;
  }

  static bool hasComparisonEntry(String productId) {
    return SampleComparisonData.products.any((item) => item.id == productId);
  }

  static List<FavoriteProduct> initialFavorites() {
    final baseTime = DateTime(2026, 12, 12, 10, 0);
    const starterIds = ['cooking-oil-1l', 'jasmine-rice-5kg'];

    final results = <FavoriteProduct>[];
    for (var i = 0; i < starterIds.length; i++) {
      final product = findExploreProductById(starterIds[i]);
      if (product != null) {
        results.add(
          fromProduct(
            product,
            savedAt: baseTime.add(Duration(hours: i)),
          ),
        );
      }
    }
    return results;
  }
}
