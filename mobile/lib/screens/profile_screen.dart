import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../utils/error_messages.dart';
import '../widgets/app_logo.dart';
import '../widgets/section.dart';

/// Profile and settings: the linked card (UC1, assumed), private-item protection, language,
/// notification switches and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _saveSwitches(BuildContext context, {required bool newReceipts, required bool deadlines}) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AppState>().updateNotificationSettings(newReceipts: newReceipts, deadlines: deadlines);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e, t))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final user = appState.user;
    if (user == null) return const SizedBox.shrink(); // just logged out

    return Scaffold(
      appBar: AppBar(title: Text(t.tabProfile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SectionCard(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.mint,
                    child: Text(
                      user.firstName.isEmpty ? '?' : user.firstName.substring(0, 1),
                      style: const TextStyle(color: AppColors.navy, fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
                        Text(user.email, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          // UC1 is assumed: the bank already linked the card.
          SectionHeader(t.privacySection),
          SectionCard(
            children: [
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: Text(t.linkedCard),
                subtitle: Text(user.cardLinked ? t.cardLinked : t.cardNotLinked),
                trailing: user.cardLinked ? const Icon(Icons.check_circle, color: Color(0xFF247B50)) : null,
              ),
              // On once the phone has given its key to the Hub.
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(t.privateProtectionTitle),
                subtitle: Text(appState.keyLinked ? t.privateProtectionOn : t.privateProtectionPending),
                trailing: appState.keyLinked ? const Icon(Icons.check_circle, color: Color(0xFF247B50)) : null,
              ),
            ],
          ),
          SectionHeader(t.settingsSection),
          SectionCard(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(t.profileLanguage),
                subtitle: Text(t.currentLanguageName),
                trailing: TextButton(
                  onPressed: () => context.read<AppState>().toggleLanguage(),
                  child: Text(t.otherLanguage),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.receipt_long_outlined),
                title: Text(t.notifyNewReceipts),
                value: user.notifyNewReceipts,
                onChanged: (value) => _saveSwitches(context, newReceipts: value, deadlines: user.notifyDeadlines),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.alarm),
                title: Text(t.notifyDeadlines),
                value: user.notifyDeadlines,
                onChanged: (value) => _saveSwitches(context, newReceipts: user.notifyNewReceipts, deadlines: value),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            children: [
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: Text(t.logout, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
                // StartScreen shows the login screen by itself after logout.
                onTap: () => context.read<AppState>().logout(),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Center(child: AppLogo(markSize: 28)),
          const SizedBox(height: 8),
          Text(t.appVersion, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
