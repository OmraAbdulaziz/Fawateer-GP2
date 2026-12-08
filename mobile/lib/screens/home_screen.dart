import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/app_logo.dart';
import '../widgets/deadline_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/money_text.dart';
import '../widgets/receipt_card.dart';
import '../widgets/section.dart';
import 'receipt_detail_screen.dart';
import 'receipt_form_screen.dart';

/// Home (dashboard): this month's spending, upcoming deadlines and recent receipts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onShowAllReceipts});

  /// Switches to the Receipts tab ("View all").
  final VoidCallback? onShowAllReceipts;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Dashboard> _dashboard;
  late int _loadedVersion; // the receiptsVersion the numbers were loaded for

  @override
  void initState() {
    super.initState();
    _loadedVersion = context.read<AppState>().receiptsVersion;
    _load();
  }

  void _load() {
    _dashboard = context.read<AppState>().api.getDashboard();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _dashboard;
  }

  void _openReceipt(int receiptId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReceiptDetailScreen(receiptId: receiptId)),
    );
  }

  /// UC5: opens the "add receipt" form.
  void _addReceipt() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReceiptFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final appState = context.watch<AppState>();

    // A receipt was added or changed on another screen: load the numbers again.
    if (appState.receiptsVersion != _loadedVersion) {
      _loadedVersion = appState.receiptsVersion;
      _load();
    }

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Dashboard>(
          future: _dashboard,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorView(error: snapshot.error!, onRetry: () => setState(_load));
            }
            final dashboard = snapshot.data!;

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _Header(firstName: appState.user?.firstName ?? ''),
                  const SizedBox(height: 16),
                  _MonthCard(dashboard: dashboard, onAddReceipt: _addReceipt),
                  if (dashboard.upcomingDeadlines.isNotEmpty) ...[
                    SectionHeader(t.upcomingDeadlinesTitle),
                    SectionCard(
                      children: [
                        for (final deadline in dashboard.upcomingDeadlines)
                          DeadlineTile(deadline: deadline, onTap: () => _openReceipt(deadline.receiptId)),
                      ],
                    ),
                  ],
                  SectionHeader(
                    t.recentReceiptsTitle,
                    actionLabel: dashboard.recentReceipts.isEmpty ? null : t.viewAll,
                    onAction: widget.onShowAllReceipts,
                  ),
                  if (dashboard.recentReceipts.isEmpty)
                    SectionCard(
                      children: [
                        EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: t.homeEmptyTitle,
                          message: t.homeEmptyBody,
                        ),
                      ],
                    )
                  else
                    SectionCard(
                      children: [
                        for (final receipt in dashboard.recentReceipts)
                          ReceiptRow(receipt: receipt, onTap: () => _openReceipt(receipt.id)),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Row(
      children: [
        const AppLogo(markSize: 34),
        const Spacer(),
        Text(t.homeGreetingName(firstName), style: const TextStyle(fontSize: 15, color: AppColors.textMuted)),
      ],
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.dashboard, required this.onAddReceipt});

  final Dashboard dashboard;
  final VoidCallback onAddReceipt;

  // Mint for the biggest share, then darker greens, so the colors stay one family on navy.
  static const _shades = [AppColors.mint, Color(0xFF9CC9A3), Color(0xFF5F927C), Color(0xFF3F6A68)];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;

    final percent = dashboard.changePercent;
    String? changeText;
    IconData changeIcon = Icons.trending_flat;
    if (percent != null) {
      final value = percentText(percent.abs().toStringAsFixed(1));
      if (percent > 0) {
        changeText = t.moreThanLastMonth(value);
        changeIcon = Icons.trending_up;
      } else if (percent < 0) {
        changeText = t.lessThanLastMonth(value);
        changeIcon = Icons.trending_down;
      } else {
        changeText = t.sameAsLastMonth;
      }
    }
    final top = dashboard.byCategory.take(4).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.thisMonthSpending, style: const TextStyle(color: AppColors.mintOnNavy, fontSize: 14)),
          const SizedBox(height: 6),
          MoneyText(dashboard.thisMonthTotal, size: 36, color: Colors.white, currencyColor: AppColors.mintOnNavy),
          const SizedBox(height: 8),
          if (changeText != null)
            Row(
              children: [
                Icon(changeIcon, size: 18, color: AppColors.mintOnNavy),
                const SizedBox(width: 6),
                Flexible(child: Text(changeText, style: const TextStyle(color: Colors.white, fontSize: 14))),
              ],
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24, top: 2),
            child: Text(
              t.lastMonthAmount(formatMoney(dashboard.lastMonthTotal, arabic)),
              style: const TextStyle(color: AppColors.mintOnNavy, fontSize: 13, fontFeatures: tabularFigures),
            ),
          ),
          if (top.isNotEmpty) ...[
            const SizedBox(height: 16),
            // One bar split by category, each part as wide as its share.
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    for (var i = 0; i < top.length; i++) ...[
                      if (i > 0) const SizedBox(width: 2),
                      Expanded(
                        flex: (top[i].percent * 10).round().clamp(1, 1000),
                        child: Container(color: _shades[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (var i = 0; i < top.length; i++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: _shades[i], borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${categoryName(top[i].category, t)} ${percentText(top[i].percent.toStringAsFixed(0))}',
                        style: const TextStyle(color: AppColors.mintOnNavy, fontSize: 12),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: AppColors.navy,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: onAddReceipt,
              icon: const Icon(Icons.add, size: 20),
              label: Text(t.addPaperReceipt),
            ),
          ),
        ],
      ),
    );
  }
}
