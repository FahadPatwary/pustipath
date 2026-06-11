import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'package:pushtipath_app/models/child.dart';

class MalnutritionScreeningResult {
  final double stuntingProb;
  final double underweightProb;
  final double wastingProb;
  final bool stuntingFlag;
  final bool underweightFlag;
  final bool wastingFlag;
  final String overallRisk; // 'green' | 'yellow' | 'red'
  final double overallScore; // max of the three probabilities
  final int inferenceTimeMs;
  final Map<String, dynamic> breakdown;

  const MalnutritionScreeningResult({
    required this.stuntingProb,
    required this.underweightProb,
    required this.wastingProb,
    required this.stuntingFlag,
    required this.underweightFlag,
    required this.wastingFlag,
    required this.overallRisk,
    required this.overallScore,
    required this.inferenceTimeMs,
    required this.breakdown,
  });
}

/// Loads and runs the three malnutrition ONNX models (stunting, underweight, wasting).
///
/// Models expect 29 float32 features in the exact order documented in modelInfo.md.
/// Unknown values should be passed as NaN — tree models handle missing data internally.
class MalnutritionModelService extends ChangeNotifier {
  // Decision thresholds from modelInfo.md (optimised on Bangladesh DHS-8 2022)
  static const double _stuntingThreshold = 0.46;
  static const double _underweightThreshold = 0.47;
  static const double _wastingThreshold = 0.37;

  OrtSession? _stuntingSession;
  OrtSession? _underweightSession;
  OrtSession? _wastingSession;

  bool _initialized = false;
  bool _initializing = false;
  String? _initError;

  bool get isInitialized => _initialized;
  String? get initError => _initError;

