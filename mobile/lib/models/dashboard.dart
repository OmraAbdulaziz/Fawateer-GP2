import 'receipt.dart';

/// How much was spent in one category, and its share of the total.
class CategoryAmount {
  final String category;
  final double amount;
  final double percent;

  CategoryAmount({required this.category, required this.amount, required this.percent});

  factory CategoryAmount.fromJson(Map<String, dynamic> json) {
    return CategoryAmount(
      category: json['category'],
      amount: (json['amount'] as num).toDouble(),
      percent: (json['percent'] as num).toDouble(),
    );
  }
}

/// Everything the Home screen shows (GET /api/dashboard).
class Dashboard {
  final double thisMonthTotal;
  final double lastMonthTotal;
  final double? changePercent; // null when last month had no spending
  final List<CategoryAmount> byCategory;
  final List<ReceiptSummary> recentReceipts;
  final List<Deadline> upcomingDeadlines;

  Dashboard({
    required this.thisMonthTotal,
    required this.lastMonthTotal,
    required this.changePercent,
    required this.byCategory,
    required this.recentReceipts,
    required this.upcomingDeadlines,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    final byCategory = <CategoryAmount>[];
    for (final item in json['byCategory']) {
      byCategory.add(CategoryAmount.fromJson(item));
    }
    final recentReceipts = <ReceiptSummary>[];
    for (final item in json['recentReceipts']) {
      recentReceipts.add(ReceiptSummary.fromJson(item));
    }
    final upcomingDeadlines = <Deadline>[];
    for (final item in json['upcomingDeadlines']) {
      upcomingDeadlines.add(Deadline.fromJson(item));
    }

    return Dashboard(
      thisMonthTotal: (json['thisMonthTotal'] as num).toDouble(),
      lastMonthTotal: (json['lastMonthTotal'] as num).toDouble(),
      changePercent: json['changePercent'] == null ? null : (json['changePercent'] as num).toDouble(),
      byCategory: byCategory,
      recentReceipts: recentReceipts,
      upcomingDeadlines: upcomingDeadlines,
    );
  }
}
