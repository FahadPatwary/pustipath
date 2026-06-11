import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/exceptions/validation_exception.dart';
import 'package:pushtipath_app/models/anthropometric_metric.dart';

void main() {
  group('AnthropometricMetric Model Validation', () {
    final now = DateTime.now();
    final validMetricJson = {
      'id': 'test-metric-id',
      'child_id': 'test-child-id',
      'weight_kg': 10.5,
      'height_cm': 75.0,
      'muac_cm': 15.0,
      'head_circumference_cm': 45.0,
      'measured_at': now.toIso8601String(),
      'created_at': now.toIso8601String(),
    };

    group('validate() method - weight validation', () {
      test('should pass validation for valid weight', () {
        final metric = AnthropometricMetric.fromJson(validMetricJson);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should throw ValidationException when weight is 0', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['weight_kg'] = 0.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'weightKg',
          )),
        );
      });

      test('should throw ValidationException when weight is negative', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['weight_kg'] = -1.5;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'weightKg',
          )),
        );
      });

      test('should throw ValidationException when weight is >= 50 kg', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['weight_kg'] = 50.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'weightKg',
          )),
        );
      });

      test('should pass validation for weight at upper boundary (49.9 kg)', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['weight_kg'] = 49.9;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should pass validation for weight at lower boundary (0.1 kg)', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['weight_kg'] = 0.1;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });
    });

    group('validate() method - height validation', () {
      test('should pass validation when height is null', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..remove('height_cm');
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should throw ValidationException when height is 0', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['height_cm'] = 0.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'heightCm',
          )),
        );
      });

      test('should throw ValidationException when height is negative', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['height_cm'] = -10.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'heightCm',
          )),
        );
      });

      test('should throw ValidationException when height is >= 150 cm', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['height_cm'] = 150.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'heightCm',
          )),
        );
      });

      test('should pass validation for height at upper boundary (149.9 cm)',
          () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['height_cm'] = 149.9;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should pass validation for height at lower boundary (0.1 cm)', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['height_cm'] = 0.1;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });
    });

    group('validate() method - MUAC validation', () {
      test('should pass validation when MUAC is null', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..remove('muac_cm');
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should throw ValidationException when MUAC is 0', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['muac_cm'] = 0.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'muacCm',
          )),
        );
      });

      test('should throw ValidationException when MUAC is negative', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['muac_cm'] = -5.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'muacCm',
          )),
        );
      });

      test('should throw ValidationException when MUAC is >= 30 cm', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['muac_cm'] = 30.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'muacCm',
          )),
        );
      });

      test('should pass validation for MUAC at upper boundary (29.9 cm)', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['muac_cm'] = 29.9;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should pass validation for MUAC at lower boundary (0.1 cm)', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['muac_cm'] = 0.1;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });
    });

    group('validate() method - head circumference validation', () {
      test('should pass validation when head circumference is null', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..remove('head_circumference_cm');
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test('should throw ValidationException when head circumference is 0', () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['head_circumference_cm'] = 0.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'headCircumferenceCm',
          )),
        );
      });

      test('should throw ValidationException when head circumference is negative',
          () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['head_circumference_cm'] = -10.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'headCircumferenceCm',
          )),
        );
      });

      test('should throw ValidationException when head circumference is >= 60 cm',
          () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['head_circumference_cm'] = 60.0;
        expect(
          () => AnthropometricMetric.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'headCircumferenceCm',
          )),
        );
      });

      test(
          'should pass validation for head circumference at upper boundary (59.9 cm)',
          () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['head_circumference_cm'] = 59.9;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });

      test(
          'should pass validation for head circumference at lower boundary (0.1 cm)',
          () {
        final json = Map<String, dynamic>.from(validMetricJson)
          ..['head_circumference_cm'] = 0.1;
        final metric = AnthropometricMetric.fromJson(json);
        expect(() => metric.validate(), returnsNormally);
      });
    });

    group('fromJson', () {
      test('should create metric and validate automatically', () {
        final metric = AnthropometricMetric.fromJson(validMetricJson);
        expect(metric.weightKg, 10.5);
        expect(metric.heightCm, 75.0);
        expect(metric.muacCm, 15.0);
        expect(metric.headCircumferenceCm, 45.0);
      });

      test('should throw ValidationException for invalid weight during fromJson',
          () {
        final invalidJson = Map<String, dynamic>.from(validMetricJson)
          ..['weight_kg'] = 0.0;
        expect(() => AnthropometricMetric.fromJson(invalidJson),
            throwsA(isA<ValidationException>()));
      });

      test('should throw ValidationException for invalid height during fromJson',
          () {
        final invalidJson = Map<String, dynamic>.from(validMetricJson)
          ..['height_cm'] = 150.0;
        expect(() => AnthropometricMetric.fromJson(invalidJson),
            throwsA(isA<ValidationException>()));
      });

      test('should throw ValidationException for invalid MUAC during fromJson',
          () {
        final invalidJson = Map<String, dynamic>.from(validMetricJson)
          ..['muac_cm'] = -1.0;
        expect(() => AnthropometricMetric.fromJson(invalidJson),
            throwsA(isA<ValidationException>()));
      });

      test(
          'should throw ValidationException for invalid head circumference during fromJson',
          () {
        final invalidJson = Map<String, dynamic>.from(validMetricJson)
          ..['head_circumference_cm'] = 60.0;
        expect(() => AnthropometricMetric.fromJson(invalidJson),
            throwsA(isA<ValidationException>()));
      });
    });

    group('edge cases', () {
      test('should handle all optional fields being null', () {
        final minimalJson = {
          'id': 'test-metric-id',
          'child_id': 'test-child-id',
          'weight_kg': 10.5,
          'measured_at': now.toIso8601String(),
          'created_at': now.toIso8601String(),
        };
        final metric = AnthropometricMetric.fromJson(minimalJson);
        expect(() => metric.validate(), returnsNormally);
        expect(metric.heightCm, isNull);
        expect(metric.muacCm, isNull);
        expect(metric.headCircumferenceCm, isNull);
      });

      test('should validate all measurements when all are provided', () {
        final metric = AnthropometricMetric.fromJson(validMetricJson);
        expect(() => metric.validate(), returnsNormally);
        expect(metric.weightKg, 10.5);
        expect(metric.heightCm, 75.0);
        expect(metric.muacCm, 15.0);
        expect(metric.headCircumferenceCm, 45.0);
      });
    });
  });
}
