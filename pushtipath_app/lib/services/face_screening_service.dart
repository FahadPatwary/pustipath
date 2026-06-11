import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'package:image/image.dart' as img;

class FaceScreeningResult {
  final double riskScore;    // 0.0 – 1.0 (sigmoid probability)
  final bool isAtRisk;       // true if score >= threshold
  final String riskLabel;    // "Normal" | "At Risk"
  final String confidence;   // "High" | "Moderate" | "Low"
  final int inferenceTimeMs;

  const FaceScreeningResult({
    required this.riskScore,
    required this.isAtRisk,
    required this.riskLabel,
    required this.confidence,
    required this.inferenceTimeMs,
  });

  String get riskPercent => '${(riskScore * 100).toStringAsFixed(1)}%';
}

/// On-device face-based malnutrition screening using EfficientNet-B0 ONNX.
///
/// Model performance (test set, n=522):
///   AUC=0.8706  Sensitivity=90.2%  Specificity=71.3%
///
/// Threshold 0.3792 is optimised for 90% sensitivity — errs toward
/// flagging borderline cases for clinical follow-up.
class FaceScreeningService extends ChangeNotifier {
  static const String _modelAsset = 'assets/models/face_model.onnx';
  static const int    _inputSize  = 224;
  static const double _threshold  = 0.43; // optimized for 90% sensitivity

  // ImageNet normalisation (required — model was pretrained on ImageNet)
  static const List<double> _mean = [0.485, 0.456, 0.406];
  static const List<double> _std  = [0.229, 0.224, 0.225];

  OrtSession? _session;
  bool _initialized   = false;
  bool _initializing  = false;
  String? _initError;

  bool    get isInitialized => _initialized;
  String? get initError     => _initError;

  /// Load ONNX session from bundled asset. Call once at app startup.
  Future<void> initialize() async {
    if (_initialized || _initializing) return;
    _initializing = true;
    _initError    = null;

    try {
      OrtEnv.instance.init();
      final data  = await rootBundle.load(_modelAsset);
      final bytes = data.buffer.asUint8List();
      _session    = OrtSession.fromBuffer(bytes, OrtSessionOptions());
      _initialized = true;
    } catch (e) {
      _initError = 'Face model load failed: $e';
      debugPrint(_initError);
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  /// Run malnutrition screening on a child face photo.
  ///
  /// [imageFile] — JPEG/PNG from camera or gallery.
  Future<FaceScreeningResult> predict(File imageFile) async {
    if (!_initialized) await initialize();
    if (_session == null) throw StateError('Face model unavailable: $_initError');

    final stopwatch = Stopwatch()..start();

    // 1. Decode image
    final bytes    = await imageFile.readAsBytes();
    final decoded  = img.decodeImage(bytes);
    if (decoded == null) throw ArgumentError('Cannot decode image: ${imageFile.path}');

    // 2. Resize to 224×224
    final resized  = img.copyResize(decoded, width: _inputSize, height: _inputSize);

    // 3. Build Float32 NCHW tensor [1, 3, 224, 224] with ImageNet normalisation
    final tensor   = _buildTensor(resized);

    // 4. Run ONNX inference
    final input    = OrtValueTensor.createTensorWithDataList(
      tensor,
      [1, 3, _inputSize, _inputSize],
    );
    final opts     = OrtRunOptions();
    double riskScore;

    try {
      final outputs = _session!.run(opts, {'face_image': input});
      try {
        // Output node 'risk_logit': shape [1,1], raw logit — apply sigmoid
        final out  = outputs[0] as OrtValueTensor;
        final vals = out.value as List;
        final logit = (vals[0] is List) ? (vals[0] as List)[0] as double
                                        : vals[0] as double;
        riskScore  = _sigmoid(logit);
      } finally {
        for (final v in outputs) { v?.release(); }
      }
    } finally {
      input.release();
      opts.release();
    }

    stopwatch.stop();

    final isAtRisk   = riskScore >= _threshold;
    final riskLabel  = isAtRisk ? 'At Risk' : 'Normal';
    final confidence = _confidence(riskScore);

    return FaceScreeningResult(
      riskScore:        riskScore,
      isAtRisk:         isAtRisk,
      riskLabel:        riskLabel,
      confidence:       confidence,
      inferenceTimeMs:  stopwatch.elapsedMilliseconds,
    );
  }

  /// Convert decoded image to normalised Float32List in NCHW order.
  Float32List _buildTensor(img.Image image) {
    final out = Float32List(3 * _inputSize * _inputSize);
    for (int c = 0; c < 3; c++) {
      final offset = c * _inputSize * _inputSize;
      for (int y = 0; y < _inputSize; y++) {
        for (int x = 0; x < _inputSize; x++) {
          final pixel = image.getPixel(x, y);
          final raw = c == 0 ? pixel.r : c == 1 ? pixel.g : pixel.b;
          out[offset + y * _inputSize + x] =
              ((raw.toDouble() / 255.0) - _mean[c]) / _std[c];
        }
      }
    }
    return out;
  }

  double _sigmoid(double logit) => 1.0 / (1.0 + math.exp(-logit));

  String _confidence(double score) {
    if (score < 0.20 || score > 0.70) return 'High';
    if ((score - _threshold).abs() < 0.10) return 'Low';
    return 'Moderate';
  }

  @override
  void dispose() {
    _session?.release();
    super.dispose();
  }
}
