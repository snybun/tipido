import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';

class FirestoreStoreRecord {
  const FirestoreStoreRecord({
    required this.id,
    required this.name,
    required this.branchLabel,
    this.distanceKm = 0,
    this.address,
    this.isSampleData = true,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String branchLabel;
  final double distanceKm;
  final String? address;
  final bool isSampleData;
  final DateTime? updatedAt;

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id.trim(),
      'name': name.trim(),
      'branchLabel': branchLabel.trim(),
      'distanceKm': distanceKm < 0 ? 0 : distanceKm,
      'address': address?.trim().isEmpty == true ? null : address?.trim(),
      'isSampleData': isSampleData,
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static FirestoreStoreRecord fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    return FirestoreStoreRecord(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      name: (map['name'] as String? ?? '').trim(),
      branchLabel: (map['branchLabel'] as String? ?? '').trim(),
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
      address: map['address'] as String?,
      isSampleData: map['isSampleData'] as bool? ?? true,
      updatedAt: map['updatedAt'] is String
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }
}

/// Manages store directory records in the `stores` Cloud Firestore collection.
/// Uses deterministic store IDs to prevent duplicate store entries.
class StoreDataService {
  const StoreDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  Future<List<FirestoreStoreRecord>> fetchStores({int? limit}) async {
    if (!client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.stores,
      orderByField: 'name',
      limit: limit,
    );
    return docs
        .map((doc) => FirestoreStoreRecord.fromFirestoreMap(doc.id, doc.data))
        .toList();
  }

  Future<FirestoreStoreRecord?> fetchStoreById(String storeId) async {
    final cleanId = storeId.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return null;
    }
    final doc = await client.getDocument(
      FirestoreCollections.stores,
      cleanId,
    );
    if (doc == null) {
      return null;
    }
    return FirestoreStoreRecord.fromFirestoreMap(doc.id, doc.data);
  }

  Future<void> upsertStore(FirestoreStoreRecord record) async {
    final cleanId = record.id.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.stores,
      cleanId,
      record.toFirestoreMap(),
      merge: true,
    );
  }

  Future<void> deleteStore(String storeId) async {
    final cleanId = storeId.trim();
    if (cleanId.isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(FirestoreCollections.stores, cleanId);
  }
}
