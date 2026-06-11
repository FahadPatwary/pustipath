import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/services/child_service.dart';
import 'package:pushtipath_app/services/face_screening_service.dart';
import 'package:pushtipath_app/services/malnutrition_model_service.dart';

// ─── WHO reference weight medians (kg) at key ages ────────────────────────
// Source: WHO Child Growth Standards 2006 (boys / girls median weights)
const _boyMedians = <int, double>{
  0: 3.3, 3: 6.4, 6: 7.9, 9: 9.2, 12: 9.7,
  18: 10.9, 24: 12.2, 36: 14.3, 48: 16.3, 60: 18.3,
};
const _girlMedians = <int, double>{
  0: 3.2, 3: 5.8, 6: 7.3, 9: 8.5, 12: 8.9,
  18: 10.2, 24: 11.5, 36: 13.9, 48: 15.8, 60: 17.8,
};

/// Interpolated WHO median weight for age.
double _refWeight(int ageMonths, bool isMale) {
  final table = isMale ? _boyMedians : _girlMedians;
  final ages = table.keys.toList()..sort();
  if (ageMonths <= ages.first) return table[ages.first]!;
  if (ageMonths >= ages.last) return table[ages.last]!;
  for (int i = 0; i < ages.length - 1; i++) {
    if (ageMonths >= ages[i] && ageMonths < ages[i + 1]) {
      final t = (ageMonths - ages[i]) / (ages[i + 1] - ages[i]);
      return table[ages[i]]! + t * (table[ages[i + 1]]! - table[ages[i]]!);
    }
  }
  return 10.0;
}

/// Approximate WAZ standard deviation by age band.
double _wazSD(int ageMonths) {
  if (ageMonths <= 12) return 1.0;
  if (ageMonths <= 24) return 1.2;
  return 1.7;
}

// ─── Clinical assessment result ───────────────────────────────────────────
class _ClinicalResult {
  final String risk; // 'green' | 'yellow' | 'red'
  final double score; // probability-like 0–1
  final String? muacCategory; // 'normal' | 'mam' | 'sam'
  final double? waz; // weight-for-age Z-score

  const _ClinicalResult({
    required this.risk,
    required this.score,
    this.muacCategory,
    this.waz,
  });
}

// ─── Screen ───────────────────────────────────────────────────────────────
class AiProcessingScreen extends StatefulWidget {
  const AiProcessingScreen({super.key});

  @override
  State<AiProcessingScreen> createState() => _AiProcessingScreenState();
}

