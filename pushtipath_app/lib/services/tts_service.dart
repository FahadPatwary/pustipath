import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum TtsState { stopped, playing, paused }

class TtsService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  TtsState _state = TtsState.stopped;
  String _currentText = '';
  double _speechRate = 0.45;
  double _pitch = 1.0;
  double _volume = 1.0;

  bool _handlersSet = false;
  bool _ready = false;
  String _language = 'bn-BD';
  String? _initError;

  TtsState get state => _state;
  bool get isPlaying => _state == TtsState.playing;
  bool get isPaused => _state == TtsState.paused;
  double get speechRate => _speechRate;
  double get pitch => _pitch;
  String get currentText => _currentText;
  String? get initError => _initError;

  TtsService() {
    _attachHandlers();
  }

  void _attachHandlers() {
    if (_handlersSet) return;
    _handlersSet = true;
    _tts.setStartHandler(() {
      _state = TtsState.playing;
      notifyListeners();
    });
    _tts.setCompletionHandler(() {
      _state = TtsState.stopped;
      _currentText = '';
      notifyListeners();
    });
    _tts.setCancelHandler(() {
      _state = TtsState.stopped;
      _currentText = '';
      notifyListeners();
    });
    _tts.setPauseHandler(() {
      _state = TtsState.paused;
      notifyListeners();
    });
    _tts.setContinueHandler(() {
      _state = TtsState.playing;
      notifyListeners();
    });
    _tts.setErrorHandler((msg) {
      debugPrint('TTS error: $msg');
      _state = TtsState.stopped;
      notifyListeners();
    });
  }

  /// Ensures the Android TTS engine has actually bound before we call any
  /// language/speak APIs. flutter_tts binds asynchronously, so the first calls
  /// can fail with "not bound to TTS engine" — we retry until an engine list is
  /// returned, then configure language/rate/pitch once.
  Future<bool> _ensureReady() async {
    if (_ready) return true;
    _initError = null;

    try {
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}

    // iOS audio session (no-op on Android).
    try {
      await _tts.setSharedInstance(true);
    } catch (_) {}

    // Poll for the engine to bind. getEngines throws/returns empty until bound.
    // Some MIUI devices are slow to bind, so we retry up to 20 times with 250ms intervals.
    List<dynamic> engines = const [];
    for (var attempt = 0; attempt < 20; attempt++) {
      try {
        final result = await _tts.getEngines;
        if (result is List && result.isNotEmpty) {
          engines = result;
          debugPrint('TTS engine bound on attempt $attempt');
          break;
        }
      } catch (e) {
        debugPrint('TTS getEngines attempt $attempt: $e');
      }
      if (attempt < 19) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    }

    if (engines.isEmpty) {
      _initError =
          'ডিভাইসে টেক্সট-টু-স্পিচ ইঞ্জিন পাওয়া যায়নি। সেটিংস > অ্যাক্সেসিবিলিটি > Text-to-speech output এ গিয়ে Google Speech Services এবং Bengali ভাষা ইনস্টল করুন।';
      debugPrint('TTS: no engines bound after 20 retries (5 seconds)');
      return false;
    }

    // Prefer Google's engine if installed (best Bengali support).
    try {
      final googleEngine = engines
          .map((e) => e.toString())
          .firstWhere((e) => e.contains('google'), orElse: () => '');
      if (googleEngine.isNotEmpty) {
        await _tts.setEngine(googleEngine);
      }
    } catch (e) {
      debugPrint('TTS setEngine: $e');
    }

    // Resolve a Bengali voice with fallbacks; if none, keep default.
    _language = await _resolveLanguage();
    try {
      await _tts.setLanguage(_language);
      await _tts.setSpeechRate(_speechRate);
      await _tts.setVolume(_volume);
      await _tts.setPitch(_pitch);
    } catch (e) {
      debugPrint('TTS configure: $e');
    }

    _ready = true;
    return true;
  }

  Future<String> _resolveLanguage() async {
    const preferred = ['bn-BD', 'bn-IN', 'bn'];
    for (final lang in preferred) {
      try {
        final available = await _tts.isLanguageAvailable(lang);
        if (available == true || available == 1) return lang;
      } catch (_) {}
    }
    return 'bn-BD';
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    final ok = await _ensureReady();
    if (!ok) {
      // Surface the engine-missing state to listeners (UI can show a message).
      notifyListeners();
      return;
    }

    // Stop any current utterance (only if actually speaking, to avoid the
    // "stop failed: not bound" warning before the first speak).
    if (_state != TtsState.stopped) {
      try {
        await _tts.stop();
      } catch (_) {}
    }

    _currentText = text;
    _state = TtsState.playing;
    notifyListeners();

    try {
      await _tts.setLanguage(_language);
    } catch (_) {}

    final result = await _tts.speak(text);
    if (result != 1) {
      debugPrint('TTS speak returned $result (lang=$_language)');
    }
  }

  Future<void> pause() async {
    if (!_ready) return;
    try {
      await _tts.pause();
    } catch (_) {}
  }

  Future<void> resume() async {
    if (_currentText.isNotEmpty) await speak(_currentText);
  }

  Future<void> stop() async {
    if (!_ready) {
      _state = TtsState.stopped;
      _currentText = '';
      notifyListeners();
      return;
    }
    try {
      await _tts.stop();
    } catch (_) {}
    _state = TtsState.stopped;
    _currentText = '';
    notifyListeners();
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.1, 1.0);
    if (_ready) await _tts.setSpeechRate(_speechRate);
    notifyListeners();
  }

  Future<void> setPitch(double pitch) async {
    _pitch = pitch.clamp(0.5, 2.0);
    if (_ready) await _tts.setPitch(_pitch);
    notifyListeners();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
