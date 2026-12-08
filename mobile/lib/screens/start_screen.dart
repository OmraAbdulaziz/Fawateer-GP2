import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../state/app_state.dart';
import '../widgets/app_logo.dart';
import 'consent_screen.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// Shows Login, Consent or the main app from the login state, and switches by itself when it changes.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (appState.isStarting) {
      // The same navy and receipt mark as the Android splash screen, so the start looks like one step.
      return const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.navy,
          body: Center(child: LogoMark(size: 120, withTile: false)),
        ),
      );
    }
    if (!appState.isLoggedIn) {
      return const LoginScreen();
    }
    if (!appState.user!.consentAccepted) {
      return const ConsentScreen();
    }
    return const MainShell();
  }
}
