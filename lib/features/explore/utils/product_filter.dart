import '../data/sample_products_data.dart';
import '../models/product.dart';
import '../models/product_category.dart';

class ProductFilter {
  ProductFilter._();

  static List<Product> apply({
    required List<Product> products,
    String query = '',
    String? categoryId,
    bool onlyBestSavings = false,
    ProductSortOption sortOption = ProductSortOption.featured,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    final filtered = products.where((product) {
      if (categoryId != null && product.categoryId != categoryId) {
        return false;
      }

      if (onlyBestSavings && product.potentialSavings < 15) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      final categoryName =
          SampleProductsData.categoryById(product.categoryId)?.name ?? '';

      return product.name.toLowerCase().contains(normalizedQuery) ||
          product.brand.toLowerCase().contains(normalizedQuery) ||
          product.description.toLowerCase().contains(normalizedQuery) ||
          categoryName.toLowerCase().contains(normalizedQuery);
    }).toList();

    switch (sortOption) {
      case ProductSortOption.featured:
        break;
      case ProductSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.lowestPrice.compareTo(b.lowestPrice));
      case ProductSortOption.priceHighToLow:
        filtered.sort((a, b) => b.lowestPrice.compareTo(a.lowestPrice));
      case ProductSortOption.biggestSavings:
        filtered.sort(
          (a, b) => b.potentialSavings.compareTo(a.potentialSavings),
        );
    }

    return filtered;
  }

  static List<String> buildSuggestions({
    required String query,
    required List<Product> products,
    required List<ProductCategory> categories,
    int limit = 5,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const [];
    }

    final suggestions = <String>[];
    final seen = <String>{};

    void addCandidate(String value) {
      final key = value.toLowerCase();
      if (suggestions.length >= limit || seen.contains(key)) {
        return;
      }
      if (key.contains(normalized) && key != normalized) {
        seen.add(key);
        suggestions.add(value);
      }
    }

    for (final product in products) {
      addCandidate(product.name);
    }
    for (final category in categories) {
      addCandidate(category.name);
    }
    for (final product in products) {
      addCandidate(product.brand);
    }

    return suggestions;
  }

  static List<Product> findBudgetAlternatives({
    required Product product,
    required List<Product> allProducts,
  }) {
    final candidates = <Product>[];
    final seenIds = <String>{product.id};

    // Prioritize explicitly linked relevant alternatives first.
    for (final altId in product.alternativeIds) {
      for (final item in allProducts) {
        if (item.id == altId && !seenIds.contains(item.id)) {
          if (item.lowestPrice < product.lowestPrice) {
            seenIds.add(item.id);
            candidates.add(item);
          }
        }
      }
    }

    // Include any other lower-priced item from the same category.
    for (final item in allProducts) {
      if (!seenIds.contains(item.id) &&
          item.categoryId == product.categoryId &&
          item.lowestPrice < product.lowestPrice) {
        seenIds.add(item.id);
        candidates.add(item);
      }
    }

    candidates.sort((a, b) => a.lowestPrice.compareTo(b.lowestPrice));
    return candidates;
  }
}
