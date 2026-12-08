import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import 'section.dart';

/// One warranty or return deadline with its countdown tag.
class DeadlineTile extends StatelessWidget {
  const DeadlineTile({super.key, required this.deadline, this.onTap});

  final Deadline deadline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arabic = context.watch<AppState>().isArabic;
    final locale = Localizations.localeOf(context).languageCode;
    final typeName = deadline.isWarranty ? t.warranty : t.returnPeriod;

    // Red only when it is time to act (3 days or less), amber up to two weeks, calm mint after that.
    final days = deadline.daysLeft;
    Color background = AppColors.mint;
    Color foreground = AppColors.navy;
    if (days < 0) {
      background = AppColors.rule;
      foreground = AppColors.textMuted;
    } else if (days <= 3) {
      background = AppColors.dangerBg;
      foreground = AppColors.dangerInk;
    } else if (days <= 14) {
      background = AppColors.warningBg;
      foreground = AppColors.warningInk;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 40,
              child: Icon(
                deadline.isWarranty ? Icons.verified_user_outlined : Icons.assignment_return_outlined,
                size: 22,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deadline.title(arabic),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$typeName · ${t.endsOn(formatDate(deadline.endDate, locale))}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Tag(daysLeftText(days, t), background: background, foreground: foreground),
          ],
        ),
      ),
    );
  }
}