class _AiProcessingScreenState extends State<AiProcessingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  Map<String, dynamic> _args = {};
  bool _argsLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      _args = (ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?) ??
          {};
      _runInference();
    }
  }

  // ── Step 1: WHO clinical assessment (always runs, never fails) ────────
  _ClinicalResult _assessClinically({
    required double? muacCm,
    required double? weightKg,
    required Child? child,
  }) {
    // MUAC is the primary, most direct indicator of acute malnutrition
    if (muacCm != null) {
      if (muacCm < 11.5) {
        return _ClinicalResult(
          risk: 'red',
          score: 0.88 - (muacCm / 11.5) * 0.18, // e.g. 10 cm → ~0.72
          muacCategory: 'sam',
        );
      }
      if (muacCm < 12.5) {
        return _ClinicalResult(
          risk: 'yellow',
          score: 0.52 + (12.5 - muacCm) * 0.12,
          muacCategory: 'mam',
        );
      }
      // MUAC normal — still check weight-for-age if available
      if (weightKg != null && child != null) {
        final waz = _computeWAZ(weightKg, child.ageInMonths, child.gender);
        if (waz != null) {
          if (waz < -3.0) {
            return _ClinicalResult(
                risk: 'red', score: 0.80, muacCategory: 'normal', waz: waz);
          }
          if (waz < -2.0) {
            return _ClinicalResult(
                risk: 'yellow', score: 0.55, muacCategory: 'normal', waz: waz);
          }
        }
      }
      return _ClinicalResult(
        risk: 'green',
        score: 0.10 + (muacCm - 12.5).clamp(0, 5) * 0.02,
        muacCategory: 'normal',
      );
    }

    // No MUAC — fall back to weight-for-age
    if (weightKg != null && child != null) {
      final waz = _computeWAZ(weightKg, child.ageInMonths, child.gender);
      if (waz != null) {
        if (waz < -3.0) {
          return _ClinicalResult(risk: 'red', score: 0.78, waz: waz);
        }
        if (waz < -2.0) {
          return _ClinicalResult(risk: 'yellow', score: 0.52, waz: waz);
        }
        return _ClinicalResult(risk: 'green', score: 0.18, waz: waz);
      }
    }

    // Insufficient data — return neutral green with low score
    return const _ClinicalResult(risk: 'green', score: 0.20);
  }

  /// Computes an approximate weight-for-age Z-score using WHO medians.
  double? _computeWAZ(double weightKg, int ageMonths, String? gender) {
    if (ageMonths < 0 || ageMonths > 60) return null;
    final isMale = gender != 'female';
    final median = _refWeight(ageMonths, isMale);
    final sd = _wazSD(ageMonths);
    return (weightKg - median) / sd;
  }

  // ── Multimodal late fusion (per AI Model Report v2.0) ─────────────────────
  // final = 0.65 × tabular + 0.35 × face ; thresholds red ≥ 0.62, yellow ≥ 0.40.
  // Clinical MUAC/weight assessment can only ESCALATE the result, never
  // downgrade — a clinically severe child is never marked normal by the model.
  static const double _tabularWeight = 0.65;
  static const double _faceWeight = 0.35;
  static const double _redThreshold = 0.62;
  static const double _yellowThreshold = 0.40;

  Future<void> _runInference() async {
    final childId = _args['child_id'] as String?;
    final muacCm = _args['muac_cm'] as double?;
    final weightKg = _args['weight_kg'] as double?;
    final facePath = _args['face_image_path'] as String?;

    Child? child;
    if (childId != null) {
      child = context
          .read<ChildService>()
          .children
          .where((c) => c.id == childId)
          .firstOrNull;
    }

    // 1. Clinical assessment from measurements (always available).
    final clinical =
        _assessClinically(muacCm: muacCm, weightKg: weightKg, child: child);

    // 2. Tabular model (3× ONNX). Falls back to the clinical score on failure.
    double tabularScore = clinical.score;
    Map<String, dynamic> tabularBreakdown = {};
    int tabularMs = 0;
    if (child != null) {
      try {
        final onnx = await context
            .read<MalnutritionModelService>()
            .screen(child: child, muacCm: muacCm);
        tabularScore = onnx.overallScore;
        tabularBreakdown = onnx.breakdown;
        tabularMs = onnx.inferenceTimeMs;
      } catch (e) {
        debugPrint('Tabular ONNX error (using clinical score): $e');
      }
    }

    // 3. Face model (EfficientNet-B0). Optional — only if a photo was captured.
    double? faceScore;
    int faceMs = 0;
    if (facePath != null && facePath.isNotEmpty) {
      try {
        final face =
            await context.read<FaceScreeningService>().predict(File(facePath));
        faceScore = face.riskScore;
        faceMs = face.inferenceTimeMs;
      } catch (e) {
        debugPrint('Face ONNX error (tabular-only fusion): $e');
      }
    }

    // 4. Late fusion (weighted average) — or tabular-only if no face score.
    final double fusedScore = faceScore != null
        ? (_tabularWeight * tabularScore + _faceWeight * faceScore)
        : tabularScore;

    final String modelRisk = fusedScore >= _redThreshold
        ? 'red'
        : fusedScore >= _yellowThreshold
            ? 'yellow'
            : 'green';

    // 5. Clinical override — escalate only (never downgrade).
    final String finalRisk = _severest(modelRisk, clinical.risk);
    final double finalScore =
        finalRisk == clinical.risk && _rank(clinical.risk) > _rank(modelRisk)
            ? (clinical.score > fusedScore ? clinical.score : fusedScore)
            : fusedScore;

    final extras = <String, dynamic>{
      if (muacCm != null) 'muac_cm': muacCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (facePath != null) 'face_image_path': facePath,
      if (clinical.waz != null)
        'waz': double.parse(clinical.waz!.toStringAsFixed(2)),
      if (clinical.muacCategory != null) 'muac_category': clinical.muacCategory,
      'clinical_risk': clinical.risk,
      'tabular_score': double.parse(tabularScore.toStringAsFixed(3)),
      if (faceScore != null)
        'face_score': double.parse(faceScore.toStringAsFixed(3)),
      'fused_score': double.parse(fusedScore.toStringAsFixed(3)),
      'inference_time_ms': tabularMs + faceMs,
      'model_version': faceScore != null ? '2.0-fusion-65-35' : '2.0-tabular',
      ...tabularBreakdown,
    };

    _navigateTo(finalRisk, finalScore, extras);
  }

  int _rank(String r) => r == 'red'
      ? 2
      : r == 'yellow'
          ? 1
          : 0;

  /// Returns the more severe of two risk strings.
  String _severest(String a, String b) => _rank(a) >= _rank(b) ? a : b;

  void _navigateTo(
      String risk, double confidence, Map<String, dynamic> extras) {
    if (!mounted) return;
    final route = switch (risk) {
      'yellow' || 'moderate' => '/result_moderate',
      'red' || 'severe' => '/result_severe',
      _ => '/result_normal',
    };
    Navigator.pushReplacementNamed(
      context,
      route,
      arguments: Map<String, dynamic>.from(_args)
        ..['result'] = risk
        ..['confidence'] = confidence
        ..addAll(extras),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0D3B2E),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _anim,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: const Color(0xFF00A651), width: 4),
                    gradient: RadialGradient(colors: [
                      const Color(0xFF00A651).withValues(alpha: 0.2),
                      Colors.transparent,
                    ]),
                  ),
                  child: const Icon(Icons.radar,
                      color: Color(0xFF00A651), size: 60),
                ),
              ),
              const SizedBox(height: 48),
              Text(
                l.processing,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                l.loading,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 16),
              ),
              const SizedBox(height: 48),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  color: const Color(0xFF00A651),
                  minHeight: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
