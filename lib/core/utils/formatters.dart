import '../../models/app_settings.dart';

class AppFormatters {
  AppFormatters._();

  /// Formats an amount with thousand separators (e.g. `15,000` or `1,250.50`).
  static String formatNumber(double value, {int decimals = 0}) {
    final absValue = value.abs();
    final hasFraction = (absValue - absValue.roundToDouble()).abs() > 0.005;
    final fixed = hasFraction
        ? absValue.toStringAsFixed(decimals > 0 ? decimals : 2)
        : absValue.toStringAsFixed(0);

    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();

    for (var i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }

    if (parts.length > 1) {
      buffer.write('.');
      buffer.write(parts[1]);
    }

    return buffer.toString();
  }

  static String formatCurrency(
    double amount, {
    String symbol = '৳',
    bool showSign = false,
    bool isExpense = false,
  }) {
    final formatted = formatNumber(amount);
    if (showSign) {
      final sign = isExpense ? '-' : '+';
      return '$sign$symbol $formatted';
    }
    if (amount < 0) {
      return '-$symbol $formatted';
    }
    return '$symbol $formatted';
  }

  static String formatDate(DateTime date, AppLanguage language) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) {
      return language == AppLanguage.bn ? 'আজ' : 'Today';
    }
    if (diff == 1) {
      return language == AppLanguage.bn ? 'গতকাল' : 'Yesterday';
    }

    const enMonths = [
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
    const bnMonths = [
      'জানু',
      'ফেব্রু',
      'মার্চ',
      'এপ্রিল',
      'মে',
      'জুন',
      'জুলাই',
      'আগস্ট',
      'সেপ্টে',
      'অক্টো',
      'নভে',
      'ডিসে',
    ];

    final monthName = language == AppLanguage.bn
        ? bnMonths[date.month - 1]
        : enMonths[date.month - 1];

    return '${date.day} $monthName ${date.year}';
  }

  static String formatShortDay(DateTime date) {
    return '${date.day}/${date.month}';
  }
}
