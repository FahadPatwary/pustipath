import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/models/anthropometric_metric.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/offline_cache_service.dart';

class ChildService extends ChangeNotifier {
  final OfflineCacheService? _cache;

  List<Child> _children = [];
  final Map<String, List<AnthropometricMetric>> _metrics = {};
  bool _isLoading = false;
  String? _error;

  ChildService({OfflineCacheService? cache}) : _cache = cache {
    // Flush any queued writes as soon as connectivity is restored.
    _cache?.addListener(_onConnectivityChange);
  }

  void _onConnectivityChange() {
    if (_cache?.isOnline == true) _flushPendingMetrics();
  }

  @override
  void dispose() {
    _cache?.removeListener(_onConnectivityChange);
    super.dispose();
  }

  List<Child> get children => List.unmodifiable(_children);
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<AnthropometricMetric> metricsFor(String childId) =>
      List.unmodifiable(_metrics[childId] ?? []);

  CollectionReference<Map<String, dynamic>> get _childrenRef =>
      db.collection('children');

  CollectionReference<Map<String, dynamic>> _metricsRef(String childId) =>
      _childrenRef.doc(childId).collection('metrics');

  // Fetch all children for the authenticated mother
  Future<void> fetchChildren(String motherId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Try to load from cache first for immediate UI
    final cached = _cache?.getCachedHealthData('children_$motherId');
    if (cached != null) {
      try {
        final list = cached['data'] as List;
        _children =
            list.map((r) => Child.fromJson(Map<String, dynamic>.from(r as Map))).toList();
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing cached children: $e');
      }
    }

    try {
      // Query by mother_id only (single-field index) and filter/sort in memory
      // to avoid requiring a Firestore composite index.
      final snapshot =
          await _childrenRef.where('mother_id', isEqualTo: motherId).get();

      final rows = snapshot.docs
          .map((doc) => {...doc.data(), 'id': doc.id})
          .where((m) => m['is_active'] != false)
          .toList();

      _children = rows.map((r) => Child.fromJson(r)).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      // Cache a JSON-safe representation for offline use.
      _cache?.cacheHealthData('children_$motherId',
          {'data': _children.map(_childToJson).toList()});
    } catch (e) {
      _error = 'Failed to load children: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch children based on user role.
  /// - Mother/Guardian: only their own children
  /// - CHW: all active children in their area
  /// - Volunteer: only assigned children
  Future<void> fetchChildrenByRole(User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final cacheKey = 'children_${user.id}_${user.role}';
    final cached = _cache?.getCachedHealthData(cacheKey);
    if (cached != null) {
      try {
        final list = cached['data'] as List;
        _children = list
            .map((r) => Child.fromJson(Map<String, dynamic>.from(r as Map)))
            .toList();
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing cached children: $e');
      }
    }

    try {
      List<Child> children = [];

      if (user.role == UserRole.guardian) {
        // Mother: fetch only her own children
        final snapshot =
            await _childrenRef.where('mother_id', isEqualTo: user.id).get();
        final rows = snapshot.docs
            .map((doc) => {...doc.data(), 'id': doc.id})
            .where((m) => m['is_active'] != false)
            .toList();
        children = rows.map((r) => Child.fromJson(r)).toList();
      } else if (user.role == UserRole.chw) {
        // CHW: fetch all active children (they can filter by area in UI if needed)
        final snapshot = await _childrenRef.where('is_active', isEqualTo: true).get();
        final rows = snapshot.docs
            .map((doc) => {...doc.data(), 'id': doc.id})
            .toList();
        children = rows.map((r) => Child.fromJson(r)).toList();
      } else if (user.role == UserRole.volunteer) {
        // Volunteer: fetch only assigned children
        final assignedIds = user.assignedChildrenIds ?? [];
        if (assignedIds.isNotEmpty) {
          // Firestore doesn't support IN queries with large lists, so batch if needed
          final snapshot = await _childrenRef
              .where(FieldPath.documentId, whereIn: assignedIds.take(10).toList())
              .where('is_active', isEqualTo: true)
              .get();
          final rows = snapshot.docs
              .map((doc) => {...doc.data(), 'id': doc.id})
              .toList();
          children = rows.map((r) => Child.fromJson(r)).toList();
        }
      }

      _children = children..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      // Cache the results
      _cache?.cacheHealthData(cacheKey, {'data': _children.map(_childToJson).toList()});
    } catch (e) {
      _error = 'Failed to load children: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new child profile
  Future<Child?> addChild({
    required String motherId,
    required String name,
    required DateTime dateOfBirth,
    String? gender,
    double? birthWeightKg,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = <String, dynamic>{
        'mother_id': motherId,
        'name': name,
        'date_of_birth': Timestamp.fromDate(dateOfBirth),
        'is_active': true,
        'is_under_treatment': false,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        if (gender != null) 'gender': gender,
        if (birthWeightKg != null) 'birth_weight_kg': birthWeightKg,
      };

      final docRef = await _childrenRef.add(data);
      final snap = await docRef.get();
      final child = Child.fromJson({...snap.data()!, 'id': docRef.id});
      _children.add(child);
      notifyListeners();
      return child;
    } catch (e) {
      _error = 'Failed to add child: $e';
      debugPrint(_error);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update an existing child profile
  Future<bool> updateChild(Child child) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _childrenRef.doc(child.id).update({
        'name': child.name,
        'date_of_birth': Timestamp.fromDate(child.dateOfBirth),
        'gender': child.gender,
        'birth_weight_kg': child.birthWeightKg,
        'father_name': child.fatherName,
        'is_under_treatment': child.isUnderTreatment,
        'updated_at': FieldValue.serverTimestamp(),
      });

      final idx = _children.indexWhere((c) => c.id == child.id);
      if (idx != -1) {
        _children[idx] = child;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = 'Failed to update child: $e';
      debugPrint(_error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update a child's risk status after a scan
  Future<void> updateRiskStatus(String childId, String status) async {
    try {
      await _childrenRef.doc(childId).update({
        'current_risk_status': status,
        'last_assessment_date': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
      final idx = _children.indexWhere((c) => c.id == childId);
      if (idx != -1) {
        _children[idx] = _children[idx].copyWith(currentRiskStatus: status);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('updateRiskStatus error: $e');
    }
  }

  // Soft-delete a child
  Future<void> deleteChild(String childId) async {
    try {
      await _childrenRef.doc(childId).update({
        'is_active': false,
        'updated_at': FieldValue.serverTimestamp(),
      });
      _children.removeWhere((c) => c.id == childId);
      notifyListeners();
    } catch (e) {
      debugPrint('deleteChild error: $e');
    }
  }

  Future<void> fetchMetrics(String childId) async {
    _isLoading = true;
    notifyListeners();

    // Try to load from cache first
    final cached = _cache?.getCachedHealthData('metrics_$childId');
    if (cached != null) {
      try {
        final list = cached['data'] as List;
        _metrics[childId] = list
            .map((r) =>
                AnthropometricMetric.fromJson(Map<String, dynamic>.from(r as Map)))
            .toList();
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing cached metrics: $e');
      }
    }

    try {
      final snapshot = await _metricsRef(childId).get();
      final rows = snapshot.docs
          .map((doc) => {...doc.data(), 'id': doc.id, 'child_id': childId})
          .toList();
      _metrics[childId] = rows.map((r) => AnthropometricMetric.fromJson(r)).toList()
        ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

      // Cache the fresh data (JSON-safe).
      _cache?.cacheHealthData('metrics_$childId',
          {'data': _metrics[childId]!.map(_metricToJson).toList()});
    } catch (e) {
      debugPrint('fetchMetrics error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMetric({
    required String childId,
    double? weightKg,
    double? heightCm,
    double? muacCm,
    required DateTime measuredAt,
  }) async {
    if (weightKg == null && heightCm == null && muacCm == null) return false;

    final localId = 'local_${measuredAt.millisecondsSinceEpoch}';

    // Optimistic local insert so the chart renders immediately.
    final optimistic = AnthropometricMetric(
      id: localId,
      childId: childId,
      weightKg: weightKg ?? 0.0,
      heightCm: heightCm,
      muacCm: muacCm,
      assessmentMethod: AssessmentMethod.selfReport,
      measuredAt: measuredAt,
      createdAt: measuredAt,
    );
    final list = _metrics.putIfAbsent(childId, () => []);
    list.add(optimistic);
    notifyListeners();

    // Stored in the offline queue (JSON-safe). child_id lets the flush target
    // the right subcollection.
    final pending = <String, dynamic>{
      'child_id': childId,
      'assessment_method': 'self_report',
      'measured_at': measuredAt.toIso8601String(),
      'local_id': localId,
      if (weightKg != null) 'weight_kg': weightKg,
      if (heightCm != null) 'height_cm': heightCm,
      if (muacCm != null) 'muac_cm': muacCm,
    };

    try {
      final docRef = await _metricsRef(childId).add({
        'assessment_method': 'self_report',
        'measured_at': Timestamp.fromDate(measuredAt),
        'created_at': FieldValue.serverTimestamp(),
        if (weightKg != null) 'weight_kg': weightKg,
        if (heightCm != null) 'height_cm': heightCm,
        if (muacCm != null) 'muac_cm': muacCm,
      });
      final snap = await docRef.get();
      final confirmed = AnthropometricMetric.fromJson(
          {...snap.data()!, 'id': docRef.id, 'child_id': childId});
      // Replace the optimistic entry with the DB-confirmed one.
      final idx = list.indexWhere((m) => m.id == localId);
      if (idx != -1) list[idx] = confirmed;
      // Invalidate Hive cache so next fetchMetrics reflects the new entry.
      _cache?.cacheHealthData('metrics_$childId', {
        'data': list.map((m) => _metricToJson(m)).toList(),
      });
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('addMetric DB error: $e — queuing for retry');
      // Persist to Hive so we can retry after reconnect.
      await _cache?.enqueuePendingMetric(pending);
      return false;
    }
  }

  /// Retry any metric writes that failed while offline.
  Future<void> _flushPendingMetrics() async {
    final pending = _cache?.getPendingMetrics() ?? [];
    if (pending.isEmpty) return;
    debugPrint('Flushing ${pending.length} pending metric(s)…');

    for (final item in List<Map<String, dynamic>>.from(pending)) {
      final localId = item['local_id'] as String?;
      final childId = item['child_id'] as String?;
      if (childId == null) continue;
      try {
        final measuredAt = DateTime.tryParse(item['measured_at'] as String? ?? '') ??
            DateTime.now();
        final docRef = await _metricsRef(childId).add({
          'assessment_method': item['assessment_method'] ?? 'self_report',
          'measured_at': Timestamp.fromDate(measuredAt),
          'created_at': FieldValue.serverTimestamp(),
          if (item['weight_kg'] != null) 'weight_kg': item['weight_kg'],
          if (item['height_cm'] != null) 'height_cm': item['height_cm'],
          if (item['muac_cm'] != null) 'muac_cm': item['muac_cm'],
        });
        final snap = await docRef.get();
        final confirmed = AnthropometricMetric.fromJson(
            {...snap.data()!, 'id': docRef.id, 'child_id': childId});
        final list = _metrics.putIfAbsent(childId, () => []);
        // Replace optimistic entry if still in-memory, else append.
        final idx = list.indexWhere((m) => m.id == localId);
        if (idx != -1) {
          list[idx] = confirmed;
        } else {
          list.add(confirmed);
        }
        if (localId != null) await _cache?.removePendingMetric(localId);
        notifyListeners();
        debugPrint('Flushed pending metric $localId');
      } catch (e) {
        debugPrint('Pending metric flush error (will retry later): $e');
        // Leave in queue; the next reconnect event will try again.
      }
    }
  }

  Map<String, dynamic> _childToJson(Child c) => {
        'id': c.id,
        'mother_id': c.motherId,
        'name': c.name,
        'date_of_birth': c.dateOfBirth.toIso8601String(),
        'gender': c.gender,
        'birth_weight_kg': c.birthWeightKg,
        'current_risk_status': c.currentRiskStatus,
        'is_under_treatment': c.isUnderTreatment,
        'father_name': c.fatherName,
        'last_assessment_date': c.lastAssessmentDate?.toIso8601String(),
        'created_at': c.createdAt.toIso8601String(),
        'updated_at': c.updatedAt.toIso8601String(),
        'is_active': c.isActive,
      };

  Map<String, dynamic> _metricToJson(AnthropometricMetric m) => {
        'id': m.id,
        'child_id': m.childId,
        'weight_kg': m.weightKg,
        'height_cm': m.heightCm,
        'muac_cm': m.muacCm,
        'assessment_method': m.assessmentMethod.name,
        'measured_at': m.measuredAt.toIso8601String(),
        'created_at': m.createdAt.toIso8601String(),
      };

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
