import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Decrypts sensitive item names with the customer's AES-256-GCM key, which only the Hub and this phone have.
/// The format must match the Hub: Base64( 12-byte IV ‖ ciphertext ‖ 16-byte tag ), UTF-8 text.
class CryptoService {
  static final _aesGcm = AesGcm.with256bits();

  /// 32 bytes from a secure random generator, as Base64. Made once per user (AppState.setUpPrivateKey).
  static String newKey() {
    final random = Random.secure();
    return base64Encode(List<int>.generate(32, (_) => random.nextInt(256)));
  }

  /// A key is 32 random bytes written as Base64 (44 characters).
  static bool isValidKey(String key) {
    try {
      return base64Decode(key.trim()).length == 32;
    } catch (e) {
      return false; // not Base64 at all
    }
  }

  /// Returns the clear text, or null if the key is wrong or the text was changed.
  /// GCM checks the 16-byte tag, so a wrong key fails instead of giving random letters.
  static Future<String?> decrypt(String encryptedBase64, String keyBase64) async {
    try {
      final box = SecretBox.fromConcatenation(
        base64Decode(encryptedBase64),
        nonceLength: 12,
        macLength: 16,
      );
      final clearBytes = await _aesGcm.decrypt(box, secretKey: SecretKey(base64Decode(keyBase64.trim())));
      return utf8.decode(clearBytes);
    } catch (e) {
      return null;
    }
  }
}
