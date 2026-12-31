import 'dart:convert';
import 'dart:math';

/// Offline local-demo password hasher with per-user random salt and
/// constant-time verification. Avoids storing raw passwords on device.
/// Note: Production deployments should authenticate through a backend API
/// using a standard server-side password KDF (such as Argon2id or scrypt).
abstract final class PasswordHasher {
  static const int _rounds = 512;

  static String generateSalt([int byteLength = 16]) {
    final random = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPassword(String password, String salt) {
    var state = utf8.encode('$salt::$password::connecta_local_v1');
    final acc = List<int>.filled(32, 0);

    for (var round = 0; round < _rounds; round++) {
      for (var i = 0; i < state.length; i++) {
        final idx = (i + round) & 31;
        final prev = acc[(idx + 31) & 31];
        acc[idx] = (acc[idx] + state[i] + ((prev << 1) | (prev >> 7)) + round * 17) & 0xFF;
      }
      for (var j = 0; j < 32; j++) {
        final left = acc[(j + 7) & 31];
        final right = acc[(j + 13) & 31];
        acc[j] = ((acc[j] ^ left) + right + j * 11) & 0xFF;
      }
      state = acc;
    }

    return base64UrlEncode(acc);
  }

  static bool verify(String password, String salt, String expectedHash) {
    if (password.isEmpty || salt.isEmpty || expectedHash.isEmpty) {
      return false;
    }
    final actual = hashPassword(password, salt);
    return _constantTimeEquals(actual, expectedHash);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
