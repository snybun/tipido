import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../models/budget_models.dart';

/// Persists a user's private budget limits under `budgets/{uid}`.
/// Using `uid` as the document ID guarantees one budget document per account
/// and avoids duplicate budget records.
class BudgetDataService {
  const BudgetDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  Future<BudgetPlan?> fetchBudgetPlan(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return null;
    }
    final doc = await client.getDocument(
      FirestoreCollections.budgets,
      cleanUid,
    );
    if (doc == null) {
      return null;
    }
    return fromFirestoreMap(doc.data);
  }

  Future<void> saveBudgetPlan({
    required String uid,
    required BudgetPlan plan,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.budgets,
      cleanUid,
      toFirestoreMap(uid: cleanUid, plan: plan),
      merge: true,
    );
  }

  Future<void> deleteBudgetPlan(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(FirestoreCollections.budgets, cleanUid);
  }

  static Map<String, dynamic> toFirestoreMap({
    required String uid,
    required BudgetPlan plan,
  }) {
    return {
      'userId': uid,
      'dailyLimit': plan.dailyLimit,
      'weeklyLimit': plan.weeklyLimit,
      'monthlyLimit': plan.monthlyLimit,
      'remindersEnabled': plan.remindersEnabled,
      'reminderThresholdPercent': plan.reminderThresholdPercent,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  static BudgetPlan fromFirestoreMap(Map<String, dynamic> map) {
    final daily = (map['dailyLimit'] as num?)?.toDouble();
    final weekly = (map['weeklyLimit'] as num?)?.toDouble();
    final monthly = (map['monthlyLimit'] as num?)?.toDouble();
    return BudgetPlan(
      dailyLimit: (daily != null && daily > 0) ? daily : null,
      weeklyLimit: (weekly != null && weekly > 0) ? weekly : null,
      monthlyLimit: (monthly != null && monthly > 0) ? monthly : null,
      remindersEnabled: map['remindersEnabled'] as bool? ?? true,
      reminderThresholdPercent:
          (map['reminderThresholdPercent'] as num?)?.toInt() ?? 80,
    );
  }
}
