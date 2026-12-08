import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/analytics.dart';
import '../models/dashboard.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/error_view.dart';
import '../widgets/money_text.dart';
import '../widgets/section.dart';
import 'receipt_list_screen.dart';

/// UC7: spending analytics by week, month (default), 3 months, 6 months or year.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _period = 'MONTH';
  DateTime _date = DateTime.now(); // which week / which last month is shown
  late Future<Analytics> _analytics;
  late int _loadedVersion; // the receiptsVersion the numbers were loaded for

  @override
  void initState() {
    super.initState();
    _loadedVersion = context.read<AppState>().receiptsVersion;
    _load();
  }

  void _load() {
    _analytics = context.read<AppState>().api.getAnalytics(_period, _date);
  }

  /// How many months one step of the arrows moves (0 = the period is a week).
  int _monthsOf(String period) {
    switch (period) {
      case 'MONTH':
        return 1;
      case 'THREE_MONTHS':
        return 3;
      case 'SIX_MONTHS':
        return 6;
      case 'YEAR':
        return 12;
      default:
        return 0;
    }
  }

  void _choosePeriod(String period) {
    setState(() {
      _period = period;
      _date = DateTime.now(); // start again from the period that includes today
      _load();
    });
  }

  /// direction -1 = the previous period, +1 = the next one.
  void _move(int direction) {
    setState(() {
      if (_period == 'WEEK') {
        _date = _date.add(Duration(days: 7 * direction));
      } else {
        _date = DateTime(_date.year, _date.month + direction * _monthsOf(_period), 1);
      }
      _load();
    });
  }

  /// Opens the receipts of one category in this period.
  void _openCategory(String category, Analytics analytics) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReceiptListScreen(
          initialCategory: category,
          initialDates: DateTimeRange(start: analytics.from, end: analytics.to),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    // A receipt was added or changed on another screen: load the numbers again.
    final version = context.watch<AppState>().receiptsVersion;
    if (version != _loadedVersion) {
      _loadedVersion = version;
      _load();
    }

    final periods = {
      'WEEK': t.periodWeek,
      'MONTH': t.periodMonth,
      'THREE_MONTHS': t.period3Months,
      'SIX_MONTHS': t.period6Months,
      'YEAR': t.periodYear,
    };

    return Scaffold(
      appBar: AppBar(title: Text(t.tabAnalytics)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _PeriodTabs(periods: periods, selected: _period, onSelect: _choosePeriod),
          ),
          Expanded(
            child: FutureBuilder<Analytics>(
              future: _analytics,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error!, onRetry: () => setState(_load));
                }
                final analytics = snapshot.data!;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    _PeriodNavigator(analytics: analytics, onMove: _move),
                    const SizedBox(height: 8),
                    _TotalCard(analytics: analytics),
                    if (analytics.total == 0) ...[
                      const SizedBox(height: 12),
                      SectionCard(
                        padding: const EdgeInsets.all(24),
                        divided: false,
                        children: [
                          Text(t.noSpendingInPeriod, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                    ] else ...[
                      _TrendCard(analytics: analytics),
                      _CategoryCard(analytics: analytics, onCategoryTap: (category) => _openCategory(category, analytics)),
                      _TopMerchantsCard(merchants: analytics.topMerchants),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({required this.periods, required this.selected, required this.onSelect});

  final Map<String, String> periods;
  final String selected;
  final void Function(String period) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFE8EDEB), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final period in periods.entries)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(period.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: period.key == selected ? AppColors.navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    period.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: period.key == selected ? FontWeight.w600 : FontWeight.w500,
                      color: period.key == selected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "‹  October 2026  ›": move to the previous or next period.
class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({required this.analytics, required this.onMove});

  final Analytics analytics;
  final void Function(int direction) onMove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    // No "next" when the period already includes today (no future data).
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final canGoNext = analytics.to.isBefore(today);

    return Row(
      children: [
        IconButton(
          tooltip: t.previousPeriod,
          // Flutter mirrors this icon in Arabic, so "previous" points right.
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onMove(-1),
        ),
        Expanded(
          child: Text(
            formatPeriod(analytics.period, analytics.from, analytics.to, locale),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text),
          ),
        ),
        IconButton(
          tooltip: t.nextPeriod,
          icon: const Icon(Icons.chevron_right),
          onPressed: canGoNext ? () => onMove(1) : null,
        ),
      ],
    );
  }
}

/// The period total and the change from the period before.
/// More spending is red and less is green, because for spending less is the good direction.
class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.analytics});

  final Analytics analytics;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    final percent = analytics.changePercent;
    String? changeText;
    IconData changeIcon = Icons.trending_flat;
    Color changeColor = AppColors.textMuted;
    // No comparison for an empty period (for example a week that started today).
    if (percent != null && analytics.total > 0) {
      final value = percentText(percent.abs().toStringAsFixed(1));
      if (percent > 0) {
        changeText = t.moreThanPrevious(value);
        changeIcon = Icons.trending_up;
        changeColor = AppColors.dangerInk;
      } else if (percent < 0) {
        changeText = t.lessThanPrevious(value);
        changeIcon = Icons.trending_down;
        changeColor = const Color(0xFF247B50);
      } else {
        changeText = t.sameAsPrevious;
      }
    }

    return SectionCard(
      padding: const EdgeInsets.all(20),
      divided: false,
      children: [
        Row(
          children: [
            Expanded(child: Text(t.totalSpending, style: const TextStyle(fontSize: 14, color: AppColors.textMuted))),
            Text(t.receiptsCount(analytics.receiptCount), style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: MoneyText(analytics.total, size: 32, color: AppColors.navy, currencyColor: AppColors.textMuted),
        ),
        if (changeText != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(changeIcon, size: 18, color: changeColor),
              const SizedBox(width: 6),
              Flexible(child: Text(changeText, style: TextStyle(fontSize: 13, color: changeColor))),
            ],
          ),
        ],
      ],
    );
  }
}

