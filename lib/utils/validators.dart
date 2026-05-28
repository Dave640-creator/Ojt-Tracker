class Validators {
  /// Returns null if valid, error message if invalid
  static String? validateDate(String value) {
    if (value.isEmpty) return null; // allow empty, will use today
    try {
      final parsed = DateTime.parse(value);
      if (parsed.year < 2000 || parsed.year > 2100) {
        return 'Enter a valid year (2000–2100)';
      }
      return null;
    } catch (_) {
      return 'Format must be YYYY-MM-DD (e.g. 2026-03-15)';
    }
  }

  static String? validateHours(String value) {
    if (value.isEmpty) return null;
    final n = double.tryParse(value);
    if (n == null) return 'Must be a number';
    if (n < 0) return 'Cannot be negative';
    if (n > 24) return 'Cannot exceed 24 hours';
    return null;
  }

  static String? validateRequired(String value, String fieldName) {
    if (value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Minimum 6 characters';
    return null;
  }
}
