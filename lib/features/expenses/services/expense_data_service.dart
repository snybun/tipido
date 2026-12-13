import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../../budget/models/budget_models.dart';

/// Persists private user expense records under `expenses/{uid}_{expenseId}`.
/// Queries are strictly scoped to `userId == uid` to isolate accounts.
class ExpenseDataService {
  const ExpenseDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  static String documentId(String uid, String expenseId) =>
      '${uid.trim()}_${expenseId.trim()}';

  Future<List<BudgetExpense>> fetchUserExpenses(
    String uid, {
    int? limit,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return const [];
    }
    final docs = await client.queryCollection(
      FirestoreCollections.expenses,
      equalsFilters: {'userId': cleanUid},
      orderByField: 'date',
      descending: true,
      limit: limit,
    );
    return docs.map((doc) => fromFirestoreMap(doc.id, doc.data)).toList();
  }

  Future<void> saveExpense({
    required String uid,
    required BudgetExpense expense,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.expenses,
      documentId(cleanUid, expense.id),
      toFirestoreMap(uid: cleanUid, expense: expense),
      merge: true,
    );
  }

  Future<void> updateExpense({
    required String uid,
    required BudgetExpense expense,
  }) async {
    await saveExpense(uid: uid, expense: expense);
  }

  Future<void> deleteExpense({
    required String uid,
    required String expenseId,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || expenseId.trim().isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(
      FirestoreCollections.expenses,
      documentId(cleanUid, expenseId),
    );
  }

  static Map<String, dynamic> toFirestoreMap({
    required String uid,
    required BudgetExpense expense,
  }) {
    final normalizedDate = DateTime(
      expense.date.year,
      expense.date.month,
      expense.date.day,
    );
    return {
      'id': expense.id,
      'userId': uid,
      'title': expense.title.trim(),
      'amount': expense.amount,
      'category': expense.category.name,
      'date': normalizedDate.toIso8601String(),
      'note': expense.note,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  static BudgetExpense fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final rawDate = map['date'] is String
        ? DateTime.tryParse(map['date'] as String)
        : null;
    final date = rawDate ?? DateTime.now();

    return BudgetExpense(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : docId,
      title: (map['title'] as String? ?? '').trim(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      category: _parseCategory(map['category'] as String?),
      date: DateTime(date.year, date.month, date.day),
      note: map['note'] as String?,
    );
  }

  static ExpenseCategory _parseCategory(String? raw) {
    for (final category in ExpenseCategory.values) {
      if (category.name == raw) {
        return category;
      }
    }
    return ExpenseCategory.other;
  }
}
