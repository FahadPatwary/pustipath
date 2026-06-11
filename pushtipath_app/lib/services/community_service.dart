import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/core/firebase/doc_utils.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/models/chw_assignment.dart';
import 'package:pushtipath_app/models/family_connection.dart';
import 'package:pushtipath_app/models/help_request.dart';

class CommunityService extends ChangeNotifier {
  List<HelpRequest> _helpRequests = [];
  List<ChwAssignment> _chwAssignments = [];
  List<FamilyConnection> _familyConnections = [];
  bool _isLoading = false;
  String? _error;

  List<HelpRequest> get helpRequests => List.unmodifiable(_helpRequests);
  List<ChwAssignment> get chwAssignments =>
      List.unmodifiable(_chwAssignments);
  List<FamilyConnection> get familyConnections =>
      List.unmodifiable(_familyConnections);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Help Requests ─────────────────────────────────────────────────────────

  Future<HelpRequest?> submitHelpRequest({
    required String userId,
    required HelpRequestType type,
    required UrgencyLevel urgency,
    double? lat,
    double? lng,
    int? accuracyMeters,
    String? description,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final docRef = await db.collection('help_requests').add({
        'user_id': userId,
        'request_type': type.name,
        'urgency_level': urgency.name,
        if (lat != null) 'location_lat': lat,
        if (lng != null) 'location_lng': lng,
        if (accuracyMeters != null) 'location_accuracy_meters': accuracyMeters,
        if (description != null) 'description': description,
        'status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
      });
      final snap = await docRef.get();
      final request = HelpRequest.fromJson(docToJson(snap));
      _helpRequests.insert(0, request);
      notifyListeners();
      return request;
    } catch (e) {
      _error = 'Failed to submit request: $e';
      debugPrint(_error);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHelpRequests(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snap = await db
          .collection('help_requests')
          .where('user_id', isEqualTo: userId)
          .get();
      _helpRequests = snap.docs.map((d) => HelpRequest.fromJson(docToJson(d))).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      debugPrint('fetchHelpRequests error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CHW: fetch all pending requests
  Future<List<HelpRequest>> fetchPendingRequests() async {
    try {
      final snap = await db
          .collection('help_requests')
          .where('status', isEqualTo: 'pending')
          .get();
      return snap.docs.map((d) => HelpRequest.fromJson(docToJson(d))).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } catch (e) {
      debugPrint('fetchPendingRequests error: $e');
      return [];
    }
  }

  Future<void> updateRequestStatus(
      String requestId, HelpRequestStatus status) async {
    try {
      await db.collection('help_requests').doc(requestId).update({
        'status': status.name,
        if (status == HelpRequestStatus.resolved)
          'resolved_at': FieldValue.serverTimestamp(),
      });
      final idx = _helpRequests.indexWhere((r) => r.id == requestId);
      if (idx != -1) {
        final snap = await db.collection('help_requests').doc(requestId).get();
        _helpRequests[idx] = HelpRequest.fromJson(docToJson(snap));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('updateRequestStatus error: $e');
    }
  }

  // ── CHW Assignments ───────────────────────────────────────────────────────

  Future<void> fetchChwAssignments(String chwId) async {
    try {
      final snap = await db
          .collection('chw_assignments')
          .where('chw_id', isEqualTo: chwId)
          .get();
      _chwAssignments = snap.docs
          .where((d) => d.data()['is_active'] != false)
          .map((d) => ChwAssignment.fromJson(docToJson(d)))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('fetchChwAssignments error: $e');
    }
  }

  // ── Family Connections ────────────────────────────────────────────────────

  Future<void> fetchFamilyConnections(String motherId) async {
    try {
      final snap = await db
          .collection('family_connections')
          .where('mother_id', isEqualTo: motherId)
          .get();
      _familyConnections =
          snap.docs.map((d) => FamilyConnection.fromJson(docToJson(d))).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('fetchFamilyConnections error: $e');
    }
  }

  Future<void> addFamilyMember({
    required String motherId,
    required String familyMemberId,
    required FamilyRelationship relationship,
  }) async {
    try {
      await db.collection('family_connections').add({
        'mother_id': motherId,
        'family_member_id': familyMemberId,
        'relationship': relationship.name,
        'created_at': FieldValue.serverTimestamp(),
      });
      await fetchFamilyConnections(motherId);
    } catch (e) {
      debugPrint('addFamilyMember error: $e');
    }
  }

  Future<void> updateFamilyMemberPermission({
    required String connectionId,
    required bool canViewData,
    required String motherId,
  }) async {
    try {
      await db.collection('family_connections').doc(connectionId).update({
        'can_view_data': canViewData,
      });
      await fetchFamilyConnections(motherId);
    } catch (e) {
      debugPrint('updateFamilyMemberPermission error: $e');
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
