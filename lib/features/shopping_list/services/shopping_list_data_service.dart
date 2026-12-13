import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../models/shopping_list_models.dart';

/// Persists private user shopping list items under `shopping_lists/{uid}_{itemId}`.
class ShoppingListDataService {
  const ShoppingListDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  static String documentId(String uid, String itemId) =>
      '${uid.trim()}_${itemId.trim()}';

  Future<List<ShoppingListItem>> fetchItems(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.shoppingLists,
      equalsFilters: {'userId': cleanUid},
      orderByField: 'isPurchased',
    );
    return docs.map((doc) => fromFirestoreMap(doc.id, doc.data)).toList();
  }

  Future<void> upsertItem({
    required String uid,
    required ShoppingListItem item,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.shoppingLists,
      documentId(cleanUid, item.id),
      toFirestoreMap(uid: cleanUid, item: item),
      merge: true,
    );
  }

  Future<void> deleteItem({
    required String uid,
    required String itemId,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || itemId.trim().isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(
      FirestoreCollections.shoppingLists,
      documentId(cleanUid, itemId),
    );
  }

  static Map<String, dynamic> toFirestoreMap({
    required String uid,
    required ShoppingListItem item,
  }) {
    return {
      'id': item.id,
      'userId': uid,
      'productId': item.productId,
      'name': item.name.trim(),
      'brand': item.brand,
      'unit': item.unit,
      'categoryLabel': item.categoryLabel,
      'imageAsset': item.imageAsset,
      'estimatedUnitPrice': item.hasValidPrice ? item.estimatedUnitPrice : null,
      'storeName': item.storeName,
      'quantity': item.quantity < 1 ? 1 : item.quantity,
      'isPurchased': item.isPurchased,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  static ShoppingListItem fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final rawPrice = (map['estimatedUnitPrice'] as num?)?.toDouble();
    final qty = (map['quantity'] as num?)?.toInt() ?? 1;

    return ShoppingListItem(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      productId: map['productId'] as String?,
      name: (map['name'] as String? ?? '').trim(),
      brand: map['brand'] as String?,
      unit: map['unit'] as String?,
      categoryLabel: map['categoryLabel'] as String?,
      imageAsset: map['imageAsset'] as String?,
      estimatedUnitPrice: (rawPrice != null && rawPrice > 0) ? rawPrice : null,
      storeName: map['storeName'] as String?,
      quantity: qty < 1 ? 1 : qty,
      isPurchased: map['isPurchased'] as bool? ?? false,
    );
  }
}
