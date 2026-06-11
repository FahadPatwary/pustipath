import 'package:cloud_firestore/cloud_firestore.dart';

/// Parses a date field that may arrive as a Firestore [Timestamp],
/// a [DateTime], or an ISO-8601 [String]. Returns null when absent.
DateTime? _parseDateOrNull(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.parse(value);
  return null;
}

enum AssessmentMethod { aiVision, chwManual, selfReport }

enum NutritionStatus { normal, moderate, severe }

class AnthropometricMetric {
  final String id;
  final String childId;
  final double weightKg;
  final double? heightCm;
  final double? muacCm;
  final double? headCircumferenceCm;

  // WHO Z-scores (computed server-side or by ML)
  final double? weightForAgeZ;
  final double? heightForAgeZ;
  final double? weightForHeightZ;
  final double? muacZ;

  // WHO classifications
  final NutritionStatus? stuntingStatus;
  final NutritionStatus? wastingStatus;
  final NutritionStatus? underweightStatus;

  // Assessment metadata
  final AssessmentMethod assessmentMethod;
  final double? aiConfidenceScore;
  final bool isVerifiedByChw;
  final DateTime? verifiedAt;
  final String? verifiedBy;

  final String? notes;
  final List<String> photoReferences;
  final DateTime measuredAt;
  final DateTime createdAt;

  const AnthropometricMetric({
    required this.id,
    required this.childId,
    required this.weightKg,
    this.heightCm,
    this.muacCm,
    this.headCircumferenceCm,
    this.weightForAgeZ,
    this.heightForAgeZ,
    this.weightForHeightZ,
    this.muacZ,
    this.stuntingStatus,
    this.wastingStatus,
    this.underweightStatus,
    this.assessmentMethod = AssessmentMethod.aiVision,
    this.aiConfidenceScore,
    this.isVerifiedByChw = false,
    this.verifiedAt,
    this.verifiedBy,
    this.notes,
    this.photoReferences = const [],
    required this.measuredAt,
    required this.createdAt,
  });

  factory AnthropometricMetric.fromJson(Map<String, dynamic> json) =>
      AnthropometricMetric(
        id: json['id'] as String,
        childId: json['child_id'] as String,
        weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0.0,
        heightCm: (json['height_cm'] as num?)?.toDouble(),
        muacCm: (json['muac_cm'] as num?)?.toDouble(),
        headCircumferenceCm:
            (json['head_circumference_cm'] as num?)?.toDouble(),
        weightForAgeZ: (json['weight_for_age_z'] as num?)?.toDouble(),
        heightForAgeZ: (json['height_for_age_z'] as num?)?.toDouble(),
        weightForHeightZ: (json['weight_for_height_z'] as num?)?.toDouble(),
        muacZ: (json['muac_z'] as num?)?.toDouble(),
        stuntingStatus: _parseStatus(json['stunting_status']),
        wastingStatus: _parseStatus(json['wasting_status']),
        underweightStatus: _parseStatus(json['underweight_status']),
        assessmentMethod: _parseMethod(json['assessment_method']),
        aiConfidenceScore:
            (json['ai_confidence_score'] as num?)?.toDouble(),
        isVerifiedByChw: json['is_verified_by_chw'] as bool? ?? false,
        verifiedAt: _parseDateOrNull(json['verified_at']),
        verifiedBy: json['verified_by'] as String?,
        notes: json['notes'] as String?,
        photoReferences:
            (json['photo_references'] as List<dynamic>?)?.cast<String>() ??
                [],
        measuredAt: _parseDateOrNull(json['measured_at']) ?? DateTime.now(),
        createdAt: _parseDateOrNull(json['created_at']) ?? DateTime.now(),
      );

  static NutritionStatus? _parseStatus(dynamic v) => switch (v as String?) {
        'moderate' => NutritionStatus.moderate,
        'severe' => NutritionStatus.severe,
        'normal' => NutritionStatus.normal,
        _ => null,
      };

  static AssessmentMethod _parseMethod(dynamic v) =>
      switch (v as String?) {
        'chw_manual' => AssessmentMethod.chwManual,
        'self_report' => AssessmentMethod.selfReport,
        _ => AssessmentMethod.aiVision,
      };

  Map<String, dynamic> toInsertJson() => {
        'child_id': childId,
        'weight_kg': weightKg,
        'height_cm': heightCm,
        'muac_cm': muacCm,
        'assessment_method': assessmentMethod.name,
        'ai_confidence_score': aiConfidenceScore,
        'notes': notes,
        'measured_at': measuredAt.toIso8601String(),
      }..removeWhere((_, v) => v == null);

  void validate() {}
}
