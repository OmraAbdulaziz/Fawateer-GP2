import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Simulated card linking (UC1): the phone gives the Hub its own key for sensitive items.
/// The key goes straight to the Hub, never through the Fawateer server.
class HubService {
  static Future<void> linkKey(String fawateerUserId, String key) async {
    final response = await http
        .put(
          Uri.parse('$hubBaseUrl/api/cards/key'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'fawateerUserId': fawateerUserId, 'key': key}),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 204) {
      throw Exception('The Hub did not accept the key (${response.statusCode})');
    }
  }
}
