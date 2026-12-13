import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/compare/models/comparison_models.dart';
import 'package:tipido/features/compare/utils/price_comparison_calculator.dart';
import 'package:tipido/features/compare/utils/product_equivalence_validator.dart';

void main() {
  const milkSpec = ProductSpec(size: '1 L', quantity: 1, variant: 'Full Cream');

  final sampleMilkListings = [
    const StorePriceListing(
      id: 'a',
      storeName: 'Store A',
      branchLabel: 'North',
      distanceKm: 0.9,
      samplePrice: 95,
      availability: StoreAvailability.inStock,
      spec: milkSpec,
    ),
    const StorePriceListing(
      id: 'b',
      storeName: 'Store B',
      branchLabel: 'Center',
      distanceKm: 0.5,
      samplePrice: 89,
      availability: StoreAvailability.inStock,
      spec: ProductSpec(size: '1000 ml', quantity: 1, variant: 'full cream'),
    ),
    const StorePriceListing(
      id: 'c',
      storeName: 'Store C',
      branchLabel: 'West',
      distanceKm: 1.4,
      samplePrice: 99,
      availability: StoreAvailability.lowStock,
      spec: milkSpec,
    ),
  ];

  group('PriceComparisonCalculator', () {
    test('dynamically calculates lowest price, differences, and savings', () {
      final summary = PriceComparisonCalculator.summarize(sampleMilkListings);

      expect(summary.hasComparablePrices, isTrue);
      expect(summary.lowestListing?.storeName, 'Store B');
      expect(summary.lowestPrice, 89);
      expect(summary.highestListing?.storeName, 'Store C');
      expect(summary.highestPrice, 99);
      expect(summary.potentialSavings, 10);
      expect(summary.pricedStoreCount, 3);
      expect(summary.missingPriceCount, 0);

      expect(
        PriceComparisonCalculator.priceDifferenceFromLowest(
          sampleMilkListings[0],
          summary.lowestPrice,
        ),
        6,
      );
      expect(
        PriceComparisonCalculator.priceDifferenceFromLowest(
          sampleMilkListings[1],
          summary.lowestPrice,
        ),
        0,
      );
      expect(
        PriceComparisonCalculator.priceDifferenceFromLowest(
          sampleMilkListings[2],
          summary.lowestPrice,
        ),
        10,
      );

      expect(
        PriceComparisonCalculator.isCheapestListing(
          sampleMilkListings[1],
          summary.lowestPrice,
        ),
        isTrue,
      );
      expect(
        PriceComparisonCalculator.isCheapestListing(
          sampleMilkListings[0],
          summary.lowestPrice,
        ),
        isFalse,
      );
    });

    test('handles ties for cheapest price accurately', () {
      final tiedListings = [
        sampleMilkListings[1],
        const StorePriceListing(
          id: 'd',
          storeName: 'Store D',
          branchLabel: 'East',
          distanceKm: 1.0,
          samplePrice: 89,
          availability: StoreAvailability.inStock,
          spec: milkSpec,
        ),
        sampleMilkListings[2],
      ];

      final lowest = PriceComparisonCalculator.findLowestPrice(tiedListings);
      expect(lowest, 89);
      expect(
        PriceComparisonCalculator.isCheapestListing(tiedListings[0], lowest),
        isTrue,
      );
      expect(
        PriceComparisonCalculator.isCheapestListing(tiedListings[1], lowest),
        isTrue,
      );
      expect(
        PriceComparisonCalculator.isCheapestListing(tiedListings[2], lowest),
        isFalse,
      );
    });

    test('handles missing and invalid prices gracefully', () {
      final listingsWithMissing = [
        const StorePriceListing(
          id: 'missing',
          storeName: 'Store X',
          branchLabel: 'South',
          distanceKm: 0.3,
          samplePrice: null,
          availability: StoreAvailability.unknown,
          spec: milkSpec,
        ),
        const StorePriceListing(
          id: 'zero',
          storeName: 'Store Y',
          branchLabel: 'North',
          distanceKm: 0.6,
          samplePrice: 0,
          availability: StoreAvailability.unknown,
          spec: milkSpec,
        ),
        ...sampleMilkListings,
      ];

      final summary = PriceComparisonCalculator.summarize(listingsWithMissing);
      expect(summary.lowestPrice, 89);
      expect(summary.highestPrice, 99);
      expect(summary.potentialSavings, 10);
      expect(summary.pricedStoreCount, 3);
      expect(summary.missingPriceCount, 2);

      final sortedAsc = PriceComparisonCalculator.sortListings(
        listingsWithMissing,
        sortOption: ComparisonSortOption.lowestToHighest,
      );
      expect(sortedAsc.first.storeName, 'Store B');
      expect(sortedAsc[2].storeName, 'Store C');
      expect(sortedAsc[3].hasValidPrice, isFalse);
      expect(sortedAsc[4].hasValidPrice, isFalse);

      final onlyMissing = listingsWithMissing.take(2).toList();
      final emptySummary = PriceComparisonCalculator.summarize(onlyMissing);
      expect(emptySummary.hasComparablePrices, isFalse);
      expect(emptySummary.lowestPrice, isNull);
      expect(emptySummary.potentialSavings, 0);
    });

    test('sorts by lowest price, highest price, and nearest store', () {
      final lowToHigh = PriceComparisonCalculator.sortListings(
        sampleMilkListings,
        sortOption: ComparisonSortOption.lowestToHighest,
      );
      expect(lowToHigh.map((l) => l.samplePrice).toList(), [89, 95, 99]);

      final highToLow = PriceComparisonCalculator.sortListings(
        sampleMilkListings,
        sortOption: ComparisonSortOption.highestToLowest,
      );
      expect(highToLow.map((l) => l.samplePrice).toList(), [99, 95, 89]);

      final nearest = PriceComparisonCalculator.sortListings(
        sampleMilkListings,
        sortOption: ComparisonSortOption.nearestFirst,
      );
      expect(nearest.map((l) => l.storeName).toList(), [
        'Store B',
        'Store A',
        'Store C',
      ]);
    });
  });

  group('ProductEquivalenceValidator', () {
    test('matches equivalent normalized sizes, quantities, and variants', () {
      expect(
        ProductEquivalenceValidator.isEquivalent(
          const ProductSpec(size: '1 L', quantity: 1, variant: 'Full Cream'),
          const ProductSpec(size: '1000ml', quantity: 1, variant: 'full cream'),
        ),
        isTrue,
      );
      expect(
        ProductEquivalenceValidator.isEquivalent(
          const ProductSpec(size: '5 kg', quantity: 1, variant: 'Jasmine'),
          const ProductSpec(size: '5000 g', quantity: 1, variant: 'jasmine'),
        ),
        isTrue,
      );
    });

    test('rejects mismatched size, quantity, or variant', () {
      expect(
        ProductEquivalenceValidator.isEquivalent(
          milkSpec,
          const ProductSpec(size: '500 ml', quantity: 1, variant: 'Full Cream'),
        ),
        isFalse,
      );
      expect(
        ProductEquivalenceValidator.isEquivalent(
          milkSpec,
          const ProductSpec(size: '1 L', quantity: 2, variant: 'Full Cream'),
        ),
        isFalse,
      );
      expect(
        ProductEquivalenceValidator.isEquivalent(
          milkSpec,
          const ProductSpec(size: '1 L', quantity: 1, variant: 'Low Fat'),
        ),
        isFalse,
      );
    });
  });
}
