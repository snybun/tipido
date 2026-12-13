import 'package:material_ui/material_ui.dart';

import '../../../core/services/firestore_client.dart';
import '../../compare/models/comparison_models.dart';
import '../../explore/data/sample_products_data.dart';
import '../../explore/models/product.dart';
import '../data/sample_shopping_list_data.dart';
import '../models/shopping_list_models.dart';
import '../services/shopping_list_data_service.dart';
import '../utils/shopping_price_resolver.dart';

class ShoppingListStore extends ChangeNotifier {
  ShoppingListStore({
    List<ShoppingListItem>? initialItems,
    ShoppingListDataService? dataService,
  })  : _dataService = dataService,
        _items = List<ShoppingListItem>.from(
          initialItems ?? SampleShoppingListData.initialItems(),
        );

  final ShoppingListDataService? _dataService;
  final List<ShoppingListItem> _items;
  int _customCounter = 1;
  String? _activeUid;
  bool _isLoading = false;
  String? _errorMessage;

  List<ShoppingListItem> get items => List.unmodifiable(_items);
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
      final remote = await service.fetchItems(_activeUid!);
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
      ..addAll(SampleShoppingListData.initialItems());
    notifyListeners();
  }

  void _syncItemIfConnected(ShoppingListItem item) {
    final service = _dataService;
    final uid = _activeUid;
    if (service == null || !service.isAvailable || uid == null || uid.isEmpty) {
      return;
    }
    service.upsertItem(uid: uid, item: item).catchError((Object error) {
      if (error is FirestoreFailure) {
        _errorMessage = error.message;
        notifyListeners();
      }
    });
  }

  void _deleteItemIfConnected(String itemId) {
    final service = _dataService;
    final uid = _activeUid;
    if (service == null || !service.isAvailable || uid == null || uid.isEmpty) {
      return;
    }
    service.deleteItem(uid: uid, itemId: itemId).catchError((Object error) {
      if (error is FirestoreFailure) {
        _errorMessage = error.message;
        notifyListeners();
      }
    });
  }

  List<ShoppingListItem> get unpurchasedItems =>
      List.unmodifiable(_items.where((item) => !item.isPurchased));

  List<ShoppingListItem> get purchasedItems =>
      List.unmodifiable(_items.where((item) => item.isPurchased));

  int quantityForProduct(String productId) {
    for (final item in _items) {
      if (item.productId == productId && !item.isPurchased) {
        return item.quantity;
      }
    }
    return 0;
  }

  bool containsProduct(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  ShoppingListItem addProduct(Product product, {int quantity = 1}) {
    final safeQty = quantity < 1 ? 1 : quantity;
    final existingIndex = _items.indexWhere(
      (item) => item.productId == product.id && !item.isPurchased,
    );
    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      final updated = existing.copyWith(quantity: existing.quantity + safeQty);
      _items[existingIndex] = updated;
      notifyListeners();
      _syncItemIfConnected(updated);
      return updated;
    }

    final estimate = ShoppingPriceResolver.fromProduct(product);
    final categoryName =
        SampleProductsData.categoryById(product.categoryId)?.name;
    final item = ShoppingListItem(
      id: 'shop-${product.id}-${_customCounter++}',
      productId: product.id,
      name: product.name,
      brand: product.brand,
      unit: product.unit,
      categoryLabel: categoryName,
      imageAsset: product.imageAsset,
      estimatedUnitPrice: estimate.unitPrice,
      storeName: estimate.storeName,
      quantity: safeQty,
    );
    _items.insert(0, item);
    notifyListeners();
    _syncItemIfConnected(item);
    return item;
  }

  ShoppingListItem addComparableProduct(
    ComparableProduct product, {
    int quantity = 1,
  }) {
    final safeQty = quantity < 1 ? 1 : quantity;
    final existingIndex = _items.indexWhere(
      (item) => item.productId == product.id && !item.isPurchased,
    );
    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      final updated = existing.copyWith(quantity: existing.quantity + safeQty);
      _items[existingIndex] = updated;
      notifyListeners();
      _syncItemIfConnected(updated);
      return updated;
    }

    final estimate = ShoppingPriceResolver.fromComparable(product);
    final item = ShoppingListItem(
      id: 'shop-${product.id}-${_customCounter++}',
      productId: product.id,
      name: product.name,
      brand: product.brand,
      unit: product.spec.displayLabel,
      categoryLabel: product.categoryLabel,
      imageAsset: product.imageAsset,
      estimatedUnitPrice: estimate.unitPrice,
      storeName: estimate.storeName,
      quantity: safeQty,
    );
    _items.insert(0, item);
    notifyListeners();
    _syncItemIfConnected(item);
    return item;
  }

  ShoppingListItem? addCustomItem({
    required String name,
    double? estimatedUnitPrice,
    int quantity = 1,
    String? unit,
    String? storeName,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final validPrice = (estimatedUnitPrice != null && estimatedUnitPrice > 0)
        ? estimatedUnitPrice
        : null;
    final item = ShoppingListItem(
      id: 'shop-custom-${_customCounter++}',
      name: trimmed,
      unit: unit?.trim().isEmpty == true ? null : unit?.trim(),
      estimatedUnitPrice: validPrice,
      storeName: storeName?.trim().isEmpty == true ? null : storeName?.trim(),
      quantity: quantity < 1 ? 1 : quantity,
    );
    _items.insert(0, item);
    notifyListeners();
    _syncItemIfConnected(item);
    return item;
  }

  void removeItem(String id) {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length != before) {
      notifyListeners();
      _deleteItemIfConnected(id);
    }
  }

  void removePurchased() {
    final toRemove =
        _items.where((item) => item.isPurchased).map((e) => e.id).toList();
    if (toRemove.isEmpty) {
      return;
    }
    _items.removeWhere((item) => item.isPurchased);
    notifyListeners();
    for (final id in toRemove) {
      _deleteItemIfConnected(id);
    }
  }

  void clearAll() {
    if (_items.isEmpty) {
      return;
    }
    final ids = _items.map((e) => e.id).toList();
    _items.clear();
    notifyListeners();
    for (final id in ids) {
      _deleteItemIfConnected(id);
    }
  }

  void setQuantity(String id, int quantity) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    final clamped = quantity < 1 ? 1 : quantity;
    if (_items[index].quantity == clamped) {
      return;
    }
    final updated = _items[index].copyWith(quantity: clamped);
    _items[index] = updated;
    notifyListeners();
    _syncItemIfConnected(updated);
  }

  void incrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    final updated = _items[index].copyWith(quantity: _items[index].quantity + 1);
    _items[index] = updated;
    notifyListeners();
    _syncItemIfConnected(updated);
  }

  void decrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].quantity <= 1) {
      return;
    }
    final updated = _items[index].copyWith(quantity: _items[index].quantity - 1);
    _items[index] = updated;
    notifyListeners();
    _syncItemIfConnected(updated);
  }

  void setPurchased(String id, bool isPurchased) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isPurchased == isPurchased) {
      return;
    }
    final updated = _items[index].copyWith(isPurchased: isPurchased);
    _items[index] = updated;
    notifyListeners();
    _syncItemIfConnected(updated);
  }

  void togglePurchased(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    final current = _items[index];
    final updated = current.copyWith(isPurchased: !current.isPurchased);
    _items[index] = updated;
    notifyListeners();
    _syncItemIfConnected(updated);
  }
}

class ShoppingListStoreScope extends InheritedNotifier<ShoppingListStore> {
  const ShoppingListStoreScope({
    super.key,
    required ShoppingListStore store,
    required super.child,
  }) : super(notifier: store);

  static ShoppingListStore? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ShoppingListStoreScope>()
        ?.notifier;
  }

  static ShoppingListStore of(BuildContext context) {
    final store = maybeOf(context);
    assert(store != null, 'No ShoppingListStoreScope found in widget tree.');
    return store!;
  }
}
