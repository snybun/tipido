import '../../compare/data/sample_comparison_data.dart';
import '../../compare/models/comparison_models.dart';
import '../../compare/utils/price_comparison_calculator.dart';
import '../../compare/utils/product_equivalence_validator.dart';
import '../../explore/models/product.dart';
import '../models/shopping_list_models.dart';

/// Resolves the lowest valid sample comparison price for a product.
/// Never invents a price when valid comparison/sample price data is unavailable.
class ShoppingPriceResolver {
  ShoppingPriceResolver._();

  static ComparableProduct? findComparableById(String? productId) {
    if (productId == null) {
      return null;
    }
    for (final item in SampleComparisonData.products) {
      if (item.id == productId) {
        return item;
      }
    }
    return null;
  }

  static ResolvedPriceEstimate fromComparable(ComparableProduct product) {
    final equivalence = ProductEquivalenceValidator.partitionListings(product);
    final lowest = PriceComparisonCalculator.findLowestListing(
      equivalence.matching,
    );
    if (lowest == null || !lowest.hasValidPrice) {
      return const ResolvedPriceEstimate(
        unitPrice: null,
        storeName: null,
        isFromComparison: true,
      );
    }
    return ResolvedPriceEstimate(
      unitPrice: lowest.samplePrice,
      storeName: lowest.storeName,
      isFromComparison: true,
    );
  }

  static ResolvedPriceEstimate fromProduct(Product product) {
    final comparable = findComparableById(product.id);
    if (comparable != null) {
      return fromComparable(comparable);
    }

    final validOffers =
        product.offers.where((offer) => offer.samplePrice > 0).toList();
    if (validOffers.isEmpty) {
      return const ResolvedPriceEstimate(
        unitPrice: null,
        storeName: null,
        isFromComparison: false,
      );
    }

    validOffers.sort((a, b) => a.samplePrice.compareTo(b.samplePrice));
    final cheapest = validOffers.first;
    return ResolvedPriceEstimate(
      unitPrice: cheapest.samplePrice,
      storeName: cheapest.storeName,
      isFromComparison: false,
    );
  }
}
