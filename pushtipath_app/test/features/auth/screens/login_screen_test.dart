import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/utils/validation_utils.dart';

/// Unit tests for login screen validation integration
///
/// These tests verify that ValidationUtils is correctly integrated
/// into the login screen's phone and password fields.
void main() {
  group('Login Screen Validation Integration Tests', () {
    group('Phone Validation', () {
      test('Empty phone number returns error', () {
        final result = ValidationUtils.validatePhone(null);
        expect(result, equals('ফোন নম্বর প্রয়োজন'));

        final result2 = ValidationUtils.validatePhone('');
        expect(result2, equals('ফোন নম্বর প্রয়োজন'));
      });

      test('Invalid phone format returns error', () {
        // Wrong prefix (not starting with 01)
        final result1 = ValidationUtils.validatePhone('+88012345678901');
        expect(result1, isNotNull);
        expect(result1, contains('ফোন নম্বর সঠিক নয়'));

        // Too short
        final result2 = ValidationUtils.validatePhone('+880171234567');
        expect(result2, isNotNull);
        expect(result2, contains('ফোন নম্বর সঠিক নয়'));

        // Too long
        final result3 = ValidationUtils.validatePhone('+8801712345678901');
        expect(result3, isNotNull);
        expect(result3, contains('ফোন নম্বর সঠিক নয়'));
      });

      test('Valid phone formats pass validation', () {
        // With +880 prefix
        expect(ValidationUtils.validatePhone('+8801712345678'), isNull);
        expect(ValidationUtils.validatePhone('+8801312345678'), isNull);
        expect(ValidationUtils.validatePhone('+8801912345678'), isNull);

        // Without prefix
        expect(ValidationUtils.validatePhone('01712345678'), isNull);
        expect(ValidationUtils.validatePhone('01312345678'), isNull);
        expect(ValidationUtils.validatePhone('01912345678'), isNull);
      });

      test('Login screen phone field format (+880 + 11 digits)', () {
        // Simulating what the login screen does: user enters 11 digits,
        // validator adds +880 prefix
        final userInput = '1712345678'; // 10 digits as user enters
        final fullPhone = '+880$userInput'; // What validator receives
        
        final result = ValidationUtils.validatePhone(fullPhone);
        expect(result, isNull, reason: 'Valid phone should pass validation');
      });
    });

    group('Password Validation', () {
      test('Empty password returns error', () {
        final result = ValidationUtils.validatePassword(null);
        expect(result, equals('পাসওয়ার্ড প্রয়োজন'));

        final result2 = ValidationUtils.validatePassword('');
        expect(result2, equals('পাসওয়ার্ড প্রয়োজন'));
      });

      test('Short password returns error', () {
        final result = ValidationUtils.validatePassword('Pass1');
        expect(result, equals('পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে'));
      });

      test('Password without uppercase returns error', () {
        final result = ValidationUtils.validatePassword('password123');
        expect(result, equals('পাসওয়ার্ডে কমপক্ষে একটি বড় হাতের অক্ষর থাকতে হবে'));
      });

      test('Password without lowercase returns error', () {
        final result = ValidationUtils.validatePassword('PASSWORD123');
        expect(result, equals('পাসওয়ার্ডে কমপক্ষে একটি ছোট হাতের অক্ষর থাকতে হবে'));
      });

      test('Password without number returns error', () {
        final result = ValidationUtils.validatePassword('Password');
        expect(result, equals('পাসওয়ার্ডে কমপক্ষে একটি সংখ্যা থাকতে হবে'));
      });

      test('Valid strong passwords pass validation', () {
        expect(ValidationUtils.validatePassword('Password123'), isNull);
        expect(ValidationUtils.validatePassword('MyPass123'), isNull);
        expect(ValidationUtils.validatePassword('Secure1Pass'), isNull);
        expect(ValidationUtils.validatePassword('Test@1234'), isNull);
      });
    });

    group('Form Validation Behavior', () {
      test('Both phone and password must be valid for form to submit', () {
        // Invalid phone
        final phoneResult = ValidationUtils.validatePhone('+880123456789');
        expect(phoneResult, isNotNull, 
            reason: 'Invalid phone should fail validation');

        // Invalid password
        final passwordResult = ValidationUtils.validatePassword('weak');
        expect(passwordResult, isNotNull,
            reason: 'Weak password should fail validation');

        // Valid inputs
        final validPhone = ValidationUtils.validatePhone('+8801712345678');
        final validPassword = ValidationUtils.validatePassword('Password123');
        expect(validPhone, isNull, 
            reason: 'Valid phone should pass');
        expect(validPassword, isNull,
            reason: 'Valid password should pass');
      });
    });

    group('Error Message Specificity', () {
      test('Phone validation provides specific error messages', () {
        final emptyError = ValidationUtils.validatePhone('');
        expect(emptyError, contains('প্রয়োজন'));

        final formatError = ValidationUtils.validatePhone('+880123456789');
        expect(formatError, contains('সঠিক নয়'));
        expect(formatError, contains('০১ দিয়ে শুরু'));
      });

      test('Password validation provides specific error messages', () {
        final emptyError = ValidationUtils.validatePassword('');
        expect(emptyError, contains('প্রয়োজন'));

        final shortError = ValidationUtils.validatePassword('Pass1');
        expect(shortError, contains('৮ অক্ষর'));

        final noUpperError = ValidationUtils.validatePassword('password123');
        expect(noUpperError, contains('বড় হাতের অক্ষর'));

        final noLowerError = ValidationUtils.validatePassword('PASSWORD123');
        expect(noLowerError, contains('ছোট হাতের অক্ষর'));

        final noNumberError = ValidationUtils.validatePassword('Password');
        expect(noNumberError, contains('সংখ্যা'));
      });
    });
  });
}
