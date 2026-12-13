enum ProductSortOption {
  featured,
  priceLowToHigh,
  priceHighToLow,
  biggestSavings,
}

extension ProductSortOptionLabel on ProductSortOption {
  String get label {
    switch (this) {
      case ProductSortOption.featured:
        return 'Featured';
      case ProductSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case ProductSortOption.priceHighToLow:
        return 'Price: High to Low';
      case ProductSortOption.biggestSavings:
        return 'Biggest Savings';
    }
  }
}

class StorePriceOffer {
  const StorePriceOffer({
    required this.storeName,
    required this.branchLabel,
    required this.distanceKm,
    required this.samplePrice,
  });

  final String storeName;
  final String branchLabel;
  final double distanceKm;
  final double samplePrice;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.unit,
    required this.description,
    required this.categoryId,
    required this.imageAsset,
    required this.offers,
    this.alternativeIds = const [],
  });

  final String id;
  final String name;
  final String brand;
  final String unit;
  final String description;
  final String categoryId;
  final String imageAsset;
  final List<StorePriceOffer> offers;
  final List<String> alternativeIds;

  List<StorePriceOffer> get sortedOffers {
    final copy = List<StorePriceOffer>.from(offers);
    copy.sort((a, b) => a.samplePrice.compareTo(b.samplePrice));
    return copy;
  }

  StorePriceOffer get lowestOffer => sortedOffers.first;

  double get lowestPrice => lowestOffer.samplePrice;

  double get highestPrice => sortedOffers.last.samplePrice;

  double get potentialSavings =>
      (highestPrice - lowestPrice).clamp(0, double.infinity);
}

