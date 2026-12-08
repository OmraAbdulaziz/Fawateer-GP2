import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../services/crypto_service.dart';
import '../services/hub_service.dart';
import '../services/push_service.dart';

/// The state shared by all screens: the logged-in user, the language and the encryption key.
class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  // Keeps the token and the encryption key encrypted on the phone, so the login survives a restart.
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'token';

  Locale _locale = const Locale('ar');
  UserProfile? user;

  /// AES key for sensitive items. Made on this phone and given only to the Hub;
  /// the Fawateer server never sees it.
  String? encryptionKey;

  /// True once the Hub has this phone's key (shown in Profile).
  bool keyLinked = false;

  /// True while the app checks a saved login at start-up.
  bool isStarting = false;

  /// Goes up when a receipt is added or changed, or a push says a new one arrived.
  /// Home, Receipts, Analytics and Notifications watch it to reload their data.
  int receiptsVersion = 0;

  AppState() {
    api.onSessionExpired = logout;
  }

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isLoggedIn => user != null;

  /// At start-up: if a token was saved, load the user with it.
  Future<void> restoreLogin() async {
    isStarting = true;
    notifyListeners();
    try {
      final savedToken = await _storage.read(key: _tokenKey);
      if (savedToken != null) {
        api.token = savedToken;
        user = await api.getMe();
        _locale = Locale(user!.preferredLanguage);
        await _loadEncryptionKey();
      }
    } catch (e) {
      // The token expired or the server is not reachable: start from the login screen.
      api.token = null;
      user = null;
    }
    isStarting = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final result = await api.login(email, password);
    await _saveLogin(result);
  }

  Future<void> register(String fullName, String email, String password) async {
    final result = await api.register(fullName, email, password, _locale.languageCode);
    await _saveLogin(result);
  }

  Future<void> _saveLogin(LoginResult result) async {
    api.token = result.token;
    user = result.user;
    _locale = Locale(result.user.preferredLanguage);
    await _storage.write(key: _tokenKey, value: result.token);
    await _loadEncryptionKey();
    notifyListeners();
  }

  // Saved per user id, so another account on the same phone cannot use it.
  String get _encryptionKeyName => 'encryption_key_${user!.id}';

  Future<void> _loadEncryptionKey() async {
    encryptionKey = await _storage.read(key: _encryptionKeyName);
  }

  /// Simulated card linking (UC1): makes the key on first use and gives it to the Hub.
  /// Called at every start, so the Hub has the key even after the demo database is reset.
  Future<void> setUpPrivateKey() async {
    if (user == null) return;
    if (encryptionKey == null) {
      encryptionKey = CryptoService.newKey();
      await _storage.write(key: _encryptionKeyName, value: encryptionKey);
    }
    try {
      await HubService.linkKey(user!.id, encryptionKey!);
      keyLinked = true;
    } catch (e) {
      keyLinked = false;
    }
    notifyListeners();
  }

  Future<void> acceptConsent() async {
    user = await api.acceptConsent();
    notifyListeners();
  }

  Future<void> logout() async {
    await PushService.forgetPhone(); // this phone stops getting this user's pushes
    api.token = null;
    user = null;
    encryptionKey = null; // stays saved on the phone for the next login of the same user
    keyLinked = false;
    await _storage.delete(key: _tokenKey);
    notifyListeners();
  }

  /// Switches Arabic/English. When logged in, the choice is also saved on the server,
  /// because push notifications are written in the user's language.
  Future<void> toggleLanguage() async {
    _locale = isArabic ? const Locale('en') : const Locale('ar');
    notifyListeners();

    if (user != null) {
      try {
        user = await api.updateSettings(_locale.languageCode, user!.notifyNewReceipts, user!.notifyDeadlines);
      } catch (e) {
        // The language still changes on the phone even if saving fails.
      }
    }
  }

  void receiptsChanged() {
    receiptsVersion++;
    notifyListeners();
  }

  Future<void> updateNotificationSettings({required bool newReceipts, required bool deadlines}) async {
    user = await api.updateSettings(_locale.languageCode, newReceipts, deadlines);
    notifyListeners();
  }
}
