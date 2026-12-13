enum FavoriteSortOption {
  recentlySaved,
  lowestPrice,
  nameAscending;

  String get label {
    switch (this) {
      case FavoriteSortOption.recentlySaved:
        return 'Recent';
      case FavoriteSortOption.lowestPrice:
        return 'Lowest Price';
      case FavoriteSortOption.nameAscending:
        return 'A–Z';
    }
  }
}

class FavoriteProduct {
  const FavoriteProduct({
    required this.productId,
    required this.name,
    required this.brand,
    required this.unit,
    required this.categoryLabel,
    required this.imageAsset,
    required this.lowestSamplePrice,
    this.storeName,
    this.potentialSavings = 0,
    required this.savedAt,
  });

  final String productId;
  final String name;
  final String brand;
  final String unit;
  final String categoryLabel;
  final String imageAsset;
  final double? lowestSamplePrice;
  final String? storeName;
  final double potentialSavings;
  final DateTime savedAt;

  bool get hasValidPrice =>
      lowestSamplePrice != null && lowestSamplePrice! > 0;
}
