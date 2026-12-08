import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../services/crypto_service.dart';
import '../state/app_state.dart';
import '../utils/error_messages.dart';
import '../utils/formatters.dart';
import '../widgets/category_icon.dart';
import '../widgets/category_picker.dart';
import '../widgets/deadline_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/money_text.dart';
import '../widgets/section.dart';
import 'receipt_form_screen.dart';

/// UC6: one receipt with its items, totals, category and deadlines.
/// Sensitive item names are decrypted here, on the phone.
class ReceiptDetailScreen extends StatefulWidget {
  const ReceiptDetailScreen({super.key, required this.receiptId});

  final int receiptId;

  @override
  State<ReceiptDetailScreen> createState() => _ReceiptDetailScreenState();
}

class _ReceiptDetailScreenState extends State<ReceiptDetailScreen> {
  late Future<ReceiptDetail> _receipt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _receipt = context.read<AppState>().api.getReceipt(widget.receiptId).then(_decryptItems);
  }

  /// Decrypts sensitive item names with this phone's key. A name the key cannot open
  /// (for example from before this phone had its key) stays locked.
  Future<ReceiptDetail> _decryptItems(ReceiptDetail receipt) async {
    final key = context.read<AppState>().encryptionKey;
    if (key == null) return receipt;

    for (final item in receipt.items.where((item) => item.sensitive)) {
      if (item.encryptedNameAr != null) item.decryptedNameAr = await CryptoService.decrypt(item.encryptedNameAr!, key);
      if (item.encryptedNameEn != null) item.decryptedNameEn = await CryptoService.decrypt(item.encryptedNameEn!, key);
    }
    return receipt;
  }

  /// UC3 alternative flow: the user chooses a different category.
  Future<void> _changeCategory(ReceiptDetail receipt) async {
    final t = AppLocalizations.of(context);
    final appState = context.read<AppState>();
    final api = appState.api;
    final messenger = ScaffoldMessenger.of(context);

    final chosen = await showCategoryPicker(context, selected: receipt.category);
    if (chosen == null || chosen == receipt.category) return;

    try {
      final updated = await api.changeCategory(receipt.id, chosen);
      appState.receiptsChanged();
      setState(() => _receipt = _decryptItems(updated)); // the server's copy has locked names again
      messenger.showSnackBar(SnackBar(content: Text(t.categoryUpdated)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e, t))));
    }
  }

  /// UC5: the user edits a receipt they added. The form returns the saved receipt.
  Future<void> _edit(ReceiptDetail receipt) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final updated = await Navigator.of(
      context,
    ).push<ReceiptDetail>(MaterialPageRoute(builder: (_) => ReceiptFormScreen(receipt: receipt)));
    if (updated == null) return; // closed without saving
    setState(() => _receipt = Future.value(updated));
    messenger.showSnackBar(SnackBar(content: Text(t.receiptUpdated)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.receiptDetailsTitle),
        actions: [
          // Only receipts the user added can be edited.
          FutureBuilder<ReceiptDetail>(
            future: _receipt,
            builder: (context, snapshot) {
              final receipt = snapshot.data;
              if (receipt == null || !receipt.canEdit) return const SizedBox();
              return IconButton(
                onPressed: () => _edit(receipt),
                icon: const Icon(Icons.edit_outlined),
                tooltip: t.edit,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<ReceiptDetail>(
        future: _receipt,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error!, onRetry: () => setState(_load));
          }
          final receipt = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _ReceiptSlip(receipt: receipt),
              const SizedBox(height: 16),
              _CategoryRow(receipt: receipt, onChange: () => _changeCategory(receipt)),
              if (receipt.deadlines.isNotEmpty) ...[
                SectionHeader(t.deadlinesTitle),
                SectionCard(children: [for (final deadline in receipt.deadlines) DeadlineTile(deadline: deadline)]),
              ],
              if (receipt.hasImage) ...[SectionHeader(t.receiptPhoto), _PhotoCard(receiptId: receipt.id)],
            ],
          );
        },
      ),
    );
  }
}

/// The receipt drawn like a printed paper slip, with the ZATCA invoice fields:
/// merchant, VAT number, items, quantities, prices, VAT, total, date and time.
class _ReceiptSlip extends StatelessWidget {
  const _ReceiptSlip({required this.receipt});

