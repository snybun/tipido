import 'package:material_ui/material_ui.dart';

import '../../compare/models/comparison_models.dart';
import '../../explore/models/product.dart';
import '../data/sample_favorites_data.dart';
import '../models/favorite_product.dart';

class FavoritesStore extends ChangeNotifier {
  FavoritesStore({
    List<FavoriteProduct>? initialFavorites,
  }) : _items = List<FavoriteProduct>.from(
          initialFavorites ?? SampleFavoritesData.initialFavorites(),
        );

  final List<FavoriteProduct> _items;

  List<FavoriteProduct> get items => List.unmodifiable(_items);

  int get count => _items.length;

  bool isFavorite(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  List<String> get categories {
    final unique = <String>{};
    for (final item in _items) {
      unique.add(item.categoryLabel);
    }
    final list = unique.toList()..sort();
    return list;
  }

  List<FavoriteProduct> filtered({
    String? categoryLabel,
    String searchQuery = '',
    FavoriteSortOption sortOption = FavoriteSortOption.recentlySaved,
  }) {
    final query = searchQuery.trim().toLowerCase();
    final matches = _items.where((item) {
      if (categoryLabel != null && item.categoryLabel != categoryLabel) {
        return false;
      }
      if (query.isNotEmpty) {
        final inName = item.name.toLowerCase().contains(query);
        final inBrand = item.brand.toLowerCase().contains(query);
        final inCategory = item.categoryLabel.toLowerCase().contains(query);
        if (!inName && !inBrand && !inCategory) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (sortOption) {
      case FavoriteSortOption.recentlySaved:
        matches.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      case FavoriteSortOption.lowestPrice:
        matches.sort((a, b) {
          if (!a.hasValidPrice && !b.hasValidPrice) {
            return a.name.compareTo(b.name);
          }
          if (!a.hasValidPrice) return 1;
          if (!b.hasValidPrice) return -1;
          return a.lowestSamplePrice!.compareTo(b.lowestSamplePrice!);
        });
      case FavoriteSortOption.nameAscending:
        matches.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }

    return matches;
  }

  bool toggleProduct(Product product) {
    if (isFavorite(product.id)) {
      removeFavorite(product.id);
      return false;
    }
    _items.insert(0, SampleFavoritesData.fromProduct(product));
    notifyListeners();
    return true;
  }

  bool toggleComparableProduct(ComparableProduct product) {
    if (isFavorite(product.id)) {
      removeFavorite(product.id);
      return false;
    }
    _items.insert(0, SampleFavoritesData.fromComparable(product));
    notifyListeners();
    return true;
  }

  void removeFavorite(String productId) {
    final before = _items.length;
    _items.removeWhere((item) => item.productId == productId);
    if (_items.length != before) {
      notifyListeners();
    }
  }

  void restoreFavorite(FavoriteProduct item) {
    if (isFavorite(item.productId)) {
      return;
    }
    _items.insert(0, item);
    notifyListeners();
  }
}

class FavoritesStoreScope extends InheritedNotifier<FavoritesStore> {
  const FavoritesStoreScope({
    super.key,
    required FavoritesStore store,
    required super.child,
  }) : super(notifier: store);

  static FavoritesStore? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FavoritesStoreScope>()
        ?.notifier;
  }

  static FavoritesStore of(BuildContext context) {
    final store = maybeOf(context);
    assert(store != null, 'No FavoritesStoreScope found in widget tree.');
    return store!;
  }
}
