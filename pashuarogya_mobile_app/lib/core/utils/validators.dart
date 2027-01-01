class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final normalized = value.trim();
    final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return regex.hasMatch(normalized) ? null : 'Enter a valid email address';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return value.length >= 8 ? null : 'Use at least 8 characters';
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final normalized = value.trim();
    final regex = RegExp(r'^(\+91)?[6-9]\d{9}$');
    return regex.hasMatch(normalized) ? null : 'Enter a valid 10-digit phone number';
  }
}
