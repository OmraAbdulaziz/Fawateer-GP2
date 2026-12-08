import 'dashboard.dart';

/// One bar of the trend chart: a day (weekly view) or a month (date = first day of the month).
class TrendPoint {
  final DateTime date;
  final double total;

  TrendPoint({required this.date, required this.total});

  factory TrendPoint.fromJson(Map<String, dynamic> json) {
    return TrendPoint(
      date: DateTime.parse(json['date']),
      total: (json['total'] as num).toDouble(),
    );
  }
}

/// How much was spent at one merchant, and in how many receipts.
class MerchantTotal {
  final String merchantName;
  final double total;
  final int receiptCount;

  MerchantTotal({required this.merchantName, required this.total, required this.receiptCount});

  factory MerchantTotal.fromJson(Map<String, dynamic> json) {
    return MerchantTotal(
      merchantName: json['merchantName'],
      total: (json['total'] as num).toDouble(),
      receiptCount: json['receiptCount'],
    );
  }
}

/// Everything the analytics screen shows for one period (GET /api/analytics).
class Analytics {
  final String period; // WEEK, MONTH, THREE_MONTHS, SIX_MONTHS or YEAR
  final DateTime from; // first day of the period
  final DateTime to; // last day of the period
  final double total;
  final double previousTotal;
  final double? changePercent; // null when the previous period had no spending
  final int receiptCount;
  final List<CategoryAmount> byCategory;
  final List<TrendPoint> trend;
  final List<MerchantTotal> topMerchants;

  Analytics({
    required this.period,
    required this.from,
    required this.to,
    required this.total,
    required this.previousTotal,
    required this.changePercent,
    required this.receiptCount,
    required this.byCategory,
    required this.trend,
    required this.topMerchants,
  });

  factory Analytics.fromJson(Map<String, dynamic> json) {
    final byCategory = <CategoryAmount>[];
    for (final item in json['byCategory']) {
      byCategory.add(CategoryAmount.fromJson(item));
    }
    final trend = <TrendPoint>[];
    for (final item in json['trend']) {
      trend.add(TrendPoint.fromJson(item));
    }
    final topMerchants = <MerchantTotal>[];
    for (final item in json['topMerchants']) {
      topMerchants.add(MerchantTotal.fromJson(item));
    }

    return Analytics(
      period: json['period'],
      from: DateTime.parse(json['from']),
      to: DateTime.parse(json['to']),
      total: (json['total'] as num).toDouble(),
      previousTotal: (json['previousTotal'] as num).toDouble(),
      changePercent: json['changePercent'] == null ? null : (json['changePercent'] as num).toDouble(),
      receiptCount: json['receiptCount'],
      byCategory: byCategory,
      trend: trend,
      topMerchants: topMerchants,
    );
  }
}
