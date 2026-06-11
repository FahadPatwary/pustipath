import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/core/exceptions/validation_exception.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';

void main() {
  group('AiAssessmentResult Model Validation', () {
    final now = DateTime.now();
    final validResultJson = {
      'id': 'test-result-id',
      'child_id': 'test-child-id',
      'metric_id': 'test-metric-id',
      'face_photo_url': 'https://example.com/face.jpg',
      'arm_photo_url': 'https://example.com/arm.jpg',
      'malnutrition_risk_score': 0.5,
      'predicted_class': 'yellow',
      'face_heatmap_url': 'https://example.com/heatmap.jpg',
      'arm_heatmap_url': 'https://example.com/arm_heatmap.jpg',
      'feature_importance': {'feature1': 0.8, 'feature2': 0.2},
      'model_version': 'v1.0.0',
      'inference_time_ms': 150,
      'device_info': {'platform': 'android', 'version': '12'},
      'chw_override': false,
      'created_at': now.toIso8601String(),
    };

    group('validate() method - risk score validation', () {
      test('should pass validation for valid risk score', () {
        final result = AiAssessmentResult.fromJson(validResultJson);
        expect(() => result.validate(), returnsNormally);
      });

      test('should pass validation for risk score of 0', () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 0.0;
        expect(() => AiAssessmentResult.fromJson(json), returnsNormally);
      });

      test('should pass validation for risk score of 1', () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 1.0;
        expect(() => AiAssessmentResult.fromJson(json), returnsNormally);
      });

      test('should throw ValidationException when risk score is negative', () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = -0.1;
        expect(
          () => AiAssessmentResult.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'malnutritionRiskScore',
          )),
        );
      });

      test('should throw ValidationException when risk score is greater than 1',
          () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 1.1;
        expect(
          () => AiAssessmentResult.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'malnutritionRiskScore',
          )),
        );
      });

      test('should throw ValidationException when risk score is much greater than 1',
          () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 5.0;
        expect(
          () => AiAssessmentResult.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'malnutritionRiskScore',
          )),
        );
      });

      test('should throw ValidationException when risk score is much less than 0',
          () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = -5.0;
        expect(
          () => AiAssessmentResult.fromJson(json),
          throwsA(isA<ValidationException>().having(
            (e) => e.field,
            'field',
            'malnutritionRiskScore',
          )),
        );
      });
    });

    group('fromJson() integration', () {
      test('should create valid AiAssessmentResult from valid JSON', () {
        final result = AiAssessmentResult.fromJson(validResultJson);
        expect(result.id, 'test-result-id');
        expect(result.childId, 'test-child-id');
        expect(result.malnutritionRiskScore, 0.5);
        expect(result.predictedClass, RiskClass.yellow);
      });

      test('should throw ValidationException for invalid risk score during fromJson',
          () {
        final invalidJson = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 2.0;
        expect(() => AiAssessmentResult.fromJson(invalidJson),
            throwsA(isA<ValidationException>()));
      });

      test('should handle edge case risk scores correctly', () {
        // Test boundary values
        final json0 = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 0.0;
        final result0 = AiAssessmentResult.fromJson(json0);
        expect(result0.malnutritionRiskScore, 0.0);

        final json1 = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 1.0;
        final result1 = AiAssessmentResult.fromJson(json1);
        expect(result1.malnutritionRiskScore, 1.0);
      });
    });

    group('ValidationException', () {
      test('should include field name in toString', () {
        final exception = ValidationException(
          'Malnutrition risk score must be between 0 and 1',
          field: 'malnutritionRiskScore',
        );
        expect(exception.toString(), contains('malnutritionRiskScore'));
        expect(exception.toString(),
            contains('Malnutrition risk score must be between 0 and 1'));
      });

      test('should have correct message', () {
        final json = Map<String, dynamic>.from(validResultJson)
          ..['malnutrition_risk_score'] = 1.5;
        try {
          AiAssessmentResult.fromJson(json);
          fail('Should have thrown ValidationException');
        } catch (e) {
          expect(e, isA<ValidationException>());
          final exception = e as ValidationException;
          expect(exception.message,
              'Malnutrition risk score must be between 0 and 1');
          expect(exception.field, 'malnutritionRiskScore');
        }
      });
    });
  });
}
