import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/explore/data/sample_products_data.dart';
import 'package:tipido/features/explore/models/product.dart';
import 'package:tipido/features/explore/services/recent_searches_store.dart';
import 'package:tipido/features/explore/utils/product_filter.dart';

void main() {
  group('ProductFilter', () {
    test('contains all 7 required categories with sample products', () {
      final names = SampleProductsData.categories.map((c) => c.name).toList();
      expect(
        names,
        containsAll([
          'Groceries',
          'Beverages',
          'Personal Care',
          'Household Essentials',
          'School Supplies',
          'Food and Snacks',
          'Cleaning Supplies',
        ]),
      );

      for (final category in SampleProductsData.categories) {
        expect(
          SampleProductsData.productCountForCategory(category.id),
          greaterThan(0),
        );
      }
    });

    test('filters by product name, brand, and category', () {
      final oilResults = ProductFilter.apply(
        products: SampleProductsData.products,
        query: 'cooking oil',
      );
      expect(oilResults.map((p) => p.id), contains('cooking-oil-1l'));

      final categoryResults = ProductFilter.apply(
        products: SampleProductsData.products,
        categoryId: 'school_supplies',
      );
      expect(categoryResults.length, 2);
      expect(
        categoryResults.every((p) => p.categoryId == 'school_supplies'),
        isTrue,
      );
    });

    test('sorts products by price low-to-high and high-to-low', () {
      final lowToHigh = ProductFilter.apply(
        products: SampleProductsData.products,
        sortOption: ProductSortOption.priceLowToHigh,
      );
      for (var i = 1; i < lowToHigh.length; i++) {
        expect(
          lowToHigh[i].lowestPrice,
          greaterThanOrEqualTo(lowToHigh[i - 1].lowestPrice),
        );
      }

      final highToLow = ProductFilter.apply(
        products: SampleProductsData.products,
        sortOption: ProductSortOption.priceHighToLow,
      );
      for (var i = 1; i < highToLow.length; i++) {
        expect(
          highToLow[i].lowestPrice,
          lessThanOrEqualTo(highToLow[i - 1].lowestPrice),
        );
      }
    });

    test('builds relevant search suggestions', () {
      final suggestions = ProductFilter.buildSuggestions(
        query: 'rice',
        products: SampleProductsData.products,
        categories: SampleProductsData.categories,
      );
      expect(suggestions, isNotEmpty);
      expect(
        suggestions.any((s) => s.toLowerCase().contains('rice')),
        isTrue,
      );
    });

    test('finds only cheaper relevant budget alternatives in same category', () {
      final oil = SampleProductsData.products.firstWhere(
        (p) => p.id == 'cooking-oil-1l',
      );
      final alternatives = ProductFilter.findBudgetAlternatives(
        product: oil,
        allProducts: SampleProductsData.products,
      );
      expect(alternatives, isNotEmpty);
      for (final alt in alternatives) {
        expect(alt.categoryId, oil.categoryId);
        expect(alt.lowestPrice, lessThan(oil.lowestPrice));
      }

      final cheapestClean = SampleProductsData.products.firstWhere(
        (p) => p.id == 'dish-refill-500ml',
      );
      final noneCheaper = ProductFilter.findBudgetAlternatives(
        product: cheapestClean,
        allProducts: SampleProductsData.products,
      );
      expect(noneCheaper, isEmpty);
    });
  });

  group('RecentSearchesStore', () {
    test('deduplicates, caps length, removes, and clears entries', () {
      final store = RecentSearchesStore(maxEntries: 3);
      store.add('Milk');
      store.add('Rice');
      store.add('milk');
      expect(store.searches, ['milk', 'Rice']);

      store.add('Oil');
      store.add('Shampoo');
      expect(store.searches, ['Shampoo', 'Oil', 'milk']);

      store.remove('Oil');
      expect(store.searches, ['Shampoo', 'milk']);

      store.clear();
      expect(store.searches, isEmpty);
    });
  });
}
