import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'api_service.dart';

/// FCM push notifications (UC8 new receipt, UC9 deadline). In the background Android shows them itself;
/// while the app is open it shows nothing, so [onMessage] lets the app show its own banner.
class PushService {
  PushService({required this.onMessage, required this.onOpen});

  /// A push arrived while the app is open.
  final void Function(RemoteMessage message) onMessage;

  /// The user tapped a push: open this receipt.
  final void Function(int receiptId) onOpen;

  final _subscriptions = <StreamSubscription>[];

  Future<void> start(ApiService api) async {
    if (Firebase.apps.isEmpty) return; // Firebase is not set up (for example in tests)
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(); // Android 13+ asks the user once

      // The classic token is deprecated in firebase_messaging 17, but it is what the backend's
      // Firebase Admin library sends to.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) await api.saveFcmToken(token);
      // ignore: deprecated_member_use
      _subscriptions.add(messaging.onTokenRefresh.listen(api.saveFcmToken));

      _subscriptions.add(FirebaseMessaging.onMessage.listen(onMessage));
      _subscriptions.add(FirebaseMessaging.onMessageOpenedApp.listen(_opened));

      // The app was closed and the user opened it by tapping a push.
      final firstMessage = await messaging.getInitialMessage();
      if (firstMessage != null) _opened(firstMessage);
    } catch (e) {
      // No Google Play services or no network: the app still works, only without push.
    }
  }

  void _opened(RemoteMessage message) {
    final receiptId = int.tryParse(message.data['receiptId'] ?? '');
    if (receiptId != null) onOpen(receiptId);
  }

  void stop() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  /// At logout: this phone stops getting the user's pushes. The next login gets a new token.
  static Future<void> forgetPhone() async {
    if (Firebase.apps.isEmpty) return;
    try {
      // ignore: deprecated_member_use
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      // Not important enough to stop the logout.
    }
  }
}
