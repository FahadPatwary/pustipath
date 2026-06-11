enum RiskClass { green, yellow, red }

class AiAssessmentResult {
  final String id;
  final String childId;
  final String? metricId;

  // Input images (Supabase Storage URLs)
  final String facePhotoUrl;
  final String? armPhotoUrl;

  // AI predictions
  final double malnutritionRiskScore; // 0.0–1.0
  final RiskClass predictedClass;

  // Explainable AI (Grad-CAM)
  final String? faceHeatmapUrl;
  final String? armHeatmapUrl;
  final Map<String, dynamic>? featureImportance;

  // Model metadata
  final String? modelVersion;
  final int? inferenceTimeMs;
  final Map<String, dynamic>? deviceInfo;

  // CHW override
  final bool chwOverride;
  final RiskClass? chwOverrideStatus;
  final String? chwOverrideReason;

  final DateTime createdAt;

  const AiAssessmentResult({
    required this.id,
    required this.childId,
    this.metricId,
    required this.facePhotoUrl,
    this.armPhotoUrl,
    required this.malnutritionRiskScore,
    required this.predictedClass,
    this.faceHeatmapUrl,
    this.armHeatmapUrl,
    this.featureImportance,
    this.modelVersion,
    this.inferenceTimeMs,
    this.deviceInfo,
    this.chwOverride = false,
    this.chwOverrideStatus,
    this.chwOverrideReason,
    required this.createdAt,
  });

  factory AiAssessmentResult.fromJson(Map<String, dynamic> json) =>
      AiAssessmentResult(
        id: json['id'] as String,
        childId: json['child_id'] as String,
        metricId: json['metric_id'] as String?,
        facePhotoUrl: json['face_photo_url'] as String,
        armPhotoUrl: json['arm_photo_url'] as String?,
        malnutritionRiskScore:
            (json['malnutrition_risk_score'] as num).toDouble(),
        predictedClass: _parseClass(json['predicted_class']),
        faceHeatmapUrl: json['face_heatmap_url'] as String?,
        armHeatmapUrl: json['arm_heatmap_url'] as String?,
        featureImportance:
            json['feature_importance'] as Map<String, dynamic>?,
        modelVersion: json['model_version'] as String?,
        inferenceTimeMs: json['inference_time_ms'] as int?,
        deviceInfo: json['device_info'] as Map<String, dynamic>?,
        chwOverride: json['chw_override'] as bool? ?? false,
        chwOverrideStatus: json['chw_override_status'] != null
            ? _parseClass(json['chw_override_status'])
            : null,
        chwOverrideReason: json['chw_override_reason'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  static RiskClass _parseClass(dynamic v) => switch (v as String?) {
        'yellow' => RiskClass.yellow,
        'red' => RiskClass.red,
        _ => RiskClass.green,
      };

  String get riskRoute => switch (predictedClass) {
        RiskClass.yellow => '/result_moderate',
        RiskClass.red => '/result_severe',
        RiskClass.green => '/result_normal',
      };

  Map<String, dynamic> toInsertJson() => {
        'child_id': childId,
        'metric_id': metricId,
        'face_photo_url': facePhotoUrl,
        'arm_photo_url': armPhotoUrl,
        'malnutrition_risk_score': malnutritionRiskScore,
        'predicted_class': predictedClass.name,
        'face_heatmap_url': faceHeatmapUrl,
        'arm_heatmap_url': armHeatmapUrl,
        'feature_importance': featureImportance,
        'model_version': modelVersion,
        'inference_time_ms': inferenceTimeMs,
        'device_info': deviceInfo,
      }..removeWhere((_, v) => v == null);

  void validate() {}
}
