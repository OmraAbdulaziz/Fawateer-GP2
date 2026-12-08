import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/receipt.dart';

/// Saudi time is always UTC+3 (no daylight saving), whatever the phone's time zone.
DateTime toRiyadhTime(DateTime time) {
  return time.toUtc().add(const Duration(hours: 3));
}

/// 1234.5 -> "1,234.50 ر.س" (Arabic) or "SAR 1,234.50" (English).
String formatMoney(double amount, bool arabic) {
  final number = NumberFormat('#,##0.00', 'en').format(amount);
  return arabic ? '$number ر.س' : 'SAR $number';
}

/// 1234.5 -> "1,234.50" (the number alone, for screens that set the currency smaller).
String formatAmount(double amount) {
  return NumberFormat('#,##0.00', 'en').format(amount);
}

String currencyLabel(bool arabic) => arabic ? 'ر.س' : 'SAR';

/// "53.1%". The invisible marks \u2066 ... \u2069 keep the % sign next to the number
/// inside Arabic (right-to-left) text; without them Arabic shows "%53.1".
String percentText(String number) {
  return '\u2066$number%\u2069';
}

/// Mixed Arabic/English text like "ضمان سنتين / 2-year warranty". Each part gets its own direction
/// (\u2068 ... \u2069), so the English part is not shown as "year warranty-2" in an Arabic line.
String mixedText(String text) {
  final parts = <String>[];
  for (final part in text.split(' / ')) {
    parts.add('\u2068$part\u2069');
  }
  return parts.join(' / ');
}

/// "3 Oct 2026" / "3 أكتوبر 2026"
String formatDate(DateTime date, String locale) {
  return DateFormat('d MMM yyyy', locale).format(date);
}

/// "3 Oct 2026, 8:15 PM" in Saudi time.
String formatDateTime(DateTime time, String locale) {
  return DateFormat('d MMM yyyy, h:mm a', locale).format(toRiyadhTime(time));
}

/// "October 2026" / "أكتوبر 2026"
String formatMonth(DateTime month, String locale) {
  return DateFormat('MMMM yyyy', locale).format(month);
}

/// The title of an analytics period:
/// a week "4 Oct – 10 Oct 2026", a month "October 2026", a year "2026", 3 or 6 months "Aug 2026 – Oct 2026".
String formatPeriod(String period, DateTime from, DateTime to, String locale) {
  if (period == 'WEEK') {
    return '${DateFormat('d MMM', locale).format(from)} – ${DateFormat('d MMM yyyy', locale).format(to)}';
  }
  if (period == 'MONTH') {
    return formatMonth(from, locale);
  }
  if (period == 'YEAR') {
    return '${from.year}';
  }
  return '${DateFormat('MMM yyyy', locale).format(from)} – ${DateFormat('MMM yyyy', locale).format(to)}';
}

/// The source badge text: Zero-Touch (through the Hub), Scanned or Manual.
String sourceName(String source, AppLocalizations t) {
  if (source == 'SCANNED') return t.sourceScanned;
  if (source == 'MANUAL') return t.sourceManual;
  return t.sourceZeroTouch;
}

/// The countdown text of a deadline: "4 days left", "Ends today" or "Ended".
String daysLeftText(int daysLeft, AppLocalizations t) {
  if (daysLeft < 0) return t.expired;
  return t.daysLeft(daysLeft);
}

/// Groups receipts by month in Saudi time. The list comes newest first, so the months do too.
Map<DateTime, List<ReceiptSummary>> groupByMonth(List<ReceiptSummary> receipts) {
  final groups = <DateTime, List<ReceiptSummary>>{};
  for (final receipt in receipts) {
    final time = toRiyadhTime(receipt.issuedAt);
    final month = DateTime(time.year, time.month);
    groups.putIfAbsent(month, () => []);
    groups[month]!.add(receipt);
  }
  return groups;
}
