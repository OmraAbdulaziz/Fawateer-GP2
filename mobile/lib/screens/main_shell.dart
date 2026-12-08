import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/push_service.dart';
import '../state/app_state.dart';
import 'analytics_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'receipt_detail_screen.dart';
import 'receipt_list_screen.dart';

/// The main frame of the app after login: the 5 tabs and the bottom bar.
/// It also starts push notifications (UC8, UC9), because they matter only while someone is logged in.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedTab = 0;

  // IndexedStack keeps every tab alive, so switching tabs does not reload it.
  late final List<Widget> _tabs = [
    HomeScreen(onShowAllReceipts: () => setState(() => _selectedTab = 1)),
    const ReceiptListScreen(),
    const AnalyticsScreen(),
    const NotificationsScreen(),
    const ProfileScreen(),
  ];

  late final PushService _push;

  @override
  void initState() {
    super.initState();
    _push = PushService(onMessage: _showBanner, onOpen: _openReceipt);
    _push.start(context.read<AppState>().api);
    // Makes sure the Hub has this phone's key for sensitive items.
    context.read<AppState>().setUpPrivateKey();
  }

  @override
  void dispose() {
    _push.stop(); // logout
    super.dispose();
  }

  /// A push arrived while the app is open: reload the screens and show a short banner.
  void _showBanner(RemoteMessage message) {
    final t = AppLocalizations.of(context);
    context.read<AppState>().receiptsChanged();

    final notification = message.notification;
    final receiptId = int.tryParse(message.data['receiptId'] ?? '');
    if (notification == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${notification.title}\n${notification.body}'),
        duration: const Duration(seconds: 6),
        persist: false, // a snack bar with a button stays until closed unless told otherwise
        showCloseIcon: true,
        action: receiptId == null
            ? null
            : SnackBarAction(label: t.openReceipt, onPressed: () => _openReceipt(receiptId)),
      ),
    );
  }

  /// The user tapped a push (or the banner): open that receipt.
  void _openReceipt(int receiptId) {
    context.read<AppState>().receiptsChanged();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReceiptDetailScreen(receiptId: receiptId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(index: _selectedTab, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: t.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: t.tabReceipts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.donut_small_outlined),
            selectedIcon: const Icon(Icons.donut_small),
            label: t.tabAnalytics,
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications_none),
            selectedIcon: const Icon(Icons.notifications),
            label: t.tabNotifications,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: t.tabProfile,
          ),
        ],
      ),
    );
  }
}
