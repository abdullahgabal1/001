class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    // RFC-5322 simplified check
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    // Require at least one number or special character
    if (!RegExp(r'[0-9!@#\$%^&*]').hasMatch(value)) {
      return 'Password must include a number or special character';
    }
    return null;
  }

  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Enter a valid phone number';
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) return 'OTP is required';
    if (value.trim().length != 6) return 'OTP must be 6 digits';
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) return 'OTP must be numbers only';
    return null;
  }

  static String? age(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final n = int.tryParse(value.trim());
    if (n == null) return 'Enter a valid age';
    if (n < 18 || n > 100) return 'Age must be between 18 and 100';
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required';
    final n = double.tryParse(value.trim().replaceAll(',', ''));
    if (n == null || n <= 0) return 'Enter a valid price';
    return null;
  }
}
