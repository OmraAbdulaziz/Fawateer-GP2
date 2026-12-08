import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../utils/error_messages.dart';
import '../widgets/app_logo.dart';

/// One-time consent screen (PDPL): explains what is shared and who sees it.
/// The user cannot continue until they accept.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _accepted = false;
  bool _saving = false;

  /// Saves the consent on the server. StartScreen then opens the main app by itself.
  Future<void> _continue() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final appState = context.read<AppState>();
    setState(() => _saving = true);
    try {
      await appState.acceptConsent();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e, t))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Align(alignment: AlignmentDirectional.centerStart, child: LogoMark(size: 52)),
                  const SizedBox(height: 20),
                  Text(
                    t.consentTitle,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.consentIntro,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ConsentPoint(
                    icon: Icons.storefront_outlined,
                    title: t.consentWhatTitle,
                    body: t.consentWhatBody,
                  ),
                  _ConsentPoint(
                    icon: Icons.shield_outlined,
                    title: t.consentWhoTitle,
                    body: t.consentWhoBody,
                  ),
                  _ConsentPoint(
                    icon: Icons.lock_outline,
                    title: t.consentSensitiveTitle,
                    body: t.consentSensitiveBody,
                  ),
                  _ConsentPoint(
                    icon: Icons.auto_awesome_outlined,
                    title: t.consentAiTitle,
                    body: t.consentAiBody,
                  ),
                ],
              ),
            ),
            // The checkbox and the button stay fixed at the bottom of the screen.
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    value: _accepted,
                    onChanged: (value) =>
                        setState(() => _accepted = value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      t.consentCheckbox,
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    // null = disabled until the user accepts
                    onPressed: (_accepted && !_saving) ? _continue : null,
                    child: Text(t.continueButton),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentPoint extends StatelessWidget {
  const _ConsentPoint({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(dimension: 32, child: Icon(icon, color: AppColors.navy, size: 26)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textMuted,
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
