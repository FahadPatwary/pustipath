class NutritionAggregate {
  final String id;
  final DateTime reportDate;
  final String? district;
  final String? upazila;
  final int? totalChildrenScreened;
  final int? totalMothersRegistered;
  final Map<String, dynamic>? malnutritionDistribution;
  final double? stuntingRate;
  final double? wastingRate;
  final double? aiAccuracyRate;
  final double? avgDetectionToInterventionHours;
  final Map<String, dynamic>? superMomAcademyEngagement;
  final DateTime createdAt;

  const NutritionAggregate({
    required this.id,
    required this.reportDate,
    this.district,
    this.upazila,
    this.totalChildrenScreened,
    this.totalMothersRegistered,
    this.malnutritionDistribution,
    this.stuntingRate,
    this.wastingRate,
    this.aiAccuracyRate,
    this.avgDetectionToInterventionHours,
    this.superMomAcademyEngagement,
    required this.createdAt,
  });

  int get greenCount =>
      (malnutritionDistribution?['green'] as int?) ?? 0;
  int get yellowCount =>
      (malnutritionDistribution?['yellow'] as int?) ?? 0;
  int get redCount =>
      (malnutritionDistribution?['red'] as int?) ?? 0;

  factory NutritionAggregate.fromJson(Map<String, dynamic> json) =>
      NutritionAggregate(
        id: json['id'] as String,
        reportDate: DateTime.parse(json['report_date'] as String),
        district: json['district'] as String?,
        upazila: json['upazila'] as String?,
        totalChildrenScreened: json['total_children_screened'] as int?,
        totalMothersRegistered: json['total_mothers_registered'] as int?,
        malnutritionDistribution:
            json['malnutrition_distribution'] as Map<String, dynamic>?,
        stuntingRate: (json['stunting_rate'] as num?)?.toDouble(),
        wastingRate: (json['wasting_rate'] as num?)?.toDouble(),
        aiAccuracyRate: (json['ai_accuracy_rate'] as num?)?.toDouble(),
        avgDetectionToInterventionHours:
            (json['avg_detection_to_intervention_hours'] as num?)?.toDouble(),
        superMomAcademyEngagement:
            json['super_mom_academy_engagement'] as Map<String, dynamic>?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
