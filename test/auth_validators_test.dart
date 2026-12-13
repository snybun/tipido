import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/auth/services/auth_service.dart';
import 'package:tipido/features/auth/utils/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('validates required fields', () {
      expect(AuthValidators.validateRequired('', 'Password'), isNotNull);
      expect(AuthValidators.validateRequired('   ', 'Password'), isNotNull);
      expect(AuthValidators.validateRequired('secret', 'Password'), isNull);
    });

    test('validates full name', () {
      expect(AuthValidators.validateFullName(''), isNotNull);
      expect(AuthValidators.validateFullName('A'), isNotNull);
      expect(AuthValidators.validateFullName('Alex Rivera'), isNull);
    });

    test('validates email format', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('invalid-email'), isNotNull);
      expect(AuthValidators.validateEmail('user@domain'), isNotNull);
      expect(AuthValidators.validateEmail('alex@example.com'), isNull);
    });

    test('validates password minimum length', () {
      expect(AuthValidators.validatePassword(''), isNotNull);
      expect(AuthValidators.validatePassword('12345'), isNotNull);
      expect(AuthValidators.validatePassword('123456'), isNull);
    });

    test('checks password confirmation match', () {
      expect(
        AuthValidators.validateConfirmPassword('', 'secret123'),
        'Please confirm your password.',
      );
      expect(
        AuthValidators.validateConfirmPassword('different', 'secret123'),
        'Passwords do not match.',
      );
      expect(
        AuthValidators.validateConfirmPassword('secret123', 'secret123'),
        isNull,
      );
    });
  });

  group('FirebaseAuthService error mapping', () {
    test('maps common Firebase Auth codes to friendly messages', () {
      expect(
        FirebaseAuthService.mapFirebaseError('invalid-credential'),
        contains('Incorrect email or password'),
      );
      expect(
        FirebaseAuthService.mapFirebaseError('email-already-in-use'),
        contains('already exists'),
      );
      expect(
        FirebaseAuthService.mapFirebaseError('firebase-not-configured'),
        contains('google-services.json'),
      );
    });
  });
}
