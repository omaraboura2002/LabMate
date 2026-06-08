class FormValidators {
  const FormValidators._();

  static String? requiredEmail(String? value) {
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return 'Please enter your email';
    }
    if (!normalizedValue.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? requiredEmailShort(String? value) {
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return 'Please enter email';
    }
    if (!normalizedValue.contains('@')) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? requiredName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter full name';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) {
      return 'Password must be at least 6 chars';
    }
    return null;
  }

  static String? confirmPassword({
    required String? value,
    required String password,
  }) {
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
