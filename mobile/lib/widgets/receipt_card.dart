import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import 'category_icon.dart';

/// One receipt as a row inside a SectionCard.
class ReceiptRow extends StatelessWidget {
  const ReceiptRow({super.key, required this.receipt, required this.onTap});

  final ReceiptSummary receipt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;
    final locale = Localizations.localeOf(context).languageCode;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        child: Row(
          children: [
            CategoryIcon(category: receipt.category),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receipt.merchantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatDate(toRiyadhTime(receipt.issuedAt), locale)} · ${categoryName(receipt.category, t)}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatMoney(receipt.total, arabic),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
                fontFeatures: tabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
