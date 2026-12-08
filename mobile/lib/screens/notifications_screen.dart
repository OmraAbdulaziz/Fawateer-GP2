import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/app_notification.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/section.dart';
import 'receipt_detail_screen.dart';

/// A notification keeps the language it was written in (the user's language at that time),
/// so Arabic text is shown right-to-left even when the app is in English.
TextDirection _directionOf(String text) {
  final hasArabic = RegExp(r'[؀-ۿ]').hasMatch(text);
  return hasArabic ? TextDirection.rtl : TextDirection.ltr;
}

/// The in-app notification list (UC8 new receipts, UC9 deadlines). Tapping one opens its receipt.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<AppNotification>> _notifications;
  late int _loadedVersion; // the receiptsVersion the list was loaded for

  @override
  void initState() {
    super.initState();
    _loadedVersion = context.read<AppState>().receiptsVersion;
    _load();
  }

  void _load() {
    _notifications = context.read<AppState>().api.getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    // A push arrived (a new receipt means a new notification): load the list again.
    final version = context.watch<AppState>().receiptsVersion;
    if (version != _loadedVersion) {
      _loadedVersion = version;
      _load();
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.tabNotifications)),
      body: FutureBuilder<List<AppNotification>>(
        future: _notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error!, onRetry: () => setState(_load));
          }
          final notifications = snapshot.data!;
          if (notifications.isEmpty) {
            return EmptyState(
              icon: Icons.notifications_none,
              title: t.notificationsEmptyTitle,
              message: t.notificationsEmptyBody,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(_load);
              await _notifications;
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                SectionCard(
                  children: [
                    for (final notification in notifications)
                      _NotificationRow(
                        notification: notification,
                        time: formatDateTime(notification.createdAt, locale),
                        onTap: notification.receiptId == null
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ReceiptDetailScreen(receiptId: notification.receiptId!),
                                  ),
                                ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification, required this.time, this.onTap});

  final AppNotification notification;
  final String time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDeadline = notification.type == 'DEADLINE';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 40,
              child: Icon(
                isDeadline ? Icons.alarm : Icons.receipt_long_outlined,
                size: 22,
                // A deadline is the one that needs attention, so only it gets a color.
                color: isDeadline ? AppColors.warningInk : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    textDirection: _directionOf(notification.title),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notification.body,
                    textDirection: _directionOf(notification.body),
                    style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.text),
                  ),
                  const SizedBox(height: 4),
                  Text(time, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
