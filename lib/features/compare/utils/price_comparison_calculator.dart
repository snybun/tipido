import '../models/comparison_models.dart';

class PriceComparisonCalculator {
  PriceComparisonCalculator._();

  static List<StorePriceListing> validPricedListings(
    List<StorePriceListing> listings,
  ) {
    return listings.where((listing) => listing.hasValidPrice).toList();
  }

  static StorePriceListing? findLowestListing(
    List<StorePriceListing> listings,
  ) {
    final priced = validPricedListings(listings);
    if (priced.isEmpty) {
      return null;
    }
    var lowest = priced.first;
    for (final listing in priced.skip(1)) {
      if (listing.samplePrice! < lowest.samplePrice!) {
        lowest = listing;
      }
    }
    return lowest;
  }

  static StorePriceListing? findHighestListing(
    List<StorePriceListing> listings,
  ) {
    final priced = validPricedListings(listings);
    if (priced.isEmpty) {
      return null;
    }
    var highest = priced.first;
    for (final listing in priced.skip(1)) {
      if (listing.samplePrice! > highest.samplePrice!) {
        highest = listing;
      }
    }
    return highest;
  }

  static double? findLowestPrice(List<StorePriceListing> listings) {
    return findLowestListing(listings)?.samplePrice;
  }

  static double? findHighestPrice(List<StorePriceListing> listings) {
    return findHighestListing(listings)?.samplePrice;
  }

  static double? calculateAveragePrice(List<StorePriceListing> listings) {
    final priced = validPricedListings(listings);
    if (priced.isEmpty) {
      return null;
    }
    final total = priced.fold<double>(
      0,
      (sum, listing) => sum + listing.samplePrice!,
    );
    return total / priced.length;
  }

  static double? priceDifferenceFromLowest(
    StorePriceListing listing,
    double? lowestPrice,
  ) {
    if (!listing.hasValidPrice || lowestPrice == null) {
      return null;
    }
    final difference = listing.samplePrice! - lowestPrice;
    return difference < 0 ? 0 : difference;
  }

  static double calculatePotentialSavings(List<StorePriceListing> listings) {
    final priced = validPricedListings(listings);
    if (priced.length < 2) {
      return 0;
    }
    final lowest = findLowestPrice(priced);
    final highest = findHighestPrice(priced);
    if (lowest == null || highest == null) {
      return 0;
    }
    final savings = highest - lowest;
    return savings > 0 ? savings : 0;
  }

  static double? savingsComparedToHighest(
    StorePriceListing listing,
    double? highestPrice,
  ) {
    if (!listing.hasValidPrice || highestPrice == null) {
      return null;
    }
    final savings = highestPrice - listing.samplePrice!;
    return savings > 0 ? savings : 0;
  }
}
