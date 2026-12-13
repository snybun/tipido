import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../models/notification_models.dart';

/// Persists private user notifications under `notifications/{uid}_{sanitizedKey}`.
/// Deterministic IDs derived from `dedupeKey` prevent duplicate notification records.
class NotificationDataService {
  const NotificationDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  static String documentId(String uid, String dedupeKey) {
    final safeKey = dedupeKey
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return '${uid.trim()}_$safeKey';
  }

  Future<List<AppNotification>> fetchNotifications(
    String uid, {
    int? limit,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.notifications,
      equalsFilters: {'userId': cleanUid},
      orderByField: 'createdAt',
      descending: true,
      limit: limit,
    );
    return docs.map((doc) => fromFirestoreMap(doc.id, doc.data)).toList();
  }

  Future<void> upsertNotification({
    required String uid,
    required AppNotification notification,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.notifications,
      documentId(cleanUid, notification.dedupeKey),
      toFirestoreMap(uid: cleanUid, notification: notification),
      merge: true,
    );
  }

  Future<void> updateReadStatus({
    required String uid,
    required String dedupeKey,
    required bool isRead,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.notifications,
      documentId(cleanUid, dedupeKey),
      {
        'userId': cleanUid,
        'dedupeKey': dedupeKey,
        'isRead': isRead,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      merge: true,
    );
  }

  Future<void> deleteNotification({
    required String uid,
    required String dedupeKey,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(
      FirestoreCollections.notifications,
      documentId(cleanUid, dedupeKey),
    );
  }

  static Map<String, dynamic> toFirestoreMap({
    required String uid,
    required AppNotification notification,
  }) {
    return {
      'id': notification.id,
      'userId': uid,
      'dedupeKey': notification.dedupeKey,
      'type': notification.type.name,
      'severity': notification.severity.name,
      'title': notification.title.trim(),
      'message': notification.message.trim(),
      'createdAt': notification.createdAt.toIso8601String(),
      'isRead': notification.isRead,
      'actionLabel': notification.actionLabel,
      'actionRoute': notification.actionRoute,
      'actionArgument': notification.actionArgument is String
          ? notification.actionArgument
          : null,
    };
  }

  static AppNotification fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final createdAt = map['createdAt'] is String
        ? DateTime.tryParse(map['createdAt'] as String)
        : null;

    return AppNotification(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      dedupeKey: (map['dedupeKey'] as String?)?.trim().isNotEmpty == true
          ? (map['dedupeKey'] as String).trim()
          : docId,
      type: _parseType(map['type'] as String?),
      severity: _parseSeverity(map['severity'] as String?),
      title: (map['title'] as String? ?? '').trim(),
      message: (map['message'] as String? ?? '').trim(),
      createdAt: createdAt ?? DateTime.now(),
      isRead: map['isRead'] as bool? ?? false,
      actionLabel: map['actionLabel'] as String?,
      actionRoute: map['actionRoute'] as String?,
      actionArgument: map['actionArgument'] as String?,
    );
  }

  static NotificationType _parseType(String? raw) {
    for (final value in NotificationType.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return NotificationType.announcement;
  }

  static NotificationSeverity _parseSeverity(String? raw) {
    for (final value in NotificationSeverity.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return NotificationSeverity.info;
  }
}
