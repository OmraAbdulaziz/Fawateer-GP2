import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/category_picker.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/receipt_card.dart';
import '../widgets/section.dart';
import 'receipt_detail_screen.dart';
import 'receipt_form_screen.dart';

/// UC6: all receipts, grouped by month, with search and filters (category, source, date).
/// The analytics screen opens it with a category and dates already chosen.
class ReceiptListScreen extends StatefulWidget {
  const ReceiptListScreen({super.key, this.initialCategory, this.initialDates});

  final String? initialCategory;
  final DateTimeRange? initialDates;

  @override
  State<ReceiptListScreen> createState() => _ReceiptListScreenState();
}

class _ReceiptListScreenState extends State<ReceiptListScreen> {
  final _searchController = TextEditingController();
  String? _category; // null = all categories
  String? _source; // null = all sources
  DateTimeRange? _dates; // null = all dates
  late Future<List<ReceiptSummary>> _receipts;
  late int _loadedVersion; // the receiptsVersion the list was loaded for

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _dates = widget.initialDates;
    _loadedVersion = context.read<AppState>().receiptsVersion;
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _receipts = context.read<AppState>().api.getReceipts(
          search: _searchController.text.trim(),
          category: _category,
          source: _source,
          from: _dates?.start,
          to: _dates?.end,
        );
  }

  bool get _hasFilters =>
      _searchController.text.isNotEmpty || _category != null || _source != null || _dates != null;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _category = null;
      _source = null;
      _dates = null;
      _load();
    });
  }

  Future<void> _pickCategory() async {
    final chosen = await showCategoryPicker(context, selected: _category, forFilter: true);
    if (chosen == null) return;
    setState(() {
      _category = chosen == allCategories ? null : chosen;
      _load();
    });
  }

  Future<void> _pickSource() async {
    final t = AppLocalizations.of(context);
    // 'ALL' means no source filter.
    final options = {'ALL': t.filterAll, 'ZERO_TOUCH': t.sourceZeroTouch, 'SCANNED': t.sourceScanned, 'MANUAL': t.sourceManual};

    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options.entries)
              ListTile(
                title: Text(option.value),
                trailing: (option.key == (_source ?? 'ALL')) ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () => Navigator.of(context).pop(option.key),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    setState(() {
      _source = chosen == 'ALL' ? null : chosen;
      _load();
    });
  }

  Future<void> _pickDates() async {
    final chosen = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31), // a chosen period may end after today
      initialDateRange: _dates,
    );
    if (chosen == null) return;
    setState(() {
      _dates = chosen;
      _load();
    });
  }

  void _openReceipt(int receiptId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReceiptDetailScreen(receiptId: receiptId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final arabic = context.watch<AppState>().isArabic;

    // A receipt was added or changed on another screen: load the list again.
    final version = context.watch<AppState>().receiptsVersion;
    if (version != _loadedVersion) {
      _loadedVersion = version;
      _load();
    }

    String sourceLabel = t.filterSource;
    if (_source != null) sourceLabel = sourceName(_source!, t);

    String datesLabel = t.filterDate;
    if (_dates != null) {
      datesLabel = '${formatDate(_dates!.start, locale)} – ${formatDate(_dates!.end, locale)}';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t.tabReceipts),
        actions: [
          // UC5: a paper receipt can be added from here too.
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReceiptFormScreen())),
            icon: const Icon(Icons.add_circle_outline),
            tooltip: t.addReceipt,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // The search runs when the user presses "search" on the keyboard.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}), // shows or hides the clear button
              onSubmitted: (_) => setState(_load),
              decoration: InputDecoration(
                hintText: t.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _searchController.clear();
                          _load();
                        }),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  avatar: const Icon(Icons.expand_more, size: 18),
                  label: Text(_category == null ? t.filterCategory : categoryName(_category!, t)),
                  selected: _category != null,
                  onSelected: (_) => _pickCategory(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.expand_more, size: 18),
                  label: Text(sourceLabel),
                  selected: _source != null,
                  onSelected: (_) => _pickSource(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(datesLabel),
                  selected: _dates != null,
                  onSelected: (_) => _pickDates(),
                ),
                if (_hasFilters) TextButton(onPressed: _clearFilters, child: Text(t.clearFilters)),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ReceiptSummary>>(
              future: _receipts,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error!, onRetry: () => setState(_load));
                }
                final receipts = snapshot.data!;
                if (receipts.isEmpty) {
                  return EmptyState(
                    icon: _hasFilters ? Icons.search_off : Icons.receipt_long_outlined,
                    title: _hasFilters ? t.noMatchingReceipts : t.receiptsEmptyTitle,
                    message: _hasFilters ? '' : t.receiptsEmptyBody,
                  );
                }

                final months = groupByMonth(receipts);
                return RefreshIndicator(
                  onRefresh: () async {
                    setState(_load);
                    await _receipts;
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      for (final month in months.entries) ...[
                        // The month total is added up from the rows shown.
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  formatMonth(month.key, locale),
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text),
                                ),
                              ),
                              Text(
                                formatMoney(month.value.fold(0.0, (sum, receipt) => sum + receipt.total), arabic),
                                style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFeatures: tabularFigures),
                              ),
                            ],
                          ),
                        ),
                        SectionCard(
                          children: [
                            for (final receipt in month.value)
                              ReceiptRow(receipt: receipt, onTap: () => _openReceipt(receipt.id)),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
