import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_setup.dart';

class FirestoreFailure implements Exception {
  const FirestoreFailure({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  static String mapErrorCode(String code) {
    switch (code) {
      case 'firebase-not-configured':
        return FirebaseSetup.missingConfigHint;
      case 'permission-denied':
        return 'Access denied. Sign in with your own account to view or update this data.';
      case 'unauthenticated':
        return 'Please sign in before syncing your data.';
      case 'unavailable':
        return 'Cloud Firestore is temporarily unreachable. Please check your connection.';
      case 'not-found':
        return 'The requested record could not be found.';
      case 'deadline-exceeded':
        return 'The database request timed out. Please try again.';
      default:
        return 'A database error occurred ($code). Please try again.';
    }
  }

  @override
  String toString() => 'FirestoreFailure($code): $message';
}

class FirestoreDocumentSnapshot {
  const FirestoreDocumentSnapshot({
    required this.id,
    required this.data,
  });

  final String id;
  final Map<String, dynamic> data;
}

/// Reusable thin Firestore contract that separates database I/O from UI
/// widgets and allows deterministic testing of every data service.
abstract class FirestoreClient {
  bool get isAvailable;

  Future<FirestoreDocumentSnapshot?> getDocument(
    String collection,
    String docId,
  );

  Future<void> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  });

  Future<void> updateDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  );

  Future<void> deleteDocument(
    String collection,
    String docId,
  );

  Future<List<FirestoreDocumentSnapshot>> queryCollection(
    String collection, {
    Map<String, Object?> equalsFilters = const {},
    String? orderByField,
    bool descending = false,
    int? limit,
  });
}

class CloudFirestoreClient implements FirestoreClient {
  CloudFirestoreClient({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  @override
  bool get isAvailable => _firestore != null || FirebaseSetup.isFirestoreAvailable;

  FirebaseFirestore _requireFirestore() {
    if (!isAvailable) {
      throw const FirestoreFailure(
        code: 'firebase-not-configured',
        message: FirebaseSetup.missingConfigHint,
      );
    }
    return _firestore ?? FirebaseFirestore.instance;
  }

  FirestoreFailure _wrapError(Object error) {
    if (error is FirestoreFailure) {
      return error;
    }
    if (error is FirebaseException) {
      return FirestoreFailure(
        code: error.code,
        message: FirestoreFailure.mapErrorCode(error.code),
      );
    }
    return FirestoreFailure(
      code: 'unknown',
      message: 'Unexpected database error: $error',
    );
  }

  @override
  Future<FirestoreDocumentSnapshot?> getDocument(
    String collection,
    String docId,
  ) async {
    final db = _requireFirestore();
    try {
      final doc = await db.collection(collection).doc(docId).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return FirestoreDocumentSnapshot(id: doc.id, data: doc.data()!);
    } catch (error) {
      throw _wrapError(error);
    }
  }

  @override
  Future<void> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    final db = _requireFirestore();
    try {
      await db
          .collection(collection)
          .doc(docId)
          .set(data, SetOptions(merge: merge));
    } catch (error) {
      throw _wrapError(error);
    }
  }

  @override
  Future<void> updateDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    final db = _requireFirestore();
    try {
      await db.collection(collection).doc(docId).update(data);
    } catch (error) {
      throw _wrapError(error);
    }
  }

  @override
  Future<void> deleteDocument(
    String collection,
    String docId,
  ) async {
    final db = _requireFirestore();
    try {
      await db.collection(collection).doc(docId).delete();
    } catch (error) {
      throw _wrapError(error);
    }
  }

  @override
  Future<List<FirestoreDocumentSnapshot>> queryCollection(
    String collection, {
    Map<String, Object?> equalsFilters = const {},
    String? orderByField,
    bool descending = false,
    int? limit,
  }) async {
    final db = _requireFirestore();
    try {
      Query<Map<String, dynamic>> query = db.collection(collection);
      for (final entry in equalsFilters.entries) {
        query = query.where(entry.key, isEqualTo: entry.value);
      }
      if (orderByField != null) {
        query = query.orderBy(orderByField, descending: descending);
      }
      if (limit != null && limit > 0) {
        query = query.limit(limit);
      }
      final snapshot = await query.get();
      return snapshot.docs
          .map(
            (doc) => FirestoreDocumentSnapshot(id: doc.id, data: doc.data()),
          )
          .toList();
    } catch (error) {
      throw _wrapError(error);
    }
  }
}
