enum StoreAvailability {
  inStock,
  lowStock,
  outOfStock,
  unknown,
}

extension StoreAvailabilityLabel on StoreAvailability {
  String get label {
    switch (this) {
      case StoreAvailability.inStock:
        return 'In Stock';
      case StoreAvailability.lowStock:
        return 'Low Stock';
      case StoreAvailability.outOfStock:
        return 'Out of Stock';
      case StoreAvailability.unknown:
        return 'Availability not provided';
    }
  }
}

enum ComparisonSortOption {
  lowestToHighest,
  highestToLowest,
  nearestFirst,
}

extension ComparisonSortOptionLabel on ComparisonSortOption {
  String get label {
    switch (this) {
      case ComparisonSortOption.lowestToHighest:
        return 'Lowest Price';
      case ComparisonSortOption.highestToLowest:
        return 'Highest Price';
      case ComparisonSortOption.nearestFirst:
        return 'Nearest';
    }
  }
}

class ProductSpec {
  const ProductSpec({
    required this.size,
    required this.quantity,
    required this.variant,
  });

  final String size;
  final int quantity;
  final String variant;

  String get displayLabel {
    final qtyPart = quantity > 1 ? '$quantity × $size' : size;
    return '$qtyPart · $variant';
  }
}

class StorePriceListing {
  const StorePriceListing({
    required this.id,
    required this.storeName,
    required this.branchLabel,
    required this.distanceKm,
    required this.samplePrice,
    required this.availability,
    required this.spec,
  });

  final String id;
  final String storeName;
  final String branchLabel;
  final double distanceKm;
  final double? samplePrice;
  final StoreAvailability availability;
  final ProductSpec spec;

  bool get hasValidPrice => samplePrice != null && samplePrice! > 0;
}

class ComparableProduct {
  const ComparableProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryLabel,
    required this.description,
    required this.imageAsset,
    required this.spec,
    required this.listings,
  });

  final String id;
  final String name;
  final String brand;
  final String categoryLabel;
  final String description;
  final String imageAsset;
  final ProductSpec spec;
  final List<StorePriceListing> listings;
}
