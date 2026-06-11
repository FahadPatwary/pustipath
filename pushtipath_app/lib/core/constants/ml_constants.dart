/// ML model constants derived from Bangladesh DHS-8 2022 calibration.
/// Thresholds were optimised on the validation split — do not adjust
/// without re-running the full evaluation pipeline.
class MlConstants {
  MlConstants._();

  // Decision thresholds (probability ≥ threshold → flagged)
  static const double stuntingThreshold = 0.46;
  static const double underweightThreshold = 0.47;
  static const double wastingThreshold = 0.37;

  // Multiplier applied to each threshold to determine "high risk" (red).
  // A child whose probability ≥ threshold × highRiskMultiplier is red;
  // ≥ threshold alone is yellow.
  static const double highRiskMultiplier = 1.2;

  // Number of float32 features expected by each ONNX model.
  static const int featureVectorSize = 29;

  // ONNX input tensor shape: [batch=1, features=featureVectorSize]
  static const List<int> inputShape = [1, featureVectorSize];
}
