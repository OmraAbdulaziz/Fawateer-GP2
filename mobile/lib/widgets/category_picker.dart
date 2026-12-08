import 'package:flutter/material.dart';

import '../config/categories.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import 'category_icon.dart';

/// The value returned when the user picks "All" (used by the receipt list filter).
const String allCategories = 'ALL';

/// Returns the chosen category, [allCategories], or null if the user closes the sheet.
Future<String?> showCategoryPicker(
  BuildContext context, {
  String? selected,
  bool forFilter = false,
}) {
  final t = AppLocalizations.of(context);
  // The filter can also look for "Uncategorized" receipts and show all of them.
  final categories = forFilter ? [...selectableCategories, 'UNCATEGORIZED'] : selectableCategories;

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                t.chooseCategory,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
            ),
            if (forFilter)
              ListTile(
                leading: const Icon(Icons.all_inclusive),
                title: Text(t.filterAll),
                trailing: selected == null ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () => Navigator.of(context).pop(allCategories),
              ),
            for (final category in categories)
              ListTile(
                leading: CategoryIcon(category: category, size: 32),
                title: Text(categoryName(category, t)),
                trailing: category == selected ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () => Navigator.of(context).pop(category),
              ),
          ],
        ),
      );
    },
  );
}
