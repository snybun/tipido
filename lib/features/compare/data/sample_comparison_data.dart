import '../../../core/constants/app_assets.dart';
import '../models/comparison_models.dart';

/// Temporary sample comparison catalog for Phase 06.
/// All store prices and availability statuses are static sample values,
/// not real-time store data.
class SampleComparisonData {
  SampleComparisonData._();

  static const List<ComparableProduct> products = [
    ComparableProduct(
      id: 'fresh-milk-1l',
      name: '1L Milk',
      brand: 'Meadow Pure',
      categoryLabel: 'Beverages',
      description:
          'Full-cream pasteurized 1 liter milk carton compared across sample neighborhood stores.',
      imageAsset: AppAssets.productBeverage,
      spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Full Cream'),
      listings: [
        StorePriceListing(
          id: 'milk-store-a',
          storeName: 'Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 95,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '1L', quantity: 1, variant: 'Full Cream'),
        ),
        StorePriceListing(
          id: 'milk-store-b',
          storeName: 'Store B',
          branchLabel: 'Central Market',
          distanceKm: 0.5,
          samplePrice: 89,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '1000 ml', quantity: 1, variant: 'full cream'),
        ),
        StorePriceListing(
          id: 'milk-store-c',
          storeName: 'Store C',
          branchLabel: 'West Avenue',
          distanceKm: 1.4,
          samplePrice: 99,
          availability: StoreAvailability.lowStock,
          spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Full Cream'),
        ),
        StorePriceListing(
          id: 'milk-mismatch-500ml',
          storeName: 'Store D',
          branchLabel: 'South Corner',
          distanceKm: 0.7,
          samplePrice: 52,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '500 ml', quantity: 1, variant: 'Full Cream'),
        ),
      ],
    ),
    ComparableProduct(
      id: 'cooking-oil-1l',
      name: '1 Liter Cooking Oil',
      brand: 'Golden Harvest',
      categoryLabel: 'Pantry & Cooking',
      description:
          'Refined vegetable cooking oil in a 1 liter bottle compared across sample local stores.',
      imageAsset: AppAssets.productCookingOil,
      spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Vegetable Oil'),
      listings: [
        StorePriceListing(
          id: 'oil-store-a',
          storeName: 'Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 96,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Vegetable Oil'),
        ),
        StorePriceListing(
          id: 'oil-store-b',
          storeName: 'Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 102,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Vegetable Oil'),
        ),
        StorePriceListing(
          id: 'oil-store-c',
          storeName: 'Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 89,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '1000ml', quantity: 1, variant: 'Vegetable Oil'),
        ),
        StorePriceListing(
          id: 'oil-store-d',
          storeName: 'Store D',
          branchLabel: 'Eastside Mart',
          distanceKm: 1.8,
          samplePrice: null,
          availability: StoreAvailability.unknown,
          spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Vegetable Oil'),
        ),
      ],
    ),
    ComparableProduct(
      id: 'jasmine-rice-5kg',
      name: 'Jasmine Rice (5 kg)',
      brand: 'Sunfield Grains',
      categoryLabel: 'Groceries',
      description:
          'Long-grain white jasmine rice 5 kg sack compared across nearby sample stores.',
      imageAsset: AppAssets.productRice,
      spec: ProductSpec(size: '5 kg', quantity: 1, variant: 'White Jasmine'),
      listings: [
        StorePriceListing(
          id: 'rice-store-a',
          storeName: 'Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 245,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '5 kg', quantity: 1, variant: 'White Jasmine'),
        ),
        StorePriceListing(
          id: 'rice-store-b',
          storeName: 'Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 280,
          availability: StoreAvailability.lowStock,
          spec: ProductSpec(size: '5000 g', quantity: 1, variant: 'White Jasmine'),
        ),
        StorePriceListing(
          id: 'rice-store-c',
          storeName: 'Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 262,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '5 kg', quantity: 1, variant: 'White Jasmine'),
        ),
      ],
    ),
    ComparableProduct(
      id: 'dish-liquid-500ml',
      name: 'Dish Liquid 500ml',
      brand: 'Sparkle Lemon',
      categoryLabel: 'Cleaning Supplies',
      description:
          'Concentrated citrus dishwashing liquid 500 ml bottle across sample stores.',
      imageAsset: AppAssets.productCleaning,
      spec: ProductSpec(size: '500 ml', quantity: 1, variant: 'Lemon'),
      listings: [
        StorePriceListing(
          id: 'dish-store-a',
          storeName: 'Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: 64,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '500 ml', quantity: 1, variant: 'Lemon'),
        ),
        StorePriceListing(
          id: 'dish-store-b',
          storeName: 'Store B',
          branchLabel: 'West Avenue',
          distanceKm: 1.3,
          samplePrice: 78,
          availability: StoreAvailability.outOfStock,
          spec: ProductSpec(size: '500 ml', quantity: 1, variant: 'Lemon'),
        ),
        StorePriceListing(
          id: 'dish-store-c',
          storeName: 'Store C',
          branchLabel: 'Central Market',
          distanceKm: 0.4,
          samplePrice: 72,
          availability: StoreAvailability.inStock,
          spec: ProductSpec(size: '500 ml', quantity: 1, variant: 'Lemon'),
        ),
      ],
    ),
    ComparableProduct(
      id: 'oat-milk-1l',
      name: 'Organic Oat Milk 1L',
      brand: 'PureGrain',
      categoryLabel: 'Beverages',
      description:
          'Unsweetened plant-based oat milk carton (sample item demonstrating missing price data).',
      imageAsset: AppAssets.productBeverage,
      spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Unsweetened'),
      listings: [
        StorePriceListing(
          id: 'oat-store-a',
          storeName: 'Store A',
          branchLabel: 'North Plaza',
          distanceKm: 0.9,
          samplePrice: null,
          availability: StoreAvailability.unknown,
          spec: ProductSpec(size: '1 L', quantity: 1, variant: 'Unsweetened'),
        ),
      ],
    ),
  ];

  static ComparableProduct findByIdOrDefault(String? id) {
    if (id != null) {
      for (final product in products) {
        if (product.id == id) {
          return product;
        }
      }
    }
    return products.first;
  }

  static String formatPeso(double amount) {
    final whole = amount.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[i]);
    }
    return '₱$buffer';
  }
}
