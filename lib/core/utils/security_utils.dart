import 'dart:convert';
import 'dart:math';

/// Security utilities — used throughout the app for safe data handling.
class SecurityUtils {
  SecurityUtils._();

  /// Generates a cryptographically secure random string for state/nonce values.
  static String generateSecureToken({int length = 32}) {
    final rand  = Random.secure();
    final bytes = List<int>.generate(length, (_) => rand.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// Sanitizes user-provided strings to prevent XSS-like injection into
  /// any server-rendered content.
  static String sanitize(String input) {
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .trim();
  }

  /// Masks sensitive data for logging (e.g., email, phone, card number).
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return '***';
    final local = parts[0];
    final masked = local.length <= 2
        ? '***'
        : '${local[0]}${'*' * (local.length - 2)}${local[local.length - 1]}';
    return '$masked@${parts[1]}';
  }

  static String maskPhone(String phone) {
    if (phone.length < 6) return '****';
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 2)}';
  }

  /// Validates that a JWT token is structurally valid (3 base64 parts).
  /// Does NOT verify the signature — that's done server-side.
  static bool isJwtStructurallyValid(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return false;
    try {
      for (final part in parts.take(2)) {
        base64Url.decode(base64Url.normalize(part));
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Checks if a JWT token is expired by decoding the payload.
  /// Returns true if expired or invalid.
  static bool isJwtExpired(String token) {
    try {
      final parts   = token.split('.');
      if (parts.length != 3) return true;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;
      final exp = payload['exp'] as int?;
      if (exp == null) return false;
      return DateTime.now().millisecondsSinceEpoch / 1000 >= exp;
    } catch (_) {
      return true;
    }
  }
}
