/// Input validators with Arabic user messages.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'أدخل البريد الإلكتروني';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'أدخل بريداً إلكترونياً صحيحاً';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'أدخل كلمة المرور';
    }
    return null;
  }

  static String? validateRequired(String? value, {String label = 'هذا الحقل'}) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $label';
    }
    return null;
  }

  static String? validateScore(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'أدخل الدرجة من ٠ إلى ١٠٠';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0 || parsed > 100) {
      return 'الدرجة يجب أن تكون رقماً صحيحاً بين ٠ و ١٠٠';
    }
    return null;
  }
}
