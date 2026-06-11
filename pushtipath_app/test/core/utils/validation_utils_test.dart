import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/utils/validation_utils.dart';

void main() {
  group('ValidationUtils.validatePhone', () {
    test('should return null for valid Bangladesh phone number without country code', () {
      expect(ValidationUtils.validatePhone('01712345678'), isNull);
      expect(ValidationUtils.validatePhone('01812345678'), isNull);
      expect(ValidationUtils.validatePhone('01912345678'), isNull);
      expect(ValidationUtils.validatePhone('01312345678'), isNull);
      expect(ValidationUtils.validatePhone('01412345678'), isNull);
      expect(ValidationUtils.validatePhone('01512345678'), isNull);
      expect(ValidationUtils.validatePhone('01612345678'), isNull);
    });

    test('should return null for valid Bangladesh phone number with country code', () {
      expect(ValidationUtils.validatePhone('+8801712345678'), isNull);
      expect(ValidationUtils.validatePhone('+8801812345678'), isNull);
      expect(ValidationUtils.validatePhone('+8801912345678'), isNull);
    });

    test('should return null for valid phone with whitespace (trimmed)', () {
      expect(ValidationUtils.validatePhone('  01712345678  '), isNull);
      expect(ValidationUtils.validatePhone(' +8801712345678 '), isNull);
    });

    test('should return error for null or empty phone', () {
      expect(ValidationUtils.validatePhone(null), isNotNull);
      expect(ValidationUtils.validatePhone(''), isNotNull);
      expect(ValidationUtils.validatePhone('   '), isNotNull);
    });

    test('should return error for phone with invalid prefix', () {
      expect(ValidationUtils.validatePhone('01012345678'), isNotNull); // 010 not valid
      expect(ValidationUtils.validatePhone('01112345678'), isNotNull); // 011 not valid
      expect(ValidationUtils.validatePhone('01212345678'), isNotNull); // 012 not valid
      expect(ValidationUtils.validatePhone('02012345678'), isNotNull); // 020 not valid
    });

    test('should return error for phone with wrong length', () {
      expect(ValidationUtils.validatePhone('017123456'), isNotNull); // Too short
      expect(ValidationUtils.validatePhone('0171234567890'), isNotNull); // Too long
      expect(ValidationUtils.validatePhone('1712345678'), isNotNull); // Missing leading 0
    });

    test('should return error for phone with non-numeric characters', () {
      expect(ValidationUtils.validatePhone('017123456ab'), isNotNull);
      expect(ValidationUtils.validatePhone('017-1234-5678'), isNotNull);
      expect(ValidationUtils.validatePhone('017 1234 5678'), isNotNull);
    });

    test('should return error for phone with invalid country code', () {
      expect(ValidationUtils.validatePhone('+8701712345678'), isNotNull); // Wrong country code
      expect(ValidationUtils.validatePhone('+91712345678'), isNotNull); // India code
    });
  });

  group('ValidationUtils.validateEmail', () {
    test('should return null for valid email addresses', () {
      expect(ValidationUtils.validateEmail('test@example.com'), isNull);
      expect(ValidationUtils.validateEmail('user.name@example.com'), isNull);
      expect(ValidationUtils.validateEmail('user+tag@example.co.uk'), isNull);
      expect(ValidationUtils.validateEmail('user_name@example-domain.com'), isNull);
      expect(ValidationUtils.validateEmail('123@example.com'), isNull);
      expect(ValidationUtils.validateEmail('a@b.co'), isNull);
    });

    test('should return null for valid email with whitespace (trimmed)', () {
      expect(ValidationUtils.validateEmail('  test@example.com  '), isNull);
      expect(ValidationUtils.validateEmail(' user@domain.com '), isNull);
    });

    test('should return error for null or empty email', () {
      expect(ValidationUtils.validateEmail(null), isNotNull);
      expect(ValidationUtils.validateEmail(''), isNotNull);
      expect(ValidationUtils.validateEmail('   '), isNotNull);
    });

    test('should return error for email without @ symbol', () {
      expect(ValidationUtils.validateEmail('testexample.com'), isNotNull);
      expect(ValidationUtils.validateEmail('test.example.com'), isNotNull);
    });

    test('should return error for email without domain', () {
      expect(ValidationUtils.validateEmail('test@'), isNotNull);
      expect(ValidationUtils.validateEmail('test@.com'), isNotNull);
    });

    test('should return error for email without TLD', () {
      expect(ValidationUtils.validateEmail('test@example'), isNotNull);
      expect(ValidationUtils.validateEmail('test@example.'), isNotNull);
    });

    test('should return error for email with invalid characters', () {
      expect(ValidationUtils.validateEmail('test @example.com'), isNotNull);
      expect(ValidationUtils.validateEmail('test@exam ple.com'), isNotNull);
      expect(ValidationUtils.validateEmail('test@example..com'), isNotNull);
    });

    test('should return error for email with TLD less than 2 characters', () {
      expect(ValidationUtils.validateEmail('test@example.c'), isNotNull);
    });
  });

  group('ValidationUtils.validatePassword', () {
    test('should return null for valid passwords', () {
      expect(ValidationUtils.validatePassword('Password1'), isNull);
      expect(ValidationUtils.validatePassword('MyPass123'), isNull);
      expect(ValidationUtils.validatePassword('Secure@Pass1'), isNull);
      expect(ValidationUtils.validatePassword('Test1234'), isNull);
      expect(ValidationUtils.validatePassword('aB3defgh'), isNull);
    });

    test('should return error for null or empty password', () {
      expect(ValidationUtils.validatePassword(null), isNotNull);
      expect(ValidationUtils.validatePassword(''), isNotNull);
    });

    test('should return error for password less than 8 characters', () {
      expect(ValidationUtils.validatePassword('Pass1'), isNotNull);
      expect(ValidationUtils.validatePassword('Abc123'), isNotNull);
      expect(ValidationUtils.validatePassword('Test12'), isNotNull);
    });

    test('should return error for password without uppercase letter', () {
      expect(ValidationUtils.validatePassword('password1'), isNotNull);
      expect(ValidationUtils.validatePassword('mypass123'), isNotNull);
      expect(ValidationUtils.validatePassword('test1234'), isNotNull);
    });

    test('should return error for password without lowercase letter', () {
      expect(ValidationUtils.validatePassword('PASSWORD1'), isNotNull);
      expect(ValidationUtils.validatePassword('MYPASS123'), isNotNull);
      expect(ValidationUtils.validatePassword('TEST1234'), isNotNull);
    });

    test('should return error for password without number', () {
      expect(ValidationUtils.validatePassword('Password'), isNotNull);
      expect(ValidationUtils.validatePassword('MyPassword'), isNotNull);
      expect(ValidationUtils.validatePassword('TestPass'), isNotNull);
    });

    test('should return error for password with only two requirements met', () {
      expect(ValidationUtils.validatePassword('password'), isNotNull); // Only lowercase
      expect(ValidationUtils.validatePassword('PASSWORD'), isNotNull); // Only uppercase
      expect(ValidationUtils.validatePassword('12345678'), isNotNull); // Only numbers
      expect(ValidationUtils.validatePassword('password123'), isNotNull); // lowercase + numbers
      expect(ValidationUtils.validatePassword('PASSWORD123'), isNotNull); // uppercase + numbers
      expect(ValidationUtils.validatePassword('PasswordTest'), isNotNull); // upper + lower, no number
    });
  });

  group('ValidationUtils.validateRequired', () {
    test('should return null for non-empty values', () {
      expect(ValidationUtils.validateRequired('test', 'নাম'), isNull);
      expect(ValidationUtils.validateRequired('value', 'ফিল্ড'), isNull);
      expect(ValidationUtils.validateRequired('123', 'নম্বর'), isNull);
      expect(ValidationUtils.validateRequired('a', 'অক্ষর'), isNull);
    });

    test('should return null for non-empty value with whitespace (trimmed)', () {
      expect(ValidationUtils.validateRequired('  test  ', 'নাম'), isNull);
      expect(ValidationUtils.validateRequired(' value ', 'ফিল্ড'), isNull);
    });

    test('should return error for null value', () {
      final result = ValidationUtils.validateRequired(null, 'নাম');
      expect(result, isNotNull);
      expect(result, contains('নাম'));
      expect(result, contains('প্রয়োজন'));
    });

    test('should return error for empty string', () {
      final result = ValidationUtils.validateRequired('', 'ফিল্ড');
      expect(result, isNotNull);
      expect(result, contains('ফিল্ড'));
      expect(result, contains('প্রয়োজন'));
    });

    test('should return error for whitespace-only string', () {
      final result = ValidationUtils.validateRequired('   ', 'নম্বর');
      expect(result, isNotNull);
      expect(result, contains('নম্বর'));
      expect(result, contains('প্রয়োজন'));
    });

    test('should include field name in error message', () {
      expect(ValidationUtils.validateRequired(null, 'নাম'), contains('নাম'));
      expect(ValidationUtils.validateRequired('', 'ইমেইল'), contains('ইমেইল'));
      expect(ValidationUtils.validateRequired('  ', 'ঠিকানা'), contains('ঠিকানা'));
    });
  });

  group('ValidationUtils.validateWeight', () {
    test('should return null for valid weight values', () {
      expect(ValidationUtils.validateWeight('10'), isNull);
      expect(ValidationUtils.validateWeight('25.5'), isNull);
      expect(ValidationUtils.validateWeight('1'), isNull);
      expect(ValidationUtils.validateWeight('50'), isNull);
      expect(ValidationUtils.validateWeight('15.75'), isNull);
    });

    test('should return null for valid weight with whitespace (trimmed)', () {
      expect(ValidationUtils.validateWeight('  10  '), isNull);
      expect(ValidationUtils.validateWeight(' 25.5 '), isNull);
    });

    test('should return error for null or empty weight', () {
      expect(ValidationUtils.validateWeight(null), isNotNull);
      expect(ValidationUtils.validateWeight(''), isNotNull);
      expect(ValidationUtils.validateWeight('   '), isNotNull);
    });

    test('should return error for non-numeric weight', () {
      expect(ValidationUtils.validateWeight('abc'), isNotNull);
      expect(ValidationUtils.validateWeight('10kg'), isNotNull);
      expect(ValidationUtils.validateWeight('ten'), isNotNull);
    });

    test('should return error for zero or negative weight', () {
      expect(ValidationUtils.validateWeight('0'), isNotNull);
      expect(ValidationUtils.validateWeight('-5'), isNotNull);
      expect(ValidationUtils.validateWeight('-10.5'), isNotNull);
    });

    test('should return error for weight below minimum', () {
      expect(ValidationUtils.validateWeight('0.5'), isNotNull);
      expect(ValidationUtils.validateWeight('0.9'), isNotNull);
    });

    test('should return error for weight above maximum', () {
      expect(ValidationUtils.validateWeight('51'), isNotNull);
      expect(ValidationUtils.validateWeight('100'), isNotNull);
      expect(ValidationUtils.validateWeight('50.1'), isNotNull);
    });

    test('should respect custom min and max values', () {
      expect(ValidationUtils.validateWeight('5', minKg: 3, maxKg: 60), isNull);
      expect(ValidationUtils.validateWeight('2', minKg: 3, maxKg: 60), isNotNull);
      expect(ValidationUtils.validateWeight('61', minKg: 3, maxKg: 60), isNotNull);
    });
  });

  group('ValidationUtils.validateHeight', () {
    test('should return null for valid height values', () {
      expect(ValidationUtils.validateHeight('75'), isNull);
      expect(ValidationUtils.validateHeight('100.5'), isNull);
      expect(ValidationUtils.validateHeight('30'), isNull);
      expect(ValidationUtils.validateHeight('150'), isNull);
      expect(ValidationUtils.validateHeight('85.25'), isNull);
    });

    test('should return null for valid height with whitespace (trimmed)', () {
      expect(ValidationUtils.validateHeight('  75  '), isNull);
      expect(ValidationUtils.validateHeight(' 100.5 '), isNull);
    });

    test('should return null for empty height when not required', () {
      expect(ValidationUtils.validateHeight(null, required: false), isNull);
      expect(ValidationUtils.validateHeight('', required: false), isNull);
      expect(ValidationUtils.validateHeight('   ', required: false), isNull);
    });

    test('should return error for empty height when required', () {
      expect(ValidationUtils.validateHeight(null, required: true), isNotNull);
      expect(ValidationUtils.validateHeight('', required: true), isNotNull);
      expect(ValidationUtils.validateHeight('   ', required: true), isNotNull);
    });

    test('should return error for non-numeric height', () {
      expect(ValidationUtils.validateHeight('abc'), isNotNull);
      expect(ValidationUtils.validateHeight('75cm'), isNotNull);
      expect(ValidationUtils.validateHeight('seventy'), isNotNull);
    });

    test('should return error for zero or negative height', () {
      expect(ValidationUtils.validateHeight('0'), isNotNull);
      expect(ValidationUtils.validateHeight('-10'), isNotNull);
      expect(ValidationUtils.validateHeight('-50.5'), isNotNull);
    });

    test('should return error for height below minimum', () {
      expect(ValidationUtils.validateHeight('29'), isNotNull);
      expect(ValidationUtils.validateHeight('20'), isNotNull);
      expect(ValidationUtils.validateHeight('29.9'), isNotNull);
    });

    test('should return error for height above maximum', () {
      expect(ValidationUtils.validateHeight('151'), isNotNull);
      expect(ValidationUtils.validateHeight('200'), isNotNull);
      expect(ValidationUtils.validateHeight('150.1'), isNotNull);
    });

    test('should respect custom min and max values', () {
      expect(ValidationUtils.validateHeight('50', minCm: 40, maxCm: 130), isNull);
      expect(ValidationUtils.validateHeight('39', minCm: 40, maxCm: 130), isNotNull);
      expect(ValidationUtils.validateHeight('131', minCm: 40, maxCm: 130), isNotNull);
    });
  });
}
