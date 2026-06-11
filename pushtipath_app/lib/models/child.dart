import 'package:cloud_firestore/cloud_firestore.dart';

/// Parses a date field that may arrive as a Firestore [Timestamp],
/// a [DateTime], or an ISO-8601 [String]. Falls back to now() on null/unknown.
DateTime _parseDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.parse(value);
  return DateTime.now();
}

/// Nullable variant of [_parseDate] — returns null when the field is absent.
DateTime? _parseDateOrNull(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.parse(value);
  return null;
}

class Child {
  final String id;
  final String motherId;
  final String name;
  final DateTime dateOfBirth;
  final String? gender; // 'male' | 'female' | 'other'
  final double? birthWeightKg;
  final int? birthOrder;
  final bool isPremature;
  final List<String> congenitalDiseases;
  final List<String> allergies;
  final Map<String, dynamic>? vaccinationStatus;
  final String? currentRiskStatus; // 'green' | 'yellow' | 'red'
  final DateTime? lastAssessmentDate;
  final bool isUnderTreatment;
  final String? fatherName;
  final String? fatherEducation;
  final String? motherEducation;
  final int? monthlyIncomeBDT;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  const Child({
    required this.id,
    required this.motherId,
    required this.name,
    required this.dateOfBirth,
    this.gender,
    this.birthWeightKg,
    this.birthOrder,
    this.isPremature = false,
    this.congenitalDiseases = const [],
    this.allergies = const [],
    this.vaccinationStatus,
    this.currentRiskStatus,
    this.lastAssessmentDate,
    this.isUnderTreatment = false,
    this.fatherName,
    this.fatherEducation,
    this.motherEducation,
    this.monthlyIncomeBDT,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  int get ageInMonths {
    final now = DateTime.now();
    return (now.year - dateOfBirth.year) * 12 +
        (now.month - dateOfBirth.month);
  }

  String get ageDisplay {
    final months = ageInMonths;
    if (months < 12) return '${months}m';
    final years = months ~/ 12;
    final rem = months % 12;
    return rem == 0 ? '${years}y' : '${years}y ${rem}m';
  }

  factory Child.fromJson(Map<String, dynamic> json) => Child(
        id: json['id'] as String,
        motherId: json['mother_id'] as String,
        name: json['name'] as String,
        dateOfBirth: _parseDate(json['date_of_birth']),
        gender: json['gender'] as String?,
        birthWeightKg: (json['birth_weight_kg'] as num?)?.toDouble(),
        birthOrder: json['birth_order'] as int?,
        isPremature: json['is_premature'] as bool? ?? false,
        congenitalDiseases:
            (json['congenital_diseases'] as List<dynamic>?)?.cast<String>() ??
                [],
        allergies:
            (json['allergies'] as List<dynamic>?)?.cast<String>() ?? [],
        vaccinationStatus:
            json['vaccination_status'] as Map<String, dynamic>?,
        currentRiskStatus: json['current_risk_status'] as String?,
        lastAssessmentDate: _parseDateOrNull(json['last_assessment_date']),
        isUnderTreatment: json['is_under_treatment'] as bool? ?? false,
        fatherName: json['father_name'] as String?,
        fatherEducation: json['father_education'] as String?,
        motherEducation: json['mother_education'] as String?,
        monthlyIncomeBDT: json['monthly_income_bdt'] as int?,
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toInsertJson() => {
        'mother_id': motherId,
        'name': name,
        'date_of_birth': dateOfBirth.toIso8601String().split('T').first,
        'gender': gender,
        'birth_weight_kg': birthWeightKg,
        'birth_order': birthOrder,
        'is_premature': isPremature,
        'is_under_treatment': isUnderTreatment,
        'father_name': fatherName,
        'father_education': fatherEducation,
        'mother_education': motherEducation,
        'monthly_income_bdt': monthlyIncomeBDT,
      }..removeWhere((_, v) => v == null);

  Child copyWith({
    String? currentRiskStatus,
    DateTime? lastAssessmentDate,
    bool? isUnderTreatment,
  }) =>
      Child(
        id: id,
        motherId: motherId,
        name: name,
        dateOfBirth: dateOfBirth,
        gender: gender,
        birthWeightKg: birthWeightKg,
        birthOrder: birthOrder,
        isPremature: isPremature,
        congenitalDiseases: congenitalDiseases,
        allergies: allergies,
        vaccinationStatus: vaccinationStatus,
        currentRiskStatus: currentRiskStatus ?? this.currentRiskStatus,
        lastAssessmentDate: lastAssessmentDate ?? this.lastAssessmentDate,
        isUnderTreatment: isUnderTreatment ?? this.isUnderTreatment,
        fatherName: fatherName,
        fatherEducation: fatherEducation,
        motherEducation: motherEducation,
        monthlyIncomeBDT: monthlyIncomeBDT,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        isActive: isActive,
      );

  void validate() {}
}
