import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/config_service.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore;

  AnalyticsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Logs an analytics event with role context
  Future<void> logEvent({
    required String userId,
    required String role,
    required String action,
    required String screen,
    Map<String, dynamic>? metadata,
  }) async {
    if (!ConfigService.enableAnalytics) return;

    try {
      final eventData = {
        'userId': userId,
        'role': role,
        'action': action,
        'screen': screen,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': metadata ?? {},
        'appVersion': '1.0.0',
        'platform': 'mobile',
      };

      await _firestore
          .collection(ConfigService.analyticsCollection)
          .doc(role)
          .collection('events')
          .add(eventData);
    } catch (e) {
      // Log error but don't crash app
      print('Analytics error: $e');
    }
  }

  /// Logs screen view with role context
  Future<void> logScreenView({
    required String userId,
    required String role,
    required String screenName,
  }) async {
    return logEvent(
      userId: userId,
      role: role,
      action: 'screen_view',
      screen: screenName,
      metadata: {
        'viewedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Logs feature usage per role
  Future<void> logFeatureUsage({
    required String userId,
    required String role,
    required String feature,
    required String action,
  }) async {
    return logEvent(
      userId: userId,
      role: role,
      action: 'feature_usage',
      screen: feature,
      metadata: {
        'featureAction': action,
        'usedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Logs permission check results
  Future<void> logPermissionCheck({
    required String userId,
    required String role,
    required String permission,
    required bool granted,
  }) async {
    return logEvent(
      userId: userId,
      role: role,
      action: 'permission_check',
      screen: 'access_control',
      metadata: {
        'permission': permission,
        'granted': granted,
        'checkedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Logs error events
  Future<void> logError({
    required String userId,
    required String role,
    required String errorCode,
    required String errorMessage,
    required String context,
  }) async {
    return logEvent(
      userId: userId,
      role: role,
      action: 'error_occurred',
      screen: context,
      metadata: {
        'errorCode': errorCode,
        'errorMessage': errorMessage,
        'errorAt': DateTime.now().toIso8601String(),
        'stackTrace': StackTrace.current.toString(),
      },
    );
  }

  /// Gets analytics summary for role
  Future<Map<String, dynamic>> getAnalyticsSummary({
    required String role,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(ConfigService.analyticsCollection)
          .doc(role)
          .collection('events')
          .where('timestamp',
              isGreaterThanOrEqualTo: startDate,
              isLessThanOrEqualTo: endDate)
          .get();

      final totalEvents = snapshot.docs.length;
      final eventTypes = <String, int>{};
      final screenViews = <String, int>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final action = data['action'] as String?;
        final screen = data['screen'] as String?;

        if (action != null) {
          eventTypes[action] = (eventTypes[action] ?? 0) + 1;
        }
        if (screen != null) {
          screenViews[screen] = (screenViews[screen] ?? 0) + 1;
        }
      }

      return {
        'role': role,
        'totalEvents': totalEvents,
        'eventTypes': eventTypes,
        'screenViews': screenViews,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };
    } catch (e) {
      print('Error getting analytics summary: $e');
      return {};
    }
  }

  /// Gets role-specific metrics
  Future<Map<String, dynamic>> getRoleMetrics({
    required String role,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection(ConfigService.analyticsCollection)
          .doc(role)
          .collection('events')
          .where('timestamp',
              isGreaterThanOrEqualTo: startDate,
              isLessThanOrEqualTo: endDate)
          .get();

      final metrics = <String, dynamic>{
        'role': role,
        'period': {
          'start': startDate.toIso8601String(),
          'end': endDate.toIso8601String(),
        }
      };

      switch (role) {
        case 'guardian':
          metrics.addAll(_processGuardianMetrics(querySnapshot.docs));
          break;
        case 'chw':
          metrics.addAll(_processChwMetrics(querySnapshot.docs));
          break;
        case 'volunteer':
          metrics.addAll(_processVolunteerMetrics(querySnapshot.docs));
          break;
      }

      return metrics;
    } catch (e) {
      print('Error getting role metrics: $e');
      return {};
    }
  }

  Map<String, dynamic> _processGuardianMetrics(
      List<QueryDocumentSnapshot> docs) {
    int scansCompleted = 0;
    int academyLessonsViewed = 0;
    int communityPostsViewed = 0;

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final action = data['action'] as String?;

      if (action == 'feature_usage') {
        final metadata = data['metadata'] as Map<String, dynamic>?;
        final feature = metadata?['featureAction'] as String?;

        if (feature == 'scan_completed') scansCompleted++;
        if (feature == 'lesson_viewed') academyLessonsViewed++;
        if (feature == 'post_viewed') communityPostsViewed++;
      }
    }

    return {
      'scansCompleted': scansCompleted,
      'academyLessonsViewed': academyLessonsViewed,
      'communityPostsViewed': communityPostsViewed,
    };
  }

  Map<String, dynamic> _processChwMetrics(List<QueryDocumentSnapshot> docs) {
    int scansReviewed = 0;
    int tasksCreated = 0;
    int volunteersManaged = 0;

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final action = data['action'] as String?;

      if (action == 'feature_usage') {
        final metadata = data['metadata'] as Map<String, dynamic>?;
        final feature = metadata?['featureAction'] as String?;

        if (feature == 'scan_reviewed') scansReviewed++;
        if (feature == 'task_created') tasksCreated++;
        if (feature == 'volunteer_assigned') volunteersManaged++;
      }
    }

    return {
      'scansReviewed': scansReviewed,
      'tasksCreated': tasksCreated,
      'volunteersManaged': volunteersManaged,
    };
  }

  Map<String, dynamic> _processVolunteerMetrics(
      List<QueryDocumentSnapshot> docs) {
    int tasksCompleted = 0;
    int childrenInteracted = 0;
    int pointsEarned = 0;

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final action = data['action'] as String?;

      if (action == 'feature_usage') {
        final metadata = data['metadata'] as Map<String, dynamic>?;
        final feature = metadata?['featureAction'] as String?;

        if (feature == 'task_completed') tasksCompleted++;
        if (feature == 'child_interaction') childrenInteracted++;
        if (feature == 'points_earned') pointsEarned++;
      }
    }

    return {
      'tasksCompleted': tasksCompleted,
      'childrenInteracted': childrenInteracted,
      'pointsEarned': pointsEarned,
    };
  }

  /// Clears old analytics events (cleanup)
  Future<void> clearOldEvents({
    required DateTime beforeDate,
  }) async {
    if (!ConfigService.enableAnalytics) return;

    try {
      for (final role in ['guardian', 'chw', 'volunteer']) {
        final snapshot = await _firestore
            .collection(ConfigService.analyticsCollection)
            .doc(role)
            .collection('events')
            .where('timestamp', isLessThan: beforeDate)
            .limit(100)
            .get();

        for (final doc in snapshot.docs) {
          await doc.reference.delete();
        }
      }
    } catch (e) {
      print('Error clearing old events: $e');
    }
  }
}
