/// Formats integer Rupiah amounts using dot thousand separators (e.g. `Rp 185.000`).
abstract final class CurrencyFormatter {
  static String formatIdr(int amount, {bool withPrefix = true}) {
    final formatted = formatNumber(amount);
    return withPrefix ? 'Rp $formatted' : formatted;
  }

  static String formatNumber(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }
    return isNegative ? '-${buffer.toString()}' : buffer.toString();
  }
}

