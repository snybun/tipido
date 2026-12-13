import 'package:material_ui/material_ui.dart';

import '../../compare/models/comparison_models.dart';
import '../../explore/data/sample_products_data.dart';
import '../../explore/models/product.dart';
import '../data/sample_shopping_list_data.dart';
import '../models/shopping_list_models.dart';
import '../utils/shopping_price_resolver.dart';

class ShoppingListStore extends ChangeNotifier {
  ShoppingListStore({
    List<ShoppingListItem>? initialItems,
  }) : _items = List<ShoppingListItem>.from(
          initialItems ?? SampleShoppingListData.initialItems(),
        );

  final List<ShoppingListItem> _items;
  int _customCounter = 1;

  List<ShoppingListItem> get items => List.unmodifiable(_items);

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
      return updated;
    }

    final estimate = ShoppingPriceResolver.fromComparable(product);
    final item = ShoppingListItem(
      id: 'shop-${product.id}-${_customCounter++}',
      productId: product.id,
      name: product.name,
      brand: product.brand,
      unit: product.spec.summaryLabel,
      categoryLabel: product.categoryLabel,
      imageAsset: product.imageAsset,
      estimatedUnitPrice: estimate.unitPrice,
      storeName: estimate.storeName,
      quantity: safeQty,
    );
    _items.insert(0, item);
    notifyListeners();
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
    return item;
  }

  void removeItem(String id) {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length != before) {
      notifyListeners();
    }
  }

  void removePurchased() {
    final before = _items.length;
    _items.removeWhere((item) => item.isPurchased);
    if (_items.length != before) {
      notifyListeners();
    }
  }

  void clearAll() {
    if (_items.isEmpty) {
      return;
    }
    _items.clear();
    notifyListeners();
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
    _items[index] = _items[index].copyWith(quantity: clamped);
    notifyListeners();
  }

  void incrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    _items[index] = _items[index].copyWith(quantity: _items[index].quantity + 1);
    notifyListeners();
  }

  void decrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].quantity <= 1) {
      return;
    }
    _items[index] = _items[index].copyWith(quantity: _items[index].quantity - 1);
    notifyListeners();
  }

  void setPurchased(String id, bool isPurchased) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isPurchased == isPurchased) {
      return;
    }
    _items[index] = _items[index].copyWith(isPurchased: isPurchased);
    notifyListeners();
  }

  void togglePurchased(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }
    final current = _items[index];
    _items[index] = current.copyWith(isPurchased: !current.isPurchased);
    notifyListeners();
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
