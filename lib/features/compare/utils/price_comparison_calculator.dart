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
}
