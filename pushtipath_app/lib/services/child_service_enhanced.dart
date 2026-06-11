import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/config_service.dart';

/// Role-aware child data service. Does not depend on OfflineCacheService
/// (which uses domain-specific Hive boxes, not a generic key-value API).
class ChildServiceEnhanced {
  final FirebaseFirestore _firestore;

  ChildServiceEnhanced({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Fetches children filtered by the user's role.
  Future<List<Child>> fetchChildrenByRole(User user) async {
    try {
      final snapshots = await _queryForRole(user);
      final children = <Child>[];
      for (final snap in snapshots) {
        for (final doc in snap.docs) {
          children.add(Child.fromJson(doc.data() as Map<String, dynamic>));
        }
      }
      return children;
    } catch (e) {
      debugPrint('fetchChildrenByRole error: $e');
      return [];
    }
  }

  /// Real-time stream of children filtered by role.
  Stream<List<Child>> watchChildrenByRole(User user) {
    switch (user.role) {
      case UserRole.guardian:
        return _firestore
            .collection(ConfigService.childrenCollection)
            .where('mother_id', isEqualTo: user.id)
            .where('status', isEqualTo: 'active')
            .snapshots()
            .map(_mapDocs);

      case UserRole.chw:
        return _firestore
            .collection(ConfigService.childrenCollection)
            .where('areaId', isEqualTo: user.areaId)
            .where('status', isEqualTo: 'active')
            .snapshots()
            .map(_mapDocs);

      case UserRole.volunteer:
        final ids = user.assignedChildrenIds;
        if (ids == null || ids.isEmpty) return Stream.value([]);
        return _firestore
            .collection(ConfigService.childrenCollection)
            .where(FieldPath.documentId, whereIn: ids.take(10).toList())
            .where('status', isEqualTo: 'active')
            .snapshots()
            .map(_mapDocs);
    }
  }

  /// Fetch a single child document (Firestore rules enforce access).
  Future<Child?> fetchChild(String childId) async {
    try {
      final doc = await _firestore
          .collection(ConfigService.childrenCollection)
          .doc(childId)
          .get();
      if (!doc.exists) return null;
      return Child.fromJson(doc.data() as Map<String, dynamic>);
    } catch (e) {
      debugPrint('fetchChild error: $e');
      return null;
    }
  }

  /// Updates child data. Role-based field filtering is enforced here.
  Future<bool> updateChildData({
    required String childId,
    required Map<String, dynamic> updateData,
    required User user,
  }) async {
    final filtered = _filterByRole(updateData, user.role);
    if (filtered.isEmpty) return false;
    try {
      await _firestore
          .collection(ConfigService.childrenCollection)
          .doc(childId)
          .update(filtered);
      return true;
    } catch (e) {
      debugPrint('updateChildData error: $e');
      return false;
    }
  }

  /// Fetches a child's scan history (last [limit] records).
  Future<List<Map<String, dynamic>>> fetchChildScans({
    required String childId,
    int limit = 10,
  }) async {
    try {
      final snap = await _firestore
          .collection(ConfigService.childrenCollection)
          .doc(childId)
          .collection(ConfigService.scansCollection)
          .orderBy('date', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((d) => d.data()).toList();
    } catch (e) {
      debugPrint('fetchChildScans error: $e');
      return [];
    }
  }

  /// Returns the count of children accessible to the user.
  Future<int> getChildrenCountByRole(User user) async {
    try {
      late AggregateQuerySnapshot snap;
      switch (user.role) {
        case UserRole.guardian:
          snap = await _firestore
              .collection(ConfigService.childrenCollection)
              .where('mother_id', isEqualTo: user.id)
              .count()
              .get();
        case UserRole.chw:
          snap = await _firestore
              .collection(ConfigService.childrenCollection)
              .where('areaId', isEqualTo: user.areaId)
              .count()
              .get();
        case UserRole.volunteer:
          final ids = user.assignedChildrenIds;
          if (ids == null || ids.isEmpty) return 0;
          snap = await _firestore
              .collection(ConfigService.childrenCollection)
              .where(FieldPath.documentId, whereIn: ids.take(10).toList())
              .count()
              .get();
      }
      return snap.count ?? 0;
    } catch (e) {
      debugPrint('getChildrenCountByRole error: $e');
      return 0;
    }
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  Future<List<QuerySnapshot>> _queryForRole(User user) async {
    switch (user.role) {
      case UserRole.guardian:
        return [
          await _firestore
              .collection(ConfigService.childrenCollection)
              .where('mother_id', isEqualTo: user.id)
              .where('status', isEqualTo: 'active')
              .limit(ConfigService.getQueryLimit('guardian'))
              .get(),
        ];

      case UserRole.chw:
        return [
          await _firestore
              .collection(ConfigService.childrenCollection)
              .where('areaId', isEqualTo: user.areaId)
              .where('status', isEqualTo: 'active')
              .limit(ConfigService.getQueryLimit('chw'))
              .get(),
        ];

      case UserRole.volunteer:
        final ids = user.assignedChildrenIds;
        if (ids == null || ids.isEmpty) return [];
        final results = <QuerySnapshot>[];
        for (var i = 0; i < ids.length; i += 10) {
          final batch = ids.sublist(i, (i + 10).clamp(0, ids.length));
          results.add(
            await _firestore
                .collection(ConfigService.childrenCollection)
                .where(FieldPath.documentId, whereIn: batch)
                .where('status', isEqualTo: 'active')
                .get(),
          );
        }
        return results;
    }
  }

  List<Child> _mapDocs(QuerySnapshot snap) => snap.docs
      .map((d) => Child.fromJson(d.data() as Map<String, dynamic>))
      .toList();

  Map<String, dynamic> _filterByRole(
    Map<String, dynamic> data,
    UserRole role,
  ) {
    const guardianFields = ['name', 'dateOfBirth', 'gender', 'weight', 'height'];
    const chwFields = ['nutritionStatus', 'lastScanDate', 'notes', 'riskStatus', 'area'];
    const volunteerFields = ['taskStatus', 'completionDate', 'volunteerNotes'];

    final allowed = switch (role) {
      UserRole.guardian => guardianFields,
      UserRole.chw => chwFields,
      UserRole.volunteer => volunteerFields,
    };

    return {for (final k in data.keys) if (allowed.contains(k)) k: data[k]};
  }
}
