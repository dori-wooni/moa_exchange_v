class InputValidator {
  static const int maxIntegerDigits = 9;
  static const int maxDecimalDigits = 4;
  static const double minRate = 0.000001;
  static const double maxRate = 10000000.0;

  /// Returns the new input string after appending [digit], or null if not allowed.
  static String? appendDigit(String current, String digit) {
    final candidate = current == '0' ? digit : current + digit;
    return _validate(candidate) ? candidate : null;
  }

  /// Returns the new input string after appending a decimal point, or null if not allowed.
  static String? appendDecimal(String current) {
    if (current.contains('.')) return null;
    return '$current.';
  }

  /// Removes the last character. Returns '0' if result would be empty.
  static String backspace(String current) {
    if (current.length <= 1) return '0';
    return current.substring(0, current.length - 1);
  }

  /// Validates a rate value from the API.
  static bool isValidRate(double rate) {
    if (rate.isNaN || rate.isInfinite) return false;
    return rate >= minRate && rate <= maxRate;
  }

  static bool _validate(String input) {
    if (input.isEmpty) return false;
    final parts = input.split('.');
    final intPart = parts[0];
    if (intPart.length > maxIntegerDigits) return false;
    if (parts.length > 1 && parts[1].length > maxDecimalDigits) return false;
    return true;
  }

  /// Returns the numeric value of an input string (0 for empty/invalid).
  static double parseInput(String input) {
    if (input.isEmpty || input == '0') return 0;
    return double.tryParse(input) ?? 0;
  }
}
