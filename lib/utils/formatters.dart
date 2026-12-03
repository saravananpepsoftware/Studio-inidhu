/// Formatting helpers for currency, dates, measurements, and fabric meters.
class AppFormatters {
  AppFormatters._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats monetary values using Indian rupee grouping (e.g. ₹12,450).
  static String currency(double amount, {String symbol = '₹', bool showDecimals = false}) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final formatted = showDecimals ? absVal.toStringAsFixed(2) : absVal.round().toString();
    final parts = formatted.split('.');
    final intPart = parts[0];

    String grouped;
    if (intPart.length <= 3) {
      grouped = intPart;
    } else {
      final lastThree = intPart.substring(intPart.length - 3);
      final chunks = <String>[];
      var remaining = intPart.substring(0, intPart.length - 3);
      while (remaining.length > 2) {
        chunks.insert(0, remaining.substring(remaining.length - 2));
        remaining = remaining.substring(0, remaining.length - 2);
      }
      if (remaining.isNotEmpty) {
        chunks.insert(0, remaining);
      }
      grouped = '${chunks.join(',')},$lastThree';
    }

    final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
    return '${isNegative ? '-' : ''}$symbol$grouped$decimalPart';
  }

  /// Formats a date as `01 Dec 2026`.
  static String date(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = _months[dt.month - 1];
    return '$day $month ${dt.year}';
  }

  /// Formats date and time cleanly as `01 Dec 2026, 10:15 AM`.
  static String dateTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${date(dt)}, $hour12:$min $period';
  }

  /// Formats a numeric measurement in inches with up to 2 clean decimal digits.
  static String inches(double value) {
    return '${cleanNumber(value)}"';
  }

  /// Formats meters cleanly, e.g. `2.75 m`.
  static String meters(double value) {
    return '${value.toStringAsFixed(2)} m';
  }

  /// Formats a decimal without trailing `.0` when integer.
  static String cleanNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(value * 10 == (value * 10).roundToDouble() ? 1 : 2);
  }
}
