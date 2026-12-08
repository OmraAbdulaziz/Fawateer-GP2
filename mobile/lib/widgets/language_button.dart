import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';

/// Switches between Arabic and English; it shows the name of the *other* language.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, this.color = AppColors.navy});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: color),
      onPressed: () => context.read<AppState>().toggleLanguage(),
      icon: const Icon(Icons.language, size: 20),
      label: Text(AppLocalizations.of(context).otherLanguage),
    );
  }
}
