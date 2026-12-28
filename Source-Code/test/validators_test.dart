import 'package:cleana/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('validates username rules', () {
      expect(Validators.validateUsername(''), isNotNull);
      expect(Validators.validateUsername('ab'), isNotNull);
      expect(Validators.validateUsername('bad name!'), isNotNull);
      expect(Validators.validateUsername('gayathri_green'), isNull);
    });

    test('validates email format', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('not-an-email'), isNotNull);
      expect(Validators.validateEmail('user@example.com'), isNull);
    });

    test('validates password length and strength score', () {
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('123456'), isNull);
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('abcdef'), 1);
      expect(Validators.passwordStrength('Abcdef12!'), 4);
      expect(Validators.passwordStrengthLabel(4), 'Strong');
    });

    test('validates volunteer full name, phone number, and address', () {
      expect(Validators.validateFullName(''), isNotNull);
      expect(Validators.validateFullName('A'), isNotNull);
      expect(Validators.validateFullName('Gayathri Raman'), isNull);

      expect(Validators.validatePhoneNumber(''), isNotNull);
      expect(Validators.validatePhoneNumber('1234'), isNotNull);
      expect(Validators.validatePhoneNumber('+91 98765 43210'), isNull);

      expect(Validators.validateAddress(''), isNotNull);
      expect(Validators.validateAddress('Short'), isNotNull);
      expect(
        Validators.validateAddress('12 Adyar Main Road, Chennai 600020'),
        isNull,
      );
    });
  });
}
