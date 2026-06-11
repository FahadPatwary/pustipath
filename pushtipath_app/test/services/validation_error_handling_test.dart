import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/exceptions/validation_exception.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/models/anthropometric_metric.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';

void main() {
  group('Validation Error Handling Tests', () {
    group('Child Model Validation', () {
      test('should throw ValidationException for invalid birth weight (0 kg)', () {
        expect(
          () => Child.fromJson({
            'id': 'test-id',
            'mother_id': 'mother-id',
            'name': 'Test Child',
            'date_of_birth': '2023-01-01',
            'birth_weight_kg': 0.0,
            'created_at': '2024-01-01T00:00:00Z',
            'updated_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException for invalid birth weight (>50 kg)', () {
        expect(
          () => Child.fromJson({
            'id': 'test-id',
            'mother_id': 'mother-id',
            'name': 'Test Child',
            'date_of_birth': '2023-01-01',
            'birth_weight_kg': 55.0,
            'created_at': '2024-01-01T00:00:00Z',
            'updated_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException for invalid age (>60 months)', () {
        final sixYearsAgo = DateTime.now().subtract(const Duration(days: 365 * 6));
        expect(
          () => Child.fromJson({
            'id': 'test-id',
            'mother_id': 'mother-id',
            'name': 'Test Child',
            'date_of_birth': sixYearsAgo.toIso8601String().split('T').first,
            'created_at': '2024-01-01T00:00:00Z',
            'updated_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should accept valid child data', () {
        final child = Child.fromJson({
          'id': 'test-id',
          'mother_id': 'mother-id',
          'name': 'Test Child',
          'date_of_birth': '2023-01-01',
          'birth_weight_kg': 3.5,
          'created_at': '2024-01-01T00:00:00Z',
          'updated_at': '2024-01-01T00:00:00Z',
        });

        expect(child.name, 'Test Child');
        expect(child.birthWeightKg, 3.5);
      });
    });

    group('AnthropometricMetric Model Validation', () {
      test('should throw ValidationException for invalid weight (0 kg)', () {
        expect(
          () => AnthropometricMetric.fromJson({
            'id': 'test-id',
            'child_id': 'child-id',
            'weight_kg': 0.0,
            'measured_at': '2024-01-01T00:00:00Z',
            'created_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException for invalid height (0 cm)', () {
        expect(
          () => AnthropometricMetric.fromJson({
            'id': 'test-id',
            'child_id': 'child-id',
            'weight_kg': 10.0,
            'height_cm': 0.0,
            'measured_at': '2024-01-01T00:00:00Z',
            'created_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException for invalid MUAC (0 cm)', () {
        expect(
          () => AnthropometricMetric.fromJson({
            'id': 'test-id',
            'child_id': 'child-id',
            'weight_kg': 10.0,
            'muac_cm': 0.0,
            'measured_at': '2024-01-01T00:00:00Z',
            'created_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException for invalid weight (>50 kg)', () {
        expect(
          () => AnthropometricMetric.fromJson({
            'id': 'test-id',
            'child_id': 'child-id',
            'weight_kg': 55.0,
            'measured_at': '2024-01-01T00:00:00Z',
            'created_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should accept valid anthropometric data', () {
        final metric = AnthropometricMetric.fromJson({
          'id': 'test-id',
          'child_id': 'child-id',
          'weight_kg': 10.5,
          'height_cm': 75.0,
          'muac_cm': 13.5,
          'measured_at': '2024-01-01T00:00:00Z',
          'created_at': '2024-01-01T00:00:00Z',
        });

        expect(metric.weightKg, 10.5);
        expect(metric.heightCm, 75.0);
        expect(metric.muacCm, 13.5);
      });
    });

    group('AiAssessmentResult Model Validation', () {
      test('should throw ValidationException for invalid risk score (<0)', () {
        expect(
          () => AiAssessmentResult.fromJson({
            'id': 'test-id',
            'child_id': 'child-id',
            'face_photo_url': 'https://example.com/photo.jpg',
            'malnutrition_risk_score': -0.1,
            'predicted_class': 'green',
            'created_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException for invalid risk score (>1)', () {
        expect(
          () => AiAssessmentResult.fromJson({
            'id': 'test-id',
            'child_id': 'child-id',
            'face_photo_url': 'https://example.com/photo.jpg',
            'malnutrition_risk_score': 1.5,
            'predicted_class': 'green',
            'created_at': '2024-01-01T00:00:00Z',
          }),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should accept valid AI assessment data', () {
        final result = AiAssessmentResult.fromJson({
          'id': 'test-id',
          'child_id': 'child-id',
          'face_photo_url': 'https://example.com/photo.jpg',
          'malnutrition_risk_score': 0.75,
          'predicted_class': 'yellow',
          'created_at': '2024-01-01T00:00:00Z',
        });

        expect(result.malnutritionRiskScore, 0.75);
        expect(result.predictedClass, RiskClass.yellow);
      });
    });
  });
}
