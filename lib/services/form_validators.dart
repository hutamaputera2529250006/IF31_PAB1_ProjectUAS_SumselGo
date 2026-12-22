class FormValidators {
  const FormValidators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _upperCase = RegExp(r'[A-Z]');
  static final RegExp _lowerCase = RegExp(r'[a-z]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _special = RegExp(r'[!@#\$%^&*(),.?":{}|<>]');
  static const String passwordRule =
      'Minimal 8 karakter, kombinasi huruf besar, huruf kecil, angka, '
      'dan simbol (misalnya !@#\$%).';

  static String? notEmpty(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label tidak boleh kosong.';
    }
    return null;
  }

  static String? email(String? value) {
    final String? empty = notEmpty(value, 'Email');
    if (empty != null) return empty;
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? password(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'Password tidak boleh kosong.';
    if (!isStrongPassword(text)) return passwordRule;
    return null;
  }

  static bool isStrongPassword(String password) {
    return password.length >= 8 &&
        _upperCase.hasMatch(password) &&
        _lowerCase.hasMatch(password) &&
        _digit.hasMatch(password) &&
        _special.hasMatch(password);
  }
}