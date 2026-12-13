import '../../../core/constants/app_assets.dart';
import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../data/sample_products_data.dart';
import '../models/product.dart';

class FirestoreProductRecord {
  const FirestoreProductRecord({
    required this.id,
    required this.name,
    required this.brand,
    required this.unit,
    required this.description,
    required this.categoryId,
    this.imageAsset = AppAssets.productCookingOil,
    this.size = '',
    this.quantity = 1,
    this.variant = 'Standard',
    this.alternativeIds = const [],
    this.isSampleData = true,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String brand;
  final String unit;
  final String description;
  final String categoryId;
  final String imageAsset;
  final String size;
  final int quantity;
  final String variant;
  final List<String> alternativeIds;
  final bool isSampleData;
  final DateTime? updatedAt;

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'name': name.trim(),
      'brand': brand.trim(),
      'unit': unit.trim(),
      'description': description.trim(),
      'categoryId': categoryId.trim(),
      'imageAsset': imageAsset,
      'size': size.trim(),
      'quantity': quantity < 1 ? 1 : quantity,
      'variant': variant.trim(),
      'alternativeIds': alternativeIds,
      'isSampleData': isSampleData,
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static FirestoreProductRecord fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final rawAlts = map['alternativeIds'];
    final altIds = rawAlts is List
        ? rawAlts.whereType<String>().toList()
        : const <String>[];

    return FirestoreProductRecord(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      name: (map['name'] as String? ?? '').trim(),
      brand: (map['brand'] as String? ?? '').trim(),
      unit: (map['unit'] as String? ?? '').trim(),
      description: (map['description'] as String? ?? '').trim(),
      categoryId: (map['categoryId'] as String? ?? 'groceries').trim(),
      imageAsset: (map['imageAsset'] as String?)?.isNotEmpty == true
          ? map['imageAsset'] as String
          : AppAssets.productCookingOil,
      size: (map['size'] as String? ?? '').trim(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      variant: (map['variant'] as String? ?? 'Standard').trim(),
      alternativeIds: altIds,
      isSampleData: map['isSampleData'] as bool? ?? true,
      updatedAt: map['updatedAt'] is String
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }
}

/// Manages product catalog records in the `products` Cloud Firestore collection.
/// Uses deterministic product IDs to avoid duplicate product documents.
class ProductDataService {
  const ProductDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  Future<List<FirestoreProductRecord>> fetchProducts({
    String? categoryId,
    int? limit,
  }) async {
    if (!client.isAvailable) {
      return const [];
    }
    final filters = <String, Object?>{
      if (categoryId != null && categoryId.trim().isNotEmpty)
        'categoryId': categoryId.trim(),
    };
    final docs = await client.queryCollection(
      FirestoreCollections.products,
      equalsFilters: filters,
      orderByField: 'name',
      limit: limit,
    );
    return docs
        .map((doc) => FirestoreProductRecord.fromFirestoreMap(doc.id, doc.data))
        .toList();
  }

  Future<FirestoreProductRecord?> fetchProductById(String productId) async {
    final cleanId = productId.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return null;
    }
    final doc = await client.getDocument(
      FirestoreCollections.products,
      cleanId,
    );
    if (doc == null) {
      return null;
    }
    return FirestoreProductRecord.fromFirestoreMap(doc.id, doc.data);
  }

  Future<void> upsertProduct(FirestoreProductRecord record) async {
    final cleanId = record.id.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.products,
      cleanId,
      record.toFirestoreMap(),
      merge: true,
    );
  }

  Future<void> deleteProduct(String productId) async {
    final cleanId = productId.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(FirestoreCollections.products, cleanId);
  }

  /// Returns Firestore products joined with valid offers when available, or
  /// falls back cleanly to clearly labeled sample catalog products.
  Future<({List<Product> products, bool isUsingSampleFallback})>
      fetchCatalogOrSampleFallback({
    Map<String, List<StorePriceOffer>> offersByProductId = const {},
  }) async {
    if (!client.isAvailable) {
      return (
        products: SampleProductsData.products,
        isUsingSampleFallback: true,
      );
    }
    final records = await fetchProducts();
    if (records.isEmpty) {
      return (
        products: SampleProductsData.products,
        isUsingSampleFallback: true,
      );
    }

    final mapped = <Product>[];
    for (final record in records) {
      final offers = offersByProductId[record.id] ?? const [];
      if (offers.isEmpty) {
        continue;
      }
      mapped.add(
        Product(
          id: record.id,
          name: record.name,
          brand: record.brand,
          unit: record.unit,
          description: record.description,
          categoryId: record.categoryId,
          imageAsset: record.imageAsset,
          offers: offers,
          alternativeIds: record.alternativeIds,
        ),
      );
    }

    if (mapped.isEmpty) {
      return (
        products: SampleProductsData.products,
        isUsingSampleFallback: true,
      );
    }

    return (products: mapped, isUsingSampleFallback: false);
  }
}
