import 'package:fawateer/models/receipt.dart';
import 'package:fawateer/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

ReceiptSummary receiptAt(String issuedAt) {
  return ReceiptSummary(
    id: 1,
    merchantName: 'Test Shop',
    issuedAt: DateTime.parse(issuedAt),
    total: 10,
    category: 'FOOD',
    source: 'ZERO_TOUCH',
  );
}

void main() {
  // In the app Flutter loads the date names; in a plain test we load them ourselves.
  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  test('Receipts are grouped by month in Saudi time, newest month first', () {
    final receipts = [
      receiptAt('2026-10-03T20:15:00+03:00'),
      // 22:30 UTC on 30 September is already 01:30 on 1 October in Riyadh.
      receiptAt('2026-09-30T22:30:00Z'),
      receiptAt('2026-09-15T12:00:00+03:00'),
    ];

    final groups = groupByMonth(receipts);

    expect(groups.keys.toList(), [DateTime(2026, 10), DateTime(2026, 9)]);
    expect(groups[DateTime(2026, 10)]!.length, 2);
    expect(groups[DateTime(2026, 9)]!.length, 1);
  });

  test('Analytics period titles: week, month, 3 months and year', () {
    expect(formatPeriod('WEEK', DateTime(2026, 10, 4), DateTime(2026, 10, 10), 'en'), '4 Oct – 10 Oct 2026');
    expect(formatPeriod('MONTH', DateTime(2026, 10, 1), DateTime(2026, 10, 31), 'en'), 'October 2026');
    expect(formatPeriod('THREE_MONTHS', DateTime(2026, 8, 1), DateTime(2026, 10, 31), 'en'), 'Aug 2026 – Oct 2026');
    expect(formatPeriod('YEAR', DateTime(2026, 1, 1), DateTime(2026, 12, 31), 'en'), '2026');
  });

  test('Money is shown with 2 decimals and the currency in the right language', () {
    expect(formatMoney(1234.5, true), '1,234.50 ر.س');
    expect(formatMoney(1234.5, false), 'SAR 1,234.50');
  });
}
