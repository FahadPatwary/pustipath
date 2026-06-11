import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/exceptions/validation_exception.dart';
import 'package:pushtipath_app/models/child.dart';

void main() {
  group('Child Model Validation', () {
    final now = DateTime.now();
    final validChildJson = {
      'id': 'test-id',
      'mother_id': 'mother-id',
      'name': 'Test Child',
      'date_of_birth': DateTime(now.year - 2, now.month, now.day)
          .toIso8601String()
          .split('T')
          .first, // 24 months old
      'birth_weight_kg': 3.5,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    };

    group('validate() method', () {
      test('should pass validation for valid child data', () {
        final child = Child.fromJson(validChildJson);
        expect(() => child.validate(), returnsNormally);
      });

      test('should pass validation when birth weight is null', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..remove('birth_weight_kg');
        final child = Child.fromJson(json);
        expect(() => child.validate(), returnsNormally);
      });

      test('should throw ValidationException when birth weight is 0', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['birth_weight_kg'] = 0.0;
        expect(
          () => Child.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'birthWeightKg',
          )),
        );
      });

      test('should throw ValidationException when birth weight is negative', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['birth_weight_kg'] = -1.5;
        expect(
          () => Child.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'birthWeightKg',
          )),
        );
      });

      test('should throw ValidationException when birth weight is >= 50 kg', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['birth_weight_kg'] = 50.0;
        expect(
          () => Child.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'birthWeightKg',
          )),
        );
      });

      test('should pass validation for birth weight at upper boundary (49.9 kg)',
          () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['birth_weight_kg'] = 49.9;
        final child = Child.fromJson(json);
        expect(() => child.validate(), returnsNormally);
      });

      test('should pass validation for birth weight at lower boundary (0.1 kg)',
          () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['birth_weight_kg'] = 0.1;
        final child = Child.fromJson(json);
        expect(() => child.validate(), returnsNormally);
      });

      test('should pass validation for age at 0 months', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['date_of_birth'] = now.toIso8601String().split('T').first;
        final child = Child.fromJson(json);
        expect(() => child.validate(), returnsNormally);
      });

      test('should pass validation for age at 60 months', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['date_of_birth'] = DateTime(now.year - 5, now.month, now.day)
              .toIso8601String()
              .split('T')
              .first;
        final child = Child.fromJson(json);
        expect(() => child.validate(), returnsNormally);
      });

      test('should throw ValidationException when age is > 60 months', () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['date_of_birth'] = DateTime(now.year - 6, now.month, now.day)
              .toIso8601String()
              .split('T')
              .first; // 72 months old
        expect(
          () => Child.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'age',
          )),
        );
      });

      test('should throw ValidationException when age is negative (future date)',
          () {
        final json = Map<String, dynamic>.from(validChildJson)
          ..['date_of_birth'] = DateTime(now.year + 1, now.month, now.day)
              .toIso8601String()
              .split('T')
              .first;
        expect(
          () => Child.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'age',
          )),
        );
      });
    });

    group('fromJson', () {
      test('should create child and validate automatically', () {
        final child = Child.fromJson(validChildJson);
        expect(child.name, 'Test Child');
        expect(child.birthWeightKg, 3.5);
      });

      test('should throw ValidationException for invalid data during fromJson',
          () {
        final invalidJson = Map<String, dynamic>.from(validChildJson)
          ..['birth_weight_kg'] = 0.0;
        expect(() => Child.fromJson(invalidJson), throwsA(isA<ValidationException>()));
      });
    });

    group('ValidationException', () {
      test('should include field name in toString', () {
        final exception = ValidationException('Invalid value', field: 'weight');
        expect(exception.toString(), contains('weight'));
        expect(exception.toString(), contains('Invalid value'));
      });

      test('should work without field name', () {
        final exception = ValidationException('Invalid value');
        expect(exception.toString(), contains('Invalid value'));
        expect(exception.toString(), isNot(contains('null')));
      });
    });
  });
}
