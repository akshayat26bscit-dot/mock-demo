import '../core/app_constants.dart';

abstract final class Validators {
  static String? requiredText(String? value, String label) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter $label.';
    }
    return null;
  }

  static String? fullName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  static String? phone(String? value, {bool required = true}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return required ? 'Please enter phone number.' : null;
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 3 || digits.length > 13) {
      return 'Enter a valid phone number (3-13 digits).';
    }
    return null;
  }

  static String? mobileOrLandline(String? value, {bool required = true}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return required ? 'Please enter phone number.' : null;
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 13) {
      return 'Enter a valid 10 to 13 digit phone number.';
    }
    return null;
  }

  static bool isPlaceholderDigits(String digits) {
    return digits.isEmpty ||
        digits.startsWith('00000') ||
        RegExp(r'^(\d)\1+$').hasMatch(digits);
  }

  static String? verifiedProviderPhone(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter a real provider phone number before verifying.';
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (isPlaceholderDigits(digits)) {
      return 'Replace the placeholder number (00000...) with a real number to verify.';
    }
    if (digits.length < 10 || digits.length > 13) {
      return 'Enter a valid 10 to 13 digit provider phone number.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return null;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? familyCount(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter household member count.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1 || parsed > 30) {
      return 'Enter a number between 1 and 30.';
    }
    return null;
  }

  static String? emailRequired(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter email address.';
    }
    return email(trimmed);
  }

  static String? loginIdentifier(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter your email or mobile number.';
    }
    if (trimmed.contains('@')) {
      return email(trimmed);
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 13) {
      return 'Enter a valid email or 10-digit mobile number.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Please enter a password.';
    }
    if (text.length < AppConstants.minPasswordLength) {
      return 'Use at least ${AppConstants.minPasswordLength} characters.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(text)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[a-z]').hasMatch(text)) {
      return 'Include at least one lowercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(text)) {
      return 'Include at least one number.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != original) {
      return 'Passwords do not match.';
    }
    return null;
  }
}
