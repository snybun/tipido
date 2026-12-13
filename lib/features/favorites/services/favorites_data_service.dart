import '../../../core/constants/app_assets.dart';
import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../models/favorite_product.dart';

/// Persists private user favorites under `favorites/{uid}_{productId}`.
/// Deterministic composite IDs guarantee zero duplicate favorites per user.
class FavoritesDataService {
  const FavoritesDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  static String documentId(String uid, String productId) =>
      '${uid.trim()}_${productId.trim()}';

  Future<List<FavoriteProduct>> fetchFavorites(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.favorites,
      equalsFilters: {'userId': cleanUid},
      orderByField: 'savedAt',
      descending: true,
    );
    return docs.map((doc) => fromFirestoreMap(doc.id, doc.data)).toList();
  }

  Future<void> saveFavorite({
    required String uid,
    required FavoriteProduct item,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.favorites,
      documentId(cleanUid, item.productId),
      toFirestoreMap(uid: cleanUid, item: item),
      merge: true,
    );
  }

  Future<void> removeFavorite({
    required String uid,
    required String productId,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || productId.trim().isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(
      FirestoreCollections.favorites,
      documentId(cleanUid, productId),
    );
  }

  static Map<String, dynamic> toFirestoreMap({
    required String uid,
    required FavoriteProduct item,
  }) {
    return {
      'userId': uid,
      'productId': item.productId,
      'name': item.name.trim(),
      'brand': item.brand.trim(),
      'unit': item.unit.trim(),
      'categoryLabel': item.categoryLabel.trim(),
      'imageAsset': item.imageAsset,
      'lowestSamplePrice': item.hasValidPrice ? item.lowestSamplePrice : null,
      'storeName': item.storeName,
      'potentialSavings': item.potentialSavings,
      'savedAt': item.savedAt.toIso8601String(),
    };
  }

  static FavoriteProduct fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final rawPrice = (map['lowestSamplePrice'] as num?)?.toDouble();
    final savedAt = map['savedAt'] is String
        ? DateTime.tryParse(map['savedAt'] as String)
        : null;

    return FavoriteProduct(
      productId: (map['productId'] as String?)?.trim().isNotEmpty == true
          ? (map['productId'] as String).trim()
          : docId,
      name: (map['name'] as String? ?? '').trim(),
      brand: (map['brand'] as String? ?? '').trim(),
      unit: (map['unit'] as String? ?? '').trim(),
      categoryLabel: (map['categoryLabel'] as String? ?? 'General').trim(),
      imageAsset: (map['imageAsset'] as String?)?.isNotEmpty == true
          ? map['imageAsset'] as String
          : AppAssets.productCookingOil,
      lowestSamplePrice: (rawPrice != null && rawPrice > 0) ? rawPrice : null,
      storeName: map['storeName'] as String?,
      potentialSavings: (map['potentialSavings'] as num?)?.toDouble() ?? 0,
      savedAt: savedAt ?? DateTime.now(),
    );
  }
}
