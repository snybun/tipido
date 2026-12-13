import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../../explore/data/sample_products_data.dart';
import '../../explore/services/product_data_service.dart';
import '../data/sample_comparison_data.dart';
import '../models/comparison_models.dart';
import 'store_data_service.dart';

/// Represents a manually maintained or verified price listing stored under
/// `product_prices/{productId}_{storeId}`.
/// Firebase does not automatically provide store prices; [sourceLabel] and
/// [isSampleData] document the origin transparently.
class FirestoreProductPriceRecord {
  const FirestoreProductPriceRecord({
    required this.id,
    required this.productId,
    required this.storeId,
    required this.storeName,
    this.branchLabel = '',
    this.distanceKm = 0,
    required this.price,
    required this.size,
    this.quantity = 1,
    this.variant = 'Standard',
    this.availability = StoreAvailability.unknown,
    this.sourceLabel = 'Manually maintained database record',
    this.isSampleData = true,
    this.updatedAt,
  });

  final String id;
  final String productId;
  final String storeId;
  final String storeName;
  final String branchLabel;
  final double distanceKm;
  final double? price;
  final String size;
  final int quantity;
  final String variant;
  final StoreAvailability availability;
  final String sourceLabel;
  final bool isSampleData;
  final DateTime? updatedAt;

  static String compositeId(String productId, String storeId) =>
      '${productId.trim()}_${storeId.trim()}';

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id.trim(),
      'productId': productId.trim(),
      'storeId': storeId.trim(),
      'storeName': storeName.trim(),
      'branchLabel': branchLabel.trim(),
      'distanceKm': distanceKm < 0 ? 0 : distanceKm,
      'price': (price != null && price! > 0) ? price : null,
      'size': size.trim(),
      'quantity': quantity < 1 ? 1 : quantity,
      'variant': variant.trim(),
      'availability': availability.name,
      'sourceLabel': sourceLabel.trim(),
      'isSampleData': isSampleData,
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static FirestoreProductPriceRecord fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final rawPrice = (map['price'] as num?)?.toDouble();
    return FirestoreProductPriceRecord(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      productId: (map['productId'] as String? ?? '').trim(),
      storeId: (map['storeId'] as String? ?? '').trim(),
      storeName: (map['storeName'] as String? ?? '').trim(),
      branchLabel: (map['branchLabel'] as String? ?? '').trim(),
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
      price: (rawPrice != null && rawPrice > 0) ? rawPrice : null,
      size: (map['size'] as String? ?? '').trim(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      variant: (map['variant'] as String? ?? 'Standard').trim(),
      availability: _parseAvailability(map['availability'] as String?),
      sourceLabel: (map['sourceLabel'] as String?)?.trim().isNotEmpty == true
          ? (map['sourceLabel'] as String).trim()
          : 'Manually maintained database record',
      isSampleData: map['isSampleData'] as bool? ?? true,
      updatedAt: map['updatedAt'] is String
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }

  static StoreAvailability _parseAvailability(String? raw) {
    for (final value in StoreAvailability.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return StoreAvailability.unknown;
  }

  StorePriceListing toStorePriceListing({FirestoreStoreRecord? store}) {
    return StorePriceListing(
      id: id,
      storeName: store?.name.isNotEmpty == true ? store!.name : storeName,
      branchLabel: store?.branchLabel.isNotEmpty == true
          ? store!.branchLabel
          : branchLabel,
      distanceKm: store != null && store.distanceKm > 0
          ? store.distanceKm
          : distanceKm,
      samplePrice: price,
      availability: availability,
      spec: ProductSpec(
        size: size,
        quantity: quantity,
        variant: variant,
      ),
    );
  }
}

/// Manages product price listings in the `product_prices` Firestore collection.
/// Enforces composite IDs (`{productId}_{storeId}`) to prevent duplicate entries.
class ProductPriceDataService {
  const ProductPriceDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  Future<List<FirestoreProductPriceRecord>> fetchPricesForProduct(
    String productId,
  ) async {
    final cleanId = productId.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.productPrices,
      equalsFilters: {'productId': cleanId},
      orderByField: 'price',
    );
    return docs
        .map(
          (doc) => FirestoreProductPriceRecord.fromFirestoreMap(doc.id, doc.data),
        )
        .toList();
  }

  Future<List<FirestoreProductPriceRecord>> fetchAllPrices({int? limit}) async {
    if (!client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.productPrices,
      limit: limit,
    );
    return docs
        .map(
          (doc) => FirestoreProductPriceRecord.fromFirestoreMap(doc.id, doc.data),
        )
        .toList();
  }

  Future<void> upsertPriceRecord(FirestoreProductPriceRecord record) async {
    if (!client.isAvailable ||
        record.productId.trim().isEmpty ||
        record.storeId.trim().isEmpty) {
      return;
    }
    final docId = record.id.trim().isNotEmpty
        ? record.id.trim()
        : FirestoreProductPriceRecord.compositeId(
            record.productId,
            record.storeId,
          );
    await client.setDocument(
      FirestoreCollections.productPrices,
      docId,
      record.toFirestoreMap(),
      merge: true,
    );
  }

  Future<void> deletePriceRecord(String priceRecordId) async {
    final cleanId = priceRecordId.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(FirestoreCollections.productPrices, cleanId);
  }

  ComparableProduct buildComparableProduct({
    required FirestoreProductRecord product,
    required List<FirestoreProductPriceRecord> prices,
    Map<String, FirestoreStoreRecord> storesById = const {},
  }) {
    final categoryName =
        SampleProductsData.categoryById(product.categoryId)?.name ??
            product.categoryId;

    return ComparableProduct(
      id: product.id,
      name: product.name,
      brand: product.brand,
      categoryLabel: categoryName,
      description: product.description,
      imageAsset: product.imageAsset,
      spec: ProductSpec(
        size: product.size.isNotEmpty ? product.size : product.unit,
        quantity: product.quantity,
        variant: product.variant,
      ),
      listings: prices
          .map(
            (price) => price.toStorePriceListing(
              store: storesById[price.storeId],
            ),
          )
          .toList(),
    );
  }

  /// Loads Firestore-backed comparable products or falls back cleanly to
  /// clearly labeled sample comparison products when unconfigured/empty.
  Future<({List<ComparableProduct> products, bool isUsingSampleFallback})>
      loadComparableCatalogOrFallback({
    required ProductDataService productService,
    required StoreDataService storeService,
  }) async {
    if (!client.isAvailable) {
      return (
        products: SampleComparisonData.products,
        isUsingSampleFallback: true,
      );
    }

    final products = await productService.fetchProducts();
    if (products.isEmpty) {
      return (
        products: SampleComparisonData.products,
        isUsingSampleFallback: true,
      );
    }

    final stores = await storeService.fetchStores();
    final storesById = {for (final s in stores) s.id: s};
    final allPrices = await fetchAllPrices();
    final pricesByProduct = <String, List<FirestoreProductPriceRecord>>{};
    for (final price in allPrices) {
      pricesByProduct
          .putIfAbsent(price.productId, () => <FirestoreProductPriceRecord>[])
          .add(price);
    }

    final mapped = products
        .map(
          (product) => buildComparableProduct(
            product: product,
            prices: pricesByProduct[product.id] ?? const [],
            storesById: storesById,
          ),
        )
        .toList();

    return (products: mapped, isUsingSampleFallback: false);
  }
}
