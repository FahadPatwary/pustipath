import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/config_service.dart';

class DataSyncService {
  final FirebaseFirestore _firestore;

  DataSyncService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Synchronizes user profile to Firestore.
  Future<bool> syncUserProfile(User user) async {
    try {
      await _firestore.collection(ConfigService.usersCollection).doc(user.id).update({
        'id': user.id,
        'email': user.email,
        'role': user.role,
        'firstName': user.firstName,
        'firstName': user.firstName,
        'numberOfChildren': user.numberOfChildren,
        'areaId': user.areaId,
        'upazila': user.upazila,
        'district': user.district,
        'verificationStatus': user.verificationStatus,
        'assignedChildrenIds': user.assignedChildrenIds,
        'lastSyncedAt': FieldValue.serverTimestamp(),
        'syncedFrom': 'mobile',
      });
      return true;
    } catch (e) {
      debugPrint('Error syncing user profile: $e');
      return false;
    }
  }

  /// Syncs all role-specific data and returns a map of results.
  Future<Map<String, bool>> syncAllUserData(User user) async {
    final results = <String, bool>{};
    results['profile'] = await syncUserProfile(user);

    switch (user.role) {
      case UserRole.guardian:
        results['children'] = await _syncGuardianChildren(user.id);
        results['scans'] = await _syncGuardianScans(user.id);
      case UserRole.chw:
        results['volunteers'] = await _syncChwVolunteers(user.id);
        results['tasks'] = await _syncChwTasks(user.id);
        results['area'] = await _syncChwArea(user.id);
      case UserRole.volunteer:
        results['assignments'] = await _syncVolunteerAssignments(user.id);
        results['taskHistory'] = await _syncVolunteerTaskHistory(user.id);
    }
    return results;
  }

  Future<bool> _syncGuardianChildren(String guardianId) async {
    try {
      await _firestore
          .collection(ConfigService.childrenCollection)
          .where('mother_id', isEqualTo: guardianId)
          .get();
      return true;
    } catch (e) {
      debugPrint('Error syncing guardian children: $e');
      return false;
    }
  }

  Future<bool> _syncGuardianScans(String guardianId) async {
    try {
      await _firestore
          .collectionGroup(ConfigService.scansCollection)
          .where('guardianId', isEqualTo: guardianId)
          .orderBy('date', descending: true)
          .limit(20)
          .get();
      return true;
    } catch (e) {
      debugPrint('Error syncing guardian scans: $e');
      return false;
    }
  }

  Future<bool> _syncChwVolunteers(String chwId) async {
    try {
      await _firestore
          .collection(ConfigService.usersCollection)
          .where('assignedCHWId', isEqualTo: chwId)
          .get();
      return true;
    } catch (e) {
      debugPrint('Error syncing CHW volunteers: $e');
      return false;
    }
  }

  Future<bool> _syncChwTasks(String chwId) async {
    try {
      await _firestore
          .collection(ConfigService.tasksCollection)
          .where('createdBy', isEqualTo: chwId)
          .get();
      return true;
    } catch (e) {
      debugPrint('Error syncing CHW tasks: $e');
      return false;
    }
  }

  Future<bool> _syncChwArea(String chwId) async {
    try {
      await _firestore.collection(ConfigService.usersCollection).doc(chwId).get();
      return true;
    } catch (e) {
      debugPrint('Error syncing CHW area: $e');
      return false;
    }
  }

  Future<bool> _syncVolunteerAssignments(String volunteerId) async {
    try {
      await _firestore.collection(ConfigService.usersCollection).doc(volunteerId).get();
      return true;
    } catch (e) {
      debugPrint('Error syncing volunteer assignments: $e');
      return false;
    }
  }

  Future<bool> _syncVolunteerTaskHistory(String volunteerId) async {
    try {
      await _firestore
          .collection(ConfigService.tasksCollection)
          .where('assignedVolunteers', arrayContains: volunteerId)
          .limit(20)
          .get();
      return true;
    } catch (e) {
      debugPrint('Error syncing volunteer task history: $e');
      return false;
    }
  }

  /// Gets sync status from the user's Firestore document.
  Future<Map<String, dynamic>> getSyncStatus(String userId) async {
    try {
      final doc = await _firestore
          .collection(ConfigService.usersCollection)
          .doc(userId)
          .get();
      final lastSynced =
          (doc.data()?['lastSyncedAt'] as Timestamp?)?.toDate();
      return {
        'userId': userId,
        'lastSynced': lastSynced,
        'syncedFrom': doc.data()?['syncedFrom'],
        'isSynced': lastSynced != null &&
            DateTime.now().difference(lastSynced).inMinutes < 5,
        'status': 'synced',
      };
    } catch (e) {
      debugPrint('Error getting sync status: $e');
      return {'userId': userId, 'status': 'error', 'error': e.toString()};
    }
  }

  /// Validates that local user data matches Firestore.
  Future<bool> validateDataConsistency(User user) async {
    try {
      final doc = await _firestore
          .collection(ConfigService.usersCollection)
          .doc(user.id)
          .get();
      if (!doc.exists) return false;
      final d = doc.data()!;
      return d['email'] == user.email &&
          d['role'] == user.role &&
          d['firstName'] == user.firstName;
    } catch (e) {
      debugPrint('Error validating data consistency: $e');
      return false;
    }
  }
}
