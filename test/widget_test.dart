import 'package:flutter_test/flutter_test.dart';
import 'package:creative_projects_organizer/core/utils/form_validators.dart';

// Ці перевірки не потребують підключення до справжнього Firebase-проєкту.
void main() {
  group('Валідація форм Creative Space', () {
    test('порожнє ім’я відхиляється', () {
      expect(FormValidators.name('  '), isNotNull);
      expect(FormValidators.name('Олена'), isNull);
    });
    test('email перевіряється', () {
      expect(FormValidators.email('abc'), isNotNull);
      expect(FormValidators.email('test@example.com'), isNull);
    });
    test('пароль має містити мінімум 8 символів', () {
      expect(FormValidators.password('1234567'), isNotNull);
      expect(FormValidators.password('12345678'), isNull);
    });
    test('підтвердження пароля має збігатися', () {
      expect(FormValidators.confirmPassword('a', 'b'), isNotNull);
      expect(FormValidators.confirmPassword('abc12345', 'abc12345'), isNull);
    });
  });
}
