import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'l10n/app_localizations.dart';
import 'screens/start_screen.dart';
import 'state/app_state.dart';

class FawateerApp extends StatelessWidget {
  const FawateerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app when the language changes.
    final appState = context.watch<AppState>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: buildAppTheme(),
      // Arabic switches the whole layout to right-to-left automatically.
      locale: appState.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const StartScreen(),
    );
  }
}
