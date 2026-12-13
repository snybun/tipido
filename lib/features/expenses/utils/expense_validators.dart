import '../models/expense_models.dart';

class ExpenseValidators {
  ExpenseValidators._();

  static const double maxReasonableAmount = 10000000;

  static String? validateTitle(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Enter a product or expense name.';
    }
    if (trimmed.length > 80) {
      return 'Keep the expense name under 80 characters.';
    }
    return null;
  }

  static double? parseAmount(String raw) {
    final cleaned = raw.trim().replaceAll('₱', '').replaceAll(',', '').trim();
    if (cleaned.isEmpty) {
      return null;
    }
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) {
      return null;
    }
    return parsed;
  }

  static String? validateAmount(String raw) {
    if (raw.trim().isEmpty) {
      return 'Enter the purchase price.';
    }
    final parsed = parseAmount(raw);
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid price greater than ₱0.';
    }
    if (parsed > maxReasonableAmount) {
      return 'Enter a realistic expense amount.';
    }
    return null;
  }

  static String? validateDate(DateTime date, DateTime referenceDate) {
    final target = DateTime(date.year, date.month, date.day);
    final limit = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    if (target.isAfter(limit)) {
      return 'Transaction date cannot be in the future.';
    }
    return null;
  }

  static ExpenseValidationResult validateAll({
    required String rawTitle,
    required String rawAmount,
    required DateTime date,
    required DateTime referenceDate,
  }) {
    return ExpenseValidationResult(
      titleError: validateTitle(rawTitle),
      amountError: validateAmount(rawAmount),
      dateError: validateDate(date, referenceDate),
    );
  }
}