  /// Lazily initialises all three ONNX sessions from bundled assets.
  Future<void> initialize() async {
    if (_initialized || _initializing) return;
    _initializing = true;
    _initError = null;

    try {
      OrtEnv.instance.init();
      _stuntingSession = await _loadSession('assets/models/stunted.onnx');
      _underweightSession = await _loadSession('assets/models/underweight.onnx');
      _wastingSession = await _loadSession('assets/models/wasted.onnx');
      _initialized = true;
    } catch (e) {
      _initError = 'Model load failed: $e';
      debugPrint(_initError);
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<OrtSession> _loadSession(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final bytes = data.buffer.asUint8List();
    return OrtSession.fromBuffer(bytes, OrtSessionOptions());
  }

  /// Screens a child for stunting, underweight, and wasting.
  ///
  /// [muacCm] is the MUAC measurement in centimetres from the scan form.
  Future<MalnutritionScreeningResult> screen({
    required Child child,
    double? muacCm,
  }) async {
    if (!_initialized) await initialize();

    if (_stuntingSession == null ||
        _underweightSession == null ||
        _wastingSession == null) {
      throw StateError('Models unavailable: $_initError');
    }

    final stopwatch = Stopwatch()..start();
    final features = _buildFeatureVector(child, muacCm: muacCm);

    final stuntingProb = _runModel(_stuntingSession!, features);
    final underweightProb = _runModel(_underweightSession!, features);
    final wastingProb = _runModel(_wastingSession!, features);

    stopwatch.stop();

    final stuntingFlag = stuntingProb >= _stuntingThreshold;
    final underweightFlag = underweightProb >= _underweightThreshold;
    final wastingFlag = wastingProb >= _wastingThreshold;

    // Red = any target is "high risk" (prob ≥ threshold × 1.2)
    final highRisk = stuntingProb >= _stuntingThreshold * 1.2 ||
        underweightProb >= _underweightThreshold * 1.2 ||
        wastingProb >= _wastingThreshold * 1.2;
    final anyFlag = stuntingFlag || underweightFlag || wastingFlag;

    final overallRisk = highRisk
        ? 'red'
        : anyFlag
            ? 'yellow'
            : 'green';
    final overallScore = [stuntingProb, underweightProb, wastingProb]
        .reduce((a, b) => a > b ? a : b);

    return MalnutritionScreeningResult(
      stuntingProb: stuntingProb,
      underweightProb: underweightProb,
      wastingProb: wastingProb,
      stuntingFlag: stuntingFlag,
      underweightFlag: underweightFlag,
      wastingFlag: wastingFlag,
      overallRisk: overallRisk,
      overallScore: overallScore,
      inferenceTimeMs: stopwatch.elapsedMilliseconds,
      breakdown: {
        'stunting_prob': stuntingProb,
        'underweight_prob': underweightProb,
        'wasting_prob': wastingProb,
        'stunting_flagged': stuntingFlag,
        'underweight_flagged': underweightFlag,
        'wasting_flagged': wastingFlag,
        'model_version': 'v2_onnx_opset12',
      },
    );
  }

  /// Builds the 29-element float32 feature vector from available app data.
  ///
  /// Feature order matches training exactly (metadata.json / modelInfo.md §4).
  /// NaN is passed for any field not collected — tree models handle gaps via
  /// learned split directions.
  List<double> _buildFeatureVector(Child child, {double? muacCm}) {
    final nan = double.nan;

    final b4 = child.gender == 'male'
        ? 1.0
        : child.gender == 'female'
            ? 2.0
            : nan;
    final hw53 = muacCm != null ? muacCm * 10.0 : nan; // cm → mm
    final v190 = _estimateWealthQuintile(child.monthlyIncomeBDT);

    return [
      nan, //  0: v012  mother age (years)
      nan, //  1: v024  region/province code
      nan, //  2: v025  urban=1 / rural=2
      nan, //  3: v106  mother education level (0–3)
      nan, //  4: v113  drinking water source
      nan, //  5: v116  toilet facility type
      nan, //  6: v133  mother education years
      nan, //  7: v136  household size
      nan, //  8: v137  children under 5 in household
      v190, //  9: v190  wealth quintile (1–5)
      child.birthOrder?.toDouble() ?? nan, // 10: bord birth order
      b4, // 11: b4   child sex (1=male, 2=female)
      nan, // 12: b11  preceding birth interval (months)
      nan, // 13: m4   breastfeeding duration (processed)
      nan, // 14: m14  ANC visits count
      nan, // 15: m18  birth size reported (1–5)
      nan, // 16: h11  diarrhea last 2 weeks
      nan, // 17: h22  fever last 2 weeks
      nan, // 18: h33  vitamin A supplementation
      nan, // 19: h43  deworming last 6 months
      child.ageInMonths.toDouble(), // 20: hw1  child age months (top SHAP feature)
      hw53, // 21: hw53 MUAC in mm (4th SHAP feature)
      nan, // 22: mother_bmi
      nan, // 23: mother_height_cm
      child.birthWeightKg ?? nan, // 24: birth_weight_kg (7th SHAP feature)
      nan, // 25: child_anemic
      nan, // 26: dietary_diversity
      nan, // 27: healthcare_barriers
      0.0, // 28: country_code  Bangladesh = 0
    ];
  }

  /// Maps monthly household income (BDT) to a rough DHS wealth quintile (1–5).
  double _estimateWealthQuintile(int? monthlyIncomeBDT) {
    if (monthlyIncomeBDT == null) return double.nan;
    if (monthlyIncomeBDT < 5000) return 1.0;
    if (monthlyIncomeBDT < 10000) return 2.0;
    if (monthlyIncomeBDT < 20000) return 3.0;
    if (monthlyIncomeBDT < 35000) return 4.0;
    return 5.0;
  }

  /// Runs one ONNX session and returns P(malnourished) for the child.
  ///
  /// ONNX tree classifiers emit two outputs:
  ///   [0] label   — predicted class (int64 tensor)
  ///   [1] probs   — class probabilities (float tensor [1,2] or Seq<Map>)
  double _runModel(OrtSession session, List<double> features) {
    final inputTensor = OrtValueTensor.createTensorWithDataList(
      Float32List.fromList(features),
      [1, 29],
    );
    final runOptions = OrtRunOptions();

    try {
      final outputs = session.run(runOptions, {'X': inputTensor});
      try {
        // probabilities are always at index 1; index 0 is the label
        final probsOutput = outputs.length > 1 ? outputs[1] : outputs[0];

        if (probsOutput is OrtValueTensor) {
          // Float tensor shape [1, 2] → [[P(class 0), P(class 1)]]
          final probs = probsOutput.value as List;
          final row = probs[0] as List;
          return (row[1] as double);
        }

        if (probsOutput is OrtValueSequence) {
          // Sequence of maps → [{0: P(0), 1: P(1)}] for batch_size=1
          final maps = probsOutput.value as List;
          final mapValue = (maps[0] as OrtValueMap).value;
          final p1 = mapValue[1] ?? mapValue[1.0];
          return p1 != null ? (p1 as num).toDouble() : 0.0;
        }

        return 0.0;
      } finally {
        for (final v in outputs) {
          v?.release();
        }
      }
    } finally {
      inputTensor.release();
      runOptions.release();
    }
  }

  @override
  void dispose() {
    _stuntingSession?.release();
    _underweightSession?.release();
    _wastingSession?.release();
    super.dispose();
  }
}
