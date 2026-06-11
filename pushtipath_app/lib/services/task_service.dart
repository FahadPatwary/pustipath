import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/config_service.dart';

class TaskService {
  final FirebaseFirestore _firestore;

  TaskService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Creates a task (CHW only). [childId] is optional — general volunteer tasks
  /// (delivery, awareness sessions, etc.) need not relate to a specific child.
  Future<String?> createTask({
    required User user,
    required String title,
    required String description,
    required List<String> assignedVolunteers,
    required DateTime dueDate,
    String? childId,
  }) async {
    if (user.role != UserRole.chw) {
      throw Exception('Only CHWs can create tasks');
    }
    try {
      final ref = await _firestore.collection(ConfigService.tasksCollection).add({
        'title': title,
        'description': description,
        'createdBy': user.id,
        'createdByName': user.firstName ?? user.fullName,
        'assignedVolunteers': assignedVolunteers,
        if (childId != null) 'childId': childId,
        'status': 'pending',
        'dueDate': Timestamp.fromDate(dueDate),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        if (user.areaId != null) 'areaId': user.areaId,
        'completionPercentage': 0,
      });
      return ref.id;
    } catch (e) {
      debugPrint('createTask error: $e');
      return null;
    }
  }

  /// Lists active volunteers a CHW can assign tasks to. Reads both field
  /// casings for name/active. (Firestore rules allow reading volunteer docs.)
  Future<List<Map<String, dynamic>>> fetchVolunteers() async {
    try {
      final snap = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'volunteer')
          .get();
      final list = snap.docs
          .map((d) => {...d.data(), 'id': d.id})
          .where((data) =>
              (data['isActive'] ?? data['is_active'] ?? true) != false)
          .map((data) => {
                'id': data['id'] as String,
                'name': (data['full_name'] ?? data['fullName'] ?? 'স্বেচ্ছাসেবী')
                    .toString(),
              })
          .toList();
      list.sort((a, b) =>
          (a['name'] as String).compareTo(b['name'] as String));
      return list;
    } catch (e) {
      debugPrint('fetchVolunteers error: $e');
      return [];
    }
  }

  /// Fetches tasks based on user role.
  ///
  /// Note: results are sorted by `dueDate` client-side rather than via
  /// `orderBy`, so the single-field `where` needs no composite Firestore index.
  Future<List<Map<String, dynamic>>> fetchTasksByRole(User user) async {
    try {
      late QuerySnapshot snap;
      switch (user.role) {
        case UserRole.chw:
          snap = await _firestore
              .collection(ConfigService.tasksCollection)
              .where('createdBy', isEqualTo: user.id)
              .limit(ConfigService.getQueryLimit('chw'))
              .get();
        case UserRole.volunteer:
          snap = await _firestore
              .collection(ConfigService.tasksCollection)
              .where('assignedVolunteers', arrayContains: user.id)
              .limit(ConfigService.getQueryLimit('volunteer'))
              .get();
        case UserRole.guardian:
          return [];
      }
      return _sortByDueDate(
        snap.docs
            .map((d) => {...d.data() as Map<String, dynamic>, 'id': d.id})
            .toList(),
      );
    } catch (e) {
      debugPrint('fetchTasksByRole error: $e');
      return [];
    }
  }

  /// Real-time task stream by role. Sorted by `dueDate` client-side (no index).
  Stream<List<Map<String, dynamic>>> watchTasksByRole(User user) {
    switch (user.role) {
      case UserRole.chw:
        return _firestore
            .collection(ConfigService.tasksCollection)
            .where('createdBy', isEqualTo: user.id)
            .snapshots()
            .map(_mapDocs);
      case UserRole.volunteer:
        return _firestore
            .collection(ConfigService.tasksCollection)
            .where('assignedVolunteers', arrayContains: user.id)
            .snapshots()
            .map(_mapDocs);
      case UserRole.guardian:
        return Stream.value([]);
    }
  }

  /// Sorts tasks ascending by `dueDate` (nulls last).
  List<Map<String, dynamic>> _sortByDueDate(List<Map<String, dynamic>> tasks) {
    tasks.sort((a, b) {
      final da = (a['dueDate'] as Timestamp?)?.toDate();
      final db = (b['dueDate'] as Timestamp?)?.toDate();
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return tasks;
  }

  /// Updates task status. Volunteers complete tasks; CHWs can update any field.
  Future<bool> updateTaskStatus({
    required String taskId,
    required String status,
    required User user,
    String? notes,
  }) async {
    if (user.role == UserRole.guardian) return false;
    try {
      await _firestore
          .collection(ConfigService.tasksCollection)
          .doc(taskId)
          .update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        if (notes != null) 'volunteerNotes': notes,
        if (status == 'completed') ...{
          'completedAt': FieldValue.serverTimestamp(),
          'completedBy': user.id,
        },
      });
      return true;
    } catch (e) {
      debugPrint('updateTaskStatus error: $e');
      return false;
    }
  }

  /// Gets task statistics for a user.
  Future<Map<String, dynamic>> getTaskStatistics({required User user}) async {
    final tasks = await fetchTasksByRole(user);
    final now = DateTime.now();
    int pending = 0, completed = 0, overdue = 0, inProgress = 0;
    for (final t in tasks) {
      final status = t['status'] as String?;
      final due = (t['dueDate'] as Timestamp?)?.toDate();
      if (status == 'pending') {
        pending++;
        if (due != null && due.isBefore(now)) overdue++;
      } else if (status == 'in_progress') {
        inProgress++;
      } else if (status == 'completed') {
        completed++;
      }
    }
    return {
      'total': tasks.length,
      'pending': pending,
      'completed': completed,
      'inProgress': inProgress,
      'overdue': overdue,
      'completionRate': tasks.isNotEmpty
          ? (completed / tasks.length * 100).toStringAsFixed(1)
          : '0',
    };
  }

  /// Assigns a volunteer to a task (CHW only).
  Future<bool> assignVolunteerToTask({
    required String taskId,
    required String volunteerId,
    required User user,
  }) async {
    if (user.role != UserRole.chw) return false;
    try {
      await _firestore.collection(ConfigService.tasksCollection).doc(taskId).update({
        'assignedVolunteers': FieldValue.arrayUnion([volunteerId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('assignVolunteerToTask error: $e');
      return false;
    }
  }

  /// Gets overdue tasks for a CHW's area.
  Future<List<Map<String, dynamic>>> getOverdueTasks(User user) async {
    if (user.role != UserRole.chw) return [];
    try {
      final snap = await _firestore
          .collection(ConfigService.tasksCollection)
          .where('areaId', isEqualTo: user.areaId)
          .where('dueDate', isLessThan: Timestamp.fromDate(DateTime.now()))
          .where('status', isNotEqualTo: 'completed')
          .orderBy('dueDate')
          .get();
      return snap.docs
          .map((d) => {...d.data(), 'id': d.id})
          .toList();
    } catch (e) {
      debugPrint('getOverdueTasks error: $e');
      return [];
    }
  }

  /// Fetches task details.
  Future<Map<String, dynamic>?> getTaskDetails(String taskId) async {
    try {
      final doc = await _firestore
          .collection(ConfigService.tasksCollection)
          .doc(taskId)
          .get();
      if (!doc.exists) return null;
      return {...doc.data() as Map<String, dynamic>, 'id': doc.id};
    } catch (e) {
      debugPrint('getTaskDetails error: $e');
      return null;
    }
  }

  List<Map<String, dynamic>> _mapDocs(QuerySnapshot snap) => _sortByDueDate(
        snap.docs
            .map((d) => {...d.data() as Map<String, dynamic>, 'id': d.id})
            .toList(),
      );
}
