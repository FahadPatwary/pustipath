import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/core/firebase/doc_utils.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';
import 'package:pushtipath_app/models/anthropometric_metric.dart';

/// Persists AI scan results to Firestore under the child document:
///  - `children/{childId}/metrics/{id}`  (anthropometry)
///  - `children/{childId}/scans/{id}`    (AI assessment)
/// matching the project's security rules.
class ScanService extends ChangeNotifier {
  List<AiAssessmentResult> _results = [];
  AnthropometricMetric? _latestMetric;
  bool _isLoading = false;
  String? _error;

  List<AiAssessmentResult> get results => List.unmodifiable(_results);
  AnthropometricMetric? get latestMetric => _latestMetric;
  bool get isLoading => _isLoading;
  String? get error => _error;

  CollectionReference<Map<String, dynamic>> _metricsRef(String childId) =>
      db.collection('children').doc(childId).collection('metrics');

  CollectionReference<Map<String, dynamic>> _scansRef(String childId) =>
      db.collection('children').doc(childId).collection('scans');

  // Save AI assessment + anthropometric metrics after a scan
  Future<AiAssessmentResult?> saveScanResult({
    required String childId,
    required String facePhotoUrl,
    String? armPhotoUrl,
    required double riskScore,
    required RiskClass predictedClass,
    String? faceHeatmapUrl,
    String? armHeatmapUrl,
    Map<String, dynamic>? featureImportance,
    String? modelVersion,
    int? inferenceTimeMs,
    // Anthropometric fields
    required double weightKg,
    double? heightCm,
    double? muacCm,
    double? weightForAgeZ,
    double? heightForAgeZ,
    double? weightForHeightZ,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      // 1. Insert anthropometric metric (same subcollection as manual entries).
      final metricRef = await _metricsRef(childId).add({
        'weight_kg': weightKg,
        if (heightCm != null) 'height_cm': heightCm,
        if (muacCm != null) 'muac_cm': muacCm,
        if (weightForAgeZ != null) 'weight_for_age_z': weightForAgeZ,
        if (heightForAgeZ != null) 'height_for_age_z': heightForAgeZ,
        if (weightForHeightZ != null) 'weight_for_height_z': weightForHeightZ,
        'assessment_method': 'ai_vision',
        'ai_confidence_score': riskScore,
        'measured_at': FieldValue.serverTimestamp(),
        'created_at': FieldValue.serverTimestamp(),
      });
      final metricSnap = await metricRef.get();
      _latestMetric = AnthropometricMetric.fromJson(
          {...docToJson(metricSnap), 'child_id': childId});

      // 2. Insert AI assessment result.
      final scanRef = await _scansRef(childId).add({
        'child_id': childId,
        'metric_id': metricRef.id,
        'face_photo_url': facePhotoUrl,
        if (armPhotoUrl != null) 'arm_photo_url': armPhotoUrl,
        'malnutrition_risk_score': riskScore,
        'predicted_class': predictedClass.name,
        if (faceHeatmapUrl != null) 'face_heatmap_url': faceHeatmapUrl,
        if (armHeatmapUrl != null) 'arm_heatmap_url': armHeatmapUrl,
        if (featureImportance != null) 'feature_importance': featureImportance,
        if (modelVersion != null) 'model_version': modelVersion,
        if (inferenceTimeMs != null) 'inference_time_ms': inferenceTimeMs,
        'created_at': FieldValue.serverTimestamp(),
      });
      final scanSnap = await scanRef.get();
      final result = AiAssessmentResult.fromJson(
          {...docToJson(scanSnap), 'child_id': childId});
      _results.insert(0, result);
      notifyListeners();
      return result;
    } catch (e) {
      _error = 'Failed to save scan: $e';
      debugPrint(_error);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch scan history for a child
  Future<void> fetchScanHistory(String childId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final snap = await _scansRef(childId).get();
      _results = snap.docs
          .map((d) =>
              AiAssessmentResult.fromJson({...docToJson(d), 'child_id': childId}))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = 'Failed to load scan history: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CHW override: correct an AI prediction
  Future<void> applyChwOverride({
    required String childId,
    required String assessmentId,
    required RiskClass overrideStatus,
    required String reason,
  }) async {
    try {
      await _scansRef(childId).doc(assessmentId).update({
        'chw_override': true,
        'chw_override_status': overrideStatus.name,
        'chw_override_reason': reason,
      });
    } catch (e) {
      debugPrint('chwOverride error: $e');
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
