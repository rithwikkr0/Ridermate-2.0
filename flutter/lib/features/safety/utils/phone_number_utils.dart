/// RiderMate 2.0 — Phone Number Normalization Utility
/// Handles Indian phone numbers, international E.164 formats, and emergency short codes safely.
class PhoneNumberUtils {
  /// Normalizes a raw phone number into a consistent E.164 format.
  ///
  /// Examples:
  /// - `9876543210` -> `+919876543210`
  /// - `+919876543210` -> `+919876543210`
  /// - `919876543210` -> `+919876543210`
  /// - `09876543210` -> `+919876543210`
  /// - `+91 98765 43210` -> `+919876543210`
  /// - `+14155552671` -> `+14155552671` (preserves foreign country codes without adding +91)
  /// - `112` -> `112` (preserves emergency short codes)
  static String normalize(String rawPhone) {
    if (rawPhone.trim().isEmpty) return '';

    // Strip whitespace, brackets, parens, hyphens, and dots
    var cleaned = rawPhone.trim().replaceAll(RegExp(r'[\s\-\(\)\.]'), '');

    // Emergency short codes (e.g. 112, 100, 108, 911)
    if (RegExp(r'^\d{3,5}$').hasMatch(cleaned)) {
      return cleaned;
    }

    // Handles + prefix
    if (cleaned.startsWith('+')) {
      final digitsAfterPlus = cleaned.substring(1).replaceAll(RegExp(r'\D'), '');
      // If +91 followed by 10 digits
      if (digitsAfterPlus.startsWith('91') && digitsAfterPlus.length == 12) {
        return '+91${digitsAfterPlus.substring(2)}';
      }
      // Preserve other international country codes
      if (digitsAfterPlus.isNotEmpty) {
        return '+$digitsAfterPlus';
      }
      return cleaned;
    }

    // Handles 00 prefix (international dialing code)
    if (cleaned.startsWith('00')) {
      final digits = cleaned.substring(2).replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('91') && digits.length == 12) {
        return '+91${digits.substring(2)}';
      }
      if (digits.isNotEmpty) {
        return '+$digits';
      }
    }

    final digitsOnly = cleaned.replaceAll(RegExp(r'\D'), '');

    // 0 followed by 10 digits (e.g. 09876543210) -> +919876543210
    if (digitsOnly.startsWith('0') && digitsOnly.length == 11) {
      return '+91${digitsOnly.substring(1)}';
    }

    // 91 followed by 10 digits (e.g. 919876543210) -> +919876543210
    if (digitsOnly.startsWith('91') && digitsOnly.length == 12) {
      return '+91${digitsOnly.substring(2)}';
    }

    // Exactly 10 digits (standard Indian mobile number) -> +919876543210
    if (digitsOnly.length == 10) {
      return '+91$digitsOnly';
    }

    // Fallback: digits only if not matched
    if (digitsOnly.isNotEmpty) {
      return digitsOnly;
    }

    return cleaned;
  }

  /// Verifies if the normalized phone number is valid.
  static bool isValid(String normalizedPhone) {
    if (normalizedPhone.isEmpty) return false;
    // Emergency short codes: 112, 100, 108, 911, etc.
    if (RegExp(r'^\d{3,5}$').hasMatch(normalizedPhone)) return true;
    // E.164 format: + followed by 7 to 15 digits
    if (RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(normalizedPhone)) return true;
    return false;
  }

  /// Formats a phone number for user-friendly UI display.
  static String formatDisplay(String phone) {
    final normalized = normalize(phone);
    if (normalized.startsWith('+91') && normalized.length == 13) {
      final p1 = normalized.substring(3, 8);
      final p2 = normalized.substring(8);
      return '+91 $p1 $p2';
    }
    return normalized.isNotEmpty ? normalized : phone;
  }
}
