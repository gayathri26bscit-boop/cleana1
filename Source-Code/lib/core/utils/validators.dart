/// Reusable form validation and password strength utilities.
abstract final class Validators {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,24}$');

  static String? validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please choose a username.';
    }
    if (!_usernamePattern.hasMatch(trimmed)) {
      return 'Use 3–24 letters, numbers, or underscores.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your phone number.';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\s+\-()]'), '');
    if (!RegExp(r'^\d{7,15}$').hasMatch(digitsOnly)) {
      return 'Enter a valid phone number (7–15 digits).';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your address.';
    }
    if (trimmed.length < 8) {
      return 'Enter a complete address (8+ characters).';
    }
    return null;
  }

  /// Returns a password strength score from 0 (empty) to 4 (strong).
  static int passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 6) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password) || password.length >= 10) {
      score++;
    }
    return score;
  }

  static String passwordStrengthLabel(int score) => switch (score) {
        1 => 'Weak',
        2 => 'Fair',
        3 => 'Good',
        4 => 'Strong',
        _ => '—',
      };
}
