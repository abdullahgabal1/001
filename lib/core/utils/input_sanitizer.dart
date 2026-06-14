/// InputSanitizer — applied to all user-provided text before sending to API.
/// Prevents injection attacks and normalizes input.
class InputSanitizer {
  InputSanitizer._();

  /// Strips leading/trailing whitespace and limits string length.
  static String clean(String input, {int maxLength = 1000}) {
    return input.trim().substring(0, input.trim().length.clamp(0, maxLength));
  }

  /// Normalizes Egyptian phone numbers to international format.
  static String normalizeEgyptPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('20') && digits.length == 12) return '+$digits';
    if (digits.startsWith('0') && digits.length == 11) return '+20${digits.substring(1)}';
    if (digits.length == 10) return '+20$digits';
    return phone;
  }

  /// Validates email format strictly.
  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email.trim());
  }

  /// Sanitizes search queries — removes special characters that could
  /// cause issues in URL params.
  static String sanitizeSearchQuery(String q) {
    return q.replaceAll(RegExp(r'[<>"\{\}\|\\\^\[\]`]'), '').trim();
  }
}