  final ReceiptDetail receipt;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;
    final locale = Localizations.localeOf(context).languageCode;
    const muted = TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5);
    const figures = TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5, fontFeatures: tabularFigures);

    final details = <String>[
      formatDateTime(receipt.issuedAt, locale),
      if (receipt.invoiceNumber != null) receipt.invoiceNumber!,
    ];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Column(
            children: [
              Text(
                receipt.merchantName,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
              if (receipt.branch != null) Text(receipt.branch!, textAlign: TextAlign.center, style: muted),
              if (receipt.merchantVatNumber != null)
                Text('${t.vatNumber} ${receipt.merchantVatNumber}', textAlign: TextAlign.center, style: figures),
              Text(details.join(' · '), textAlign: TextAlign.center, style: figures),
              const _DashedLine(),
              for (final item in receipt.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.sensitive)
                              _SensitiveItemName(name: item.decryptedName(arabic))
                            else
                              Text(item.name(arabic), style: const TextStyle(fontSize: 15, color: AppColors.text)),
                            Text('${item.quantity} × ${formatAmount(item.unitPrice)}', style: figures),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        formatAmount(item.lineTotal),
                        style: const TextStyle(fontSize: 15, color: AppColors.text, fontFeatures: tabularFigures),
                      ),
                    ],
                  ),
                ),
              const _DashedLine(),
              _TotalRow(label: t.subtotal, amount: receipt.subtotal),
              _TotalRow(label: t.vat(percentText('15')), amount: receipt.vatAmount),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      t.total,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.navy),
                    ),
                  ),
                  MoneyText(receipt.total, size: 24, color: AppColors.navy),
                ],
              ),
              if (receipt.returnPolicyText != null) ...[
                const SizedBox(height: 14),
                // "الاسترجاع خلال 7 أيام / Returns within 7 days": each language on its own line.
                for (final part in receipt.returnPolicyText!.split(' / '))
                  Text(part, textAlign: TextAlign.center, style: muted),
              ],
              const SizedBox(height: 16),
              Tag(sourceName(receipt.source, t), icon: _sourceIcon(receipt.source)),
            ],
          ),
        ),
        const SizedBox(
          width: double.infinity,
          height: 10,
          child: CustomPaint(painter: _TornEdgePainter()),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
          ),
          Text(
            formatAmount(amount),
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontFeatures: tabularFigures),
          ),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        width: double.infinity,
        height: 1.5,
        child: CustomPaint(painter: _DashPainter()),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.control
      ..strokeWidth = size.height;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

/// The zigzag bottom edge of the paper, the same as in the logo.
class _TornEdgePainter extends CustomPainter {
  const _TornEdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const tooth = 14.0;
    final count = (size.width / tooth).floor();
    final step = size.width / count; // teeth that exactly fill the width
    final edge = Path()..moveTo(0, 0);
    for (var i = 0; i < count; i++) {
      edge.lineTo(i * step + step / 2, size.height);
      edge.lineTo((i + 1) * step, 0);
    }
    edge.close();
    canvas.drawPath(edge, Paint()..color = AppColors.surface);
  }

  @override
  bool shouldRepaint(_TornEdgePainter oldDelegate) => false;
}

/// The category, with "Change" (UC3 alternative flow).
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.receipt, required this.onChange});

  final ReceiptDetail receipt;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SectionCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              CategoryIcon(category: receipt.category, color: AppColors.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.category, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    Text(
                      categoryName(receipt.category, t),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text),
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: onChange, child: Text(t.change)),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _sourceIcon(String source) {
  if (source == 'ZERO_TOUCH') return Icons.bolt;
  if (source == 'SCANNED') return Icons.document_scanner_outlined;
  return Icons.edit_note;
}

/// The photo of a scanned receipt. Tapping it opens it full screen with zoom.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.receiptId});

  final int receiptId;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final api = context.read<AppState>().api;
    final url = api.receiptImageUrl(receiptId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _PhotoScreen(url: url, headers: api.authHeaders),
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              // The photo needs the login token, like every other request.
              child: Image.network(
                url,
                headers: api.authHeaders,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const Center(child: Icon(Icons.broken_image_outlined, color: AppColors.textMuted, size: 40)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined, color: AppColors.primary),
              title: Text(t.receiptPhoto, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.zoom_in),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoScreen extends StatelessWidget {
  const _PhotoScreen({required this.url, required this.headers});

  final String url;
  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(t.receiptPhoto, style: const TextStyle(color: Colors.white)),
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(child: Image.network(url, headers: headers)),
      ),
    );
  }
}

/// A sensitive item: its name decrypted on this phone, or "Private item" if it cannot be opened.
class _SensitiveItemName extends StatelessWidget {
  const _SensitiveItemName({required this.name});

  final String? name; // null = this phone could not open it

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locked = name == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lock_outline, size: 16, color: locked ? AppColors.textMuted : AppColors.navy),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                locked ? t.protectedItem : name!,
                style: const TextStyle(fontSize: 15, color: AppColors.text),
              ),
            ),
          ],
        ),
        Text(
          locked ? t.lockedItemHint : t.protectedItemHint,
          style: const TextStyle(fontSize: 12, color: AppColors.navy),
        ),
      ],
    );
  }
}
