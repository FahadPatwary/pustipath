import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class OfflineCacheService extends ChangeNotifier {
  static const _modulesBox = 'academy_modules';
  static const _progressBox = 'user_progress';
  static const _healthBox = 'health_data';
  static const _quizBox = 'quiz_data';
  static const _pendingBox = 'pending_writes';

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  static Future<void> initHive() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_modulesBox);
    await Hive.openBox<String>(_progressBox);
    await Hive.openBox<String>(_healthBox);
    await Hive.openBox<String>(_quizBox);
    await Hive.openBox<String>(_pendingBox);
  }

  OfflineCacheService() {
    _watchConnectivity();
  }

  void _watchConnectivity() {
    Connectivity().onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = results.any((r) => r != ConnectivityResult.none);
      if (_isOnline != wasOnline) notifyListeners();
    });
    _checkNow();
  }

  Future<void> _checkNow() async {
    final results = await Connectivity().checkConnectivity();
    _isOnline = results.any((r) => r != ConnectivityResult.none);
    notifyListeners();
  }

  // ── Academy modules ────────────────────────────────────────────────────────

  Future<void> cacheModules(List<Map<String, dynamic>> modules) async {
    final box = Hive.box<String>(_modulesBox);
    await box.put('all', jsonEncode(modules));
  }

  List<Map<String, dynamic>>? getCachedModules() {
    final box = Hive.box<String>(_modulesBox);
    final raw = box.get('all');
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('getCachedModules parse error: $e');
      return null;
    }
  }

  // ── Quiz questions ─────────────────────────────────────────────────────────

  Future<void> cacheQuiz(String moduleId, List<Map<String, dynamic>> questions) async {
    final box = Hive.box<String>(_quizBox);
    await box.put(moduleId, jsonEncode(questions));
  }

  List<Map<String, dynamic>>? getCachedQuiz(String moduleId) {
    final box = Hive.box<String>(_quizBox);
    final raw = box.get(moduleId);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('getCachedQuiz parse error: $e');
      return null;
    }
  }

  // ── User progress ──────────────────────────────────────────────────────────

  Future<void> cacheProgress(String userId, Map<String, dynamic> progress) async {
    final box = Hive.box<String>(_progressBox);
    await box.put(userId, jsonEncode(progress));
  }

  Map<String, dynamic>? getCachedProgress(String userId) {
    final box = Hive.box<String>(_progressBox);
    final raw = box.get(userId);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('getCachedProgress parse error: $e');
      return null;
    }
  }

  // ── Health data (growth metrics, last known values) ────────────────────────

  Future<void> cacheHealthData(String childId, Map<String, dynamic> data) async {
    final box = Hive.box<String>(_healthBox);
    await box.put(childId, jsonEncode(data));
  }

  Map<String, dynamic>? getCachedHealthData(String childId) {
    final box = Hive.box<String>(_healthBox);
    final raw = box.get(childId);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('getCachedHealthData parse error: $e');
      return null;
    }
  }

  // ── Pending metric writes (survive network failures / app restarts) ──────────

  Future<void> enqueuePendingMetric(Map<String, dynamic> data) async {
    final box = Hive.box<String>(_pendingBox);
    final existing = _getPendingRaw(box);
    existing.add(data);
    await box.put('metrics', jsonEncode(existing));
  }

  List<Map<String, dynamic>> getPendingMetrics() {
    final box = Hive.box<String>(_pendingBox);
    return _getPendingRaw(box);
  }

  Future<void> removePendingMetric(String localId) async {
    final box = Hive.box<String>(_pendingBox);
    final list = _getPendingRaw(box);
    list.removeWhere((m) => m['local_id'] == localId);
    await box.put('metrics', jsonEncode(list));
  }

  Future<void> clearPendingMetrics() async {
    final box = Hive.box<String>(_pendingBox);
    await box.delete('metrics');
  }

  List<Map<String, dynamic>> _getPendingRaw(Box<String> box) {
    final raw = box.get('metrics');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('getPendingMetrics parse error: $e');
      return [];
    }
  }

  Future<void> clearAll() async {
    await Hive.box<String>(_modulesBox).clear();
    await Hive.box<String>(_progressBox).clear();
    await Hive.box<String>(_healthBox).clear();
    await Hive.box<String>(_quizBox).clear();
    await Hive.box<String>(_pendingBox).clear();
  }
}
