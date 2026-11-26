class FormValidators {
  FormValidators._();

  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Введіть ім’я.';
    if (name.length > 100) return 'Ім’я має містити не більше 100 символів.';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Введіть електронну пошту.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Введіть правильний email.';
    }
    if (email.length > 254) return 'Email занадто довгий.';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль.';
    if (value.length < 8) return 'Пароль має містити мінімум 8 символів.';
    return null;
  }

  static String? requiredPassword(String? value) =>
      value == null || value.isEmpty ? 'Введіть пароль.' : null;

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Повторіть пароль.';
    if (value != original) return 'Паролі не збігаються.';
    return null;
  }
}
