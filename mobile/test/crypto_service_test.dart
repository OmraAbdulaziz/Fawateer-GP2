import 'dart:convert';
import 'dart:io';

import 'package:fawateer/services/crypto_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Written by the Hub's Java test (EncryptionServiceTest). If Java and Dart ever disagree
  // on the format, this test fails before the demo does.
  final vector = jsonDecode(File('../hub/src/test/resources/crypto-test-vector.json').readAsStringSync());

  test('Dart decrypts the Java test vector to the same Arabic text', () async {
    final clear = await CryptoService.decrypt(vector['encrypted'], vector['key']);

    expect(clear, vector['plaintext']); // "ميتفورمين 500 ملغ 30 قرص"
  });

  test('A wrong key gives null instead of a crash', () async {
    // Another valid 32-byte key: all zeros.
    final wrongKey = base64Encode(List.filled(32, 0));

    expect(CryptoService.isValidKey(wrongKey), isTrue);
    expect(await CryptoService.decrypt(vector['encrypted'], wrongKey), isNull);
    expect(CryptoService.isValidKey('not a key'), isFalse);
  });

  test('The phone makes its own valid key, a different one each time', () {
    final first = CryptoService.newKey();
    final second = CryptoService.newKey();

    expect(CryptoService.isValidKey(first), isTrue); // 32 bytes in Base64
    expect(first, isNot(second));
  });
}
