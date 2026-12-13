class CurrencyFormatter {
  const CurrencyFormatter._();

  static String formatPeso(double amount) {
    final rounded = amount.round();
    final isNegative = rounded < 0;
    final whole = rounded.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final remaining = whole.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(whole[i]);
    }
    return isNegative ? '-₱$buffer' : '₱$buffer';
  }

  static String formatCompactPeso(double amount) {
    final isNegative = amount < 0;
    final absAmount = amount.abs();
    if (absAmount >= 1000) {
      final thousands = absAmount / 1000;
      final formatted = thousands == thousands.roundToDouble()
          ? thousands.toStringAsFixed(0)
          : thousands.toStringAsFixed(1);
      return isNegative ? '-${formatted}k' : '${formatted}k';
    }
    return amount.round().toString();
  }
}
