import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class LocalPasswordVerifier {
  static const int version = 1;
  static const int iterations = 100000;
  static const int saltBytes = 16;
  static const int verifierBytes = 32;

  static String create(String password) {
    final salt = _randomBytes(saltBytes);
    final verifier = _pbkdf2Sha256(
      utf8.encode(password),
      salt,
      iterations,
      verifierBytes,
    );
    return jsonEncode({
      'version': version,
      'iterations': iterations,
      'salt': base64Encode(salt),
      'verifier': base64Encode(verifier),
    });
  }

  static bool verify(String password, String encodedRecord) {
    try {
      final record = jsonDecode(encodedRecord);
      if (record is! Map ||
          record['version'] != version ||
          record['iterations'] is! int ||
          record['salt'] is! String ||
          record['verifier'] is! String) {
        return false;
      }

      final iterationsValue = record['iterations'] as int;
      if (iterationsValue < 1 || iterationsValue > 1000000) {
        return false;
      }

      final salt = base64Decode(record['salt'] as String);
      final expected = base64Decode(record['verifier'] as String);
      if (expected.length != verifierBytes) {
        return false;
      }

      final actual = _pbkdf2Sha256(
        utf8.encode(password),
        salt,
        iterationsValue,
        expected.length,
      );
      return _constantTimeEquals(actual, expected);
    } catch (_) {
      return false;
    }
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  static Uint8List _pbkdf2Sha256(
    List<int> password,
    List<int> salt,
    int iterations,
    int length,
  ) {
    final blockCount = (length / 32).ceil();
    final result = Uint8List(blockCount * 32);
    for (var block = 1; block <= blockCount; block++) {
      final blockSalt = Uint8List.fromList([
        ...salt,
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ]);
      var u = blockSalt;
      var t = Uint8List(32);
      for (var index = 1; index <= iterations; index++) {
        u = _hmacSha256(password, u);
        for (var i = 0; i < t.length; i++) {
          t[i] ^= u[i];
        }
      }
      result.setRange((block - 1) * 32, block * 32, t);
    }
    return Uint8List.fromList(result.take(length).toList());
  }

  static Uint8List _hmacSha256(List<int> key, List<int> data) {
    final digest = Hmac(sha256, key).convert(data);
    return Uint8List.fromList(digest.bytes);
  }

  static bool _constantTimeEquals(List<int> left, List<int> right) {
    if (left.length != right.length) {
      return false;
    }
    var difference = 0;
    for (var i = 0; i < left.length; i++) {
      difference |= left[i] ^ right[i];
    }
    return difference == 0;
  }
}
