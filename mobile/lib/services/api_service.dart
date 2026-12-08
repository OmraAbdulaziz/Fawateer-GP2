import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/analytics.dart';
import '../models/app_notification.dart';
import '../models/dashboard.dart';
import '../models/receipt.dart';
import '../models/receipt_form.dart';
import '../models/user_profile.dart';

/// An error from the backend. statusCode 0 means the server could not be reached.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Every call to the Fawateer backend is in this one class.
class ApiService {
  static const _timeout = Duration(seconds: 15);
  // Scanning and saving wait for the AI, so they get a longer timeout.
  static const _aiTimeout = Duration(seconds: 90);

  /// The JWT, sent with every request after login.
  String? token;

  /// Called on a 401 so the app can go back to the login screen.
  void Function()? onSessionExpired;

  /// Also used by Image.network to load receipt photos.
  Map<String, String> get authHeaders {
    if (token == null) return {};
    return {'Authorization': 'Bearer $token'};
  }

  // ---------- accounts ----------

  Future<LoginResult> login(String email, String password) async {
    final data = await _send('POST', '/api/auth/login', body: {
      'email': email,
      'password': password,
    });
    return LoginResult(token: data['token'], user: UserProfile.fromJson(data['user']));
  }

  Future<LoginResult> register(String fullName, String email, String password, String language) async {
    final data = await _send('POST', '/api/auth/register', body: {
      'fullName': fullName,
      'email': email,
      'password': password,
      'preferredLanguage': language,
    });
    return LoginResult(token: data['token'], user: UserProfile.fromJson(data['user']));
  }

  Future<UserProfile> getMe() async {
    return UserProfile.fromJson(await _send('GET', '/api/me'));
  }

  Future<UserProfile> acceptConsent() async {
    return UserProfile.fromJson(await _send('POST', '/api/me/consent'));
  }

  Future<UserProfile> updateSettings(String language, bool notifyNewReceipts, bool notifyDeadlines) async {
    final data = await _send('PUT', '/api/me/settings', body: {
      'preferredLanguage': language,
      'notifyNewReceipts': notifyNewReceipts,
      'notifyDeadlines': notifyDeadlines,
    });
    return UserProfile.fromJson(data);
  }

  /// Lets the backend send push notifications to this phone (UC8, UC9).
  Future<void> saveFcmToken(String fcmToken) async {
    await _send('PUT', '/api/me/fcm-token', body: {'token': fcmToken});
  }

  // ---------- receipts ----------

  Future<Dashboard> getDashboard() async {
    return Dashboard.fromJson(await _send('GET', '/api/dashboard'));
  }

  /// All filters are optional.
  Future<List<ReceiptSummary>> getReceipts({
    String? search,
    String? category,
    String? source,
    DateTime? from,
    DateTime? to,
  }) async {
    final query = <String, String>{};
    if (search != null && search.isNotEmpty) query['q'] = search;
    if (category != null) query['category'] = category;
    if (source != null) query['source'] = source;
    if (from != null) query['from'] = _dateOnly(from);
    if (to != null) query['to'] = _dateOnly(to);

    final data = await _send('GET', '/api/receipts', query: query);
    final receipts = <ReceiptSummary>[];
    for (final item in data) {
      receipts.add(ReceiptSummary.fromJson(item));
    }
    return receipts;
  }

  Future<ReceiptDetail> getReceipt(int id) async {
    return ReceiptDetail.fromJson(await _send('GET', '/api/receipts/$id'));
  }

  Future<ReceiptDetail> changeCategory(int id, String category) async {
    final data = await _send('PUT', '/api/receipts/$id/category', body: {'category': category});
    return ReceiptDetail.fromJson(data);
  }

  // ---------- adding a receipt (UC5) ----------

  /// The AI reads the photo and returns a filled form. Nothing is saved until the user checks it.
  Future<ReceiptForm> scanReceipt(String photoPath) async {
    final request = http.MultipartRequest('POST', Uri.parse('$apiBaseUrl/api/receipts/scan'));
    request.headers.addAll(authHeaders);
    request.files.add(await http.MultipartFile.fromPath('image', photoPath));

    http.Response response;
    try {
      final streamed = await request.send().timeout(_aiTimeout);
      response = await http.Response.fromStream(streamed);
    } catch (e) {
      throw ApiException(0, 'Cannot reach the server');
    }
    return ReceiptForm.fromJson(_readResponse(response));
  }

  Future<ReceiptDetail> createReceipt(ReceiptForm form) async {
    final data = await _send('POST', '/api/receipts', body: form.toJson(), timeout: _aiTimeout);
    return ReceiptDetail.fromJson(data);
  }

  Future<ReceiptDetail> updateReceipt(int id, ReceiptForm form) async {
    final data = await _send('PUT', '/api/receipts/$id', body: form.toJson(), timeout: _aiTimeout);
    return ReceiptDetail.fromJson(data);
  }

  /// The photo of a scanned receipt (needs [authHeaders]).
  String receiptImageUrl(int id) => '$apiBaseUrl/api/receipts/$id/image';

  // ---------- analytics ----------

  /// period: WEEK, MONTH, THREE_MONTHS, SIX_MONTHS or YEAR.
  /// date: any day in the wanted week, or in the last month of the period.
  Future<Analytics> getAnalytics(String period, DateTime date) async {
    final data = await _send('GET', '/api/analytics', query: {
      'period': period,
      'date': _dateOnly(date),
    });
    return Analytics.fromJson(data);
  }

  // ---------- notifications ----------

  Future<List<AppNotification>> getNotifications() async {
    final data = await _send('GET', '/api/notifications');
    final notifications = <AppNotification>[];
    for (final item in data) {
      notifications.add(AppNotification.fromJson(item));
    }
    return notifications;
  }

  // ---------- HTTP ----------

  Future<dynamic> _send(String method, String path,
      {Map<String, dynamic>? body, Map<String, String>? query, Duration timeout = _timeout}) async {
    final url = Uri.parse(apiBaseUrl + path).replace(queryParameters: query);
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    final jsonBody = body == null ? null : jsonEncode(body);

    http.Response response;
    try {
      if (method == 'GET') {
        response = await http.get(url, headers: headers).timeout(timeout);
      } else if (method == 'POST') {
        response = await http.post(url, headers: headers, body: jsonBody).timeout(timeout);
      } else {
        response = await http.put(url, headers: headers, body: jsonBody).timeout(timeout);
      }
    } catch (e) {
      // No network, server stopped, or too slow.
      throw ApiException(0, 'Cannot reach the server');
    }
    return _readResponse(response);
  }

  /// Returns the JSON body, or throws an ApiException with the server's message.
  dynamic _readResponse(http.Response response) {
    // Decode as UTF-8 ourselves, so Arabic text is always read correctly.
    final text = utf8.decode(response.bodyBytes);
    dynamic data;
    try {
      data = text.isEmpty ? null : jsonDecode(text);
    } catch (e) {
      data = null; // not JSON, for example an error page
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    if (response.statusCode == 401 && token != null) {
      onSessionExpired?.call();
    }
    final message = (data is Map && data['message'] != null) ? data['message'] : 'Error ${response.statusCode}';
    throw ApiException(response.statusCode, message);
  }

  /// yyyy-MM-dd, the date format the backend expects.
  String _dateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
