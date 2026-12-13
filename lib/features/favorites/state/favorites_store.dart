import 'package:material_ui/material_ui.dart';

import '../../../core/services/firestore_client.dart';
import '../../compare/models/comparison_models.dart';
import '../../explore/models/product.dart';
import '../data/sample_favorites_data.dart';
import '../models/favorite_product.dart';
import '../services/favorites_data_service.dart';

class FavoritesStore extends ChangeNotifier {
  FavoritesStore({
    List<FavoriteProduct>? initialFavorites,
    FavoritesDataService? dataService,
  })  : _dataService = dataService,
        _items = List<FavoriteProduct>.from(
          initialFavorites ?? SampleFavoritesData.initialFavorites(),
        );

  final FavoritesDataService? _dataService;
  final List<FavoriteProduct> _items;
  String? _activeUid;
  bool _isLoading = false;
  String? _errorMessage;

  List<FavoriteProduct> get items => List.unmodifiable(_items);
  String? get activeUid => _activeUid;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadFromCloud(String uid) async {
    final service = _dataService;
    if (service == null || !service.isAvailable) {
      return;
    }
    _activeUid = uid.trim();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final remote = await service.fetchFavorites(_activeUid!);
      if (remote.isNotEmpty) {
        _items
          ..clear()
          ..addAll(remote);
      }
    } on FirestoreFailure catch (error) {
      _errorMessage = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearOnSignOut() {
    _activeUid = null;
    _errorMessage = null;
    _items
      ..clear()
      ..addAll(SampleFavoritesData.initialFavorites());
    notifyListeners();
  }

  void _saveFavoriteIfConnected(FavoriteProduct item) {
    final service = _dataService;
    final uid = _activeUid;
    if (service == null || !service.isAvailable || uid == null || uid.isEmpty) {
      return;
    }
    service.saveFavorite(uid: uid, item: item).catchError((Object error) {
      if (error is FirestoreFailure) {
        _errorMessage = error.message;
        notifyListeners();
      }
    });
  }

  void _removeFavoriteIfConnected(String productId) {
    final service = _dataService;
    final uid = _activeUid;
    if (service == null || !service.isAvailable || uid == null || uid.isEmpty) {
      return;
    }
    service
        .removeFavorite(uid: uid, productId: productId)
        .catchError((Object error) {
      if (error is FirestoreFailure) {
        _errorMessage = error.message;
        notifyListeners();
      }
    });
  }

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
    final favorite = SampleFavoritesData.fromProduct(product);
    _items.insert(0, favorite);
    notifyListeners();
    _saveFavoriteIfConnected(favorite);
    return true;
  }

  bool toggleComparableProduct(ComparableProduct product) {
    if (isFavorite(product.id)) {
      removeFavorite(product.id);
      return false;
    }
    final favorite = SampleFavoritesData.fromComparable(product);
    _items.insert(0, favorite);
    notifyListeners();
    _saveFavoriteIfConnected(favorite);
    return true;
  }

  void removeFavorite(String productId) {
    final before = _items.length;
    _items.removeWhere((item) => item.productId == productId);
    if (_items.length != before) {
      notifyListeners();
      _removeFavoriteIfConnected(productId);
    }
  }

  void restoreFavorite(FavoriteProduct item) {
    if (isFavorite(item.productId)) {
      return;
    }
    _items.insert(0, item);
    notifyListeners();
    _saveFavoriteIfConnected(item);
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