/// A bar chart: per day (week view), the last 6 months (month view, the chosen month in navy),
/// or per month (longer views).
class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.analytics});

  final Analytics analytics;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;
    final locale = Localizations.localeOf(context).languageCode;

    String title = t.trendByMonth;
    if (analytics.period == 'WEEK') title = t.trendByDay;
    if (analytics.period == 'MONTH') title = t.trendLast6Months;

    // In Arabic, time goes from right to left, so the newest bar is on the left.
    final points = arabic ? analytics.trend.reversed.toList() : analytics.trend;
    // The chosen month is the newest bar of the month view.
    final highlighted = analytics.period == 'MONTH' ? (arabic ? 0 : points.length - 1) : -1;

    double maxValue = 0;
    for (final point in points) {
      if (point.total > maxValue) maxValue = point.total;
    }

    String barLabel(TrendPoint point) {
      if (analytics.period == 'WEEK') return DateFormat('E', locale).format(point.date);
      if (arabic && points.length > 6) return '${point.date.month}'; // 12 Arabic month names do not fit
      return DateFormat('MMM', locale).format(point.date);
    }

    Color barColor(int index) {
      if (highlighted == -1 || index == highlighted) return AppColors.navy;
      return const Color(0xFFC6DCC9);
    }

    return _ChartCard(
      title: title,
      child: SizedBox(
        height: 190,
        child: BarChart(
          BarChartData(
            maxY: maxValue == 0 ? 1 : maxValue * 1.15,
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: maxValue == 0 ? 1 : maxValue * 1.15 / 3,
              getDrawingHorizontalLine: (value) => const FlLine(color: AppColors.rule, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= points.length) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        barLabel(points[index]),
                        style: TextStyle(
                          fontSize: 11,
                          color: index == highlighted ? AppColors.navy : AppColors.textMuted,
                          fontWeight: index == highlighted ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (group) => AppColors.navy,
                getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                  formatMoney(rod.toY, arabic),
                  const TextStyle(color: Colors.white, fontFamily: 'Plex', fontWeight: FontWeight.w600),
                ),
              ),
            ),
            barGroups: [
              for (int i = 0; i < points.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: points[i].total,
                      width: points.length > 7 ? 12 : 20,
                      color: barColor(i),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A ring by category (navy shades by rank, not a rainbow) and a table of shares.
/// Tapping a category opens its receipts.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.analytics, required this.onCategoryTap});

  final Analytics analytics;
  final void Function(String category) onCategoryTap;

  /// The 4 biggest categories get their own shade; the rest share the grey.
  static Color shadeOf(int rank) => rank < chartShades.length - 1 ? chartShades[rank] : chartShades.last;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final items = analytics.byCategory;
    final top = items.first;

    return _ChartCard(
      title: t.spendingByCategory,
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    centerSpaceRadius: 66,
                    sectionsSpace: 2,
                    startDegreeOffset: -90,
                    sections: [
                      for (var i = 0; i < items.length; i++)
                        PieChartSectionData(value: items[i].amount, color: shadeOf(i), radius: 16, showTitle: false),
                    ],
                  ),
                ),
                // The biggest category, in the middle of the ring.
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      percentText(top.percent.toStringAsFixed(0)),
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.navy),
                    ),
                    Text(categoryName(top.category, t), style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++)
            _CategoryRow(item: items[i], shade: shadeOf(i), onTap: () => onCategoryTap(items[i].category)),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.item, required this.shade, required this.onTap});

  final CategoryAmount item;
  final Color shade;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        child: Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: shade, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 10),
            Expanded(child: Text(categoryName(item.category, t), style: const TextStyle(fontSize: 15, color: AppColors.text))),
            Text(
              percentText(item.percent.toStringAsFixed(0)),
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFeatures: tabularFigures),
            ),
            const SizedBox(width: 14),
            Text(
              formatMoney(item.amount, arabic),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text, fontFeatures: tabularFigures),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

/// The merchants where the user spent the most in this period, with a thin bar for each share.
class _TopMerchantsCard extends StatelessWidget {
  const _TopMerchantsCard({required this.merchants});

  final List<MerchantTotal> merchants;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;
    final largest = merchants.isEmpty ? 1.0 : merchants.first.total;

    return _ChartCard(
      title: t.topMerchants,
      child: Column(
        children: [
          for (int i = 0; i < merchants.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text('${i + 1}', style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(merchants[i].merchantName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            Text(t.receiptsCount(merchants[i].receiptCount),
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      Text(
                        formatMoney(merchants[i].total, arabic),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFeatures: tabularFigures),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 22),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: (merchants[i].total / largest).clamp(0.02, 1.0),
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: i == 0 ? AppColors.navy : const Color(0xFFC6DCC9),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title),
        SectionCard(padding: const EdgeInsets.fromLTRB(16, 16, 16, 12), divided: false, children: [child]),
      ],
    );
  }
}
