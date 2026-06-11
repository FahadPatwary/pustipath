import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/core/firebase/doc_utils.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/models/notification_model.dart';
import 'package:pushtipath_app/models/user_reminder.dart';
import 'package:pushtipath_app/services/local_notification_service.dart';

class NotificationService extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  List<UserReminder> _reminders = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  List<UserReminder> get reminders => List.unmodifiable(_reminders);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get isLoading => _isLoading;

  Future<void> fetchNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      // Single-field filter + in-memory sort avoids a composite index.
      final snap = await db
          .collection('notifications')
          .where('user_id', isEqualTo: userId)
          .get();
      _notifications = snap.docs.map((d) => NotificationModel.fromJson(docToJson(d))).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (_notifications.length > 50) {
        _notifications = _notifications.sublist(0, 50);
      }
    } catch (e) {
      debugPrint('fetchNotifications error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Creates an in-app notification for [userId] and immediately surfaces it as
  /// a device notification. Used for scan results, achievements and reminders.
  Future<void> createNotification({
    required String userId,
    required NotificationType type,
    required String titleBn,
    required String bodyBn,
    String? titleEn,
    String? bodyEn,
  }) async {
    try {
      final docRef = await db.collection('notifications').add({
        'user_id': userId,
        'type': type.name,
        'title_bn': titleBn,
        'title_en': titleEn ?? titleBn,
        'body_bn': bodyBn,
        'body_en': bodyEn ?? bodyBn,
        'is_read': false,
        'created_at': FieldValue.serverTimestamp(),
      });

      // Optimistic in-memory insert so the UI updates instantly.
      _notifications.insert(
        0,
        NotificationModel(
          id: docRef.id,
          userId: userId,
          type: type,
          titleBn: titleBn,
          titleEn: titleEn ?? titleBn,
          bodyBn: bodyBn,
          bodyEn: bodyEn ?? bodyBn,
          createdAt: DateTime.now(),
        ),
      );
      notifyListeners();

      // Device notification (best-effort).
      try {
        await LocalNotificationService().showImmediate(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: titleBn,
          body: bodyBn,
        );
      } catch (e) {
        debugPrint('local notification error: $e');
      }
    } catch (e) {
      debugPrint('createNotification error: $e');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await db.collection('notifications').doc(notificationId).update({
        'is_read': true,
        'read_at': FieldValue.serverTimestamp(),
      });
      final idx = _notifications.indexWhere((n) => n.id == notificationId);
      if (idx != -1) {
        _notifications = List.of(_notifications);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('markAsRead error: $e');
    }
  }

  Future<void> markAllRead(String userId) async {
    try {
      final snap = await db
          .collection('notifications')
          .where('user_id', isEqualTo: userId)
          .get();
      final batch = db.batch();
      for (final d in snap.docs) {
        if (d.data()['is_read'] != true) {
          batch.update(d.reference,
              {'is_read': true, 'read_at': FieldValue.serverTimestamp()});
        }
      }
      await batch.commit();
      await fetchNotifications(userId);
    } catch (e) {
      debugPrint('markAllRead error: $e');
    }
  }

  // ── Reminders ─────────────────────────────────────────────────────────────

  Future<void> fetchReminders(String userId) async {
    try {
      final snap = await db
          .collection('user_reminders')
          .where('user_id', isEqualTo: userId)
          .get();
      _reminders = snap.docs
          .where((d) => d.data()['is_active'] != false)
          .map((d) => UserReminder.fromJson(docToJson(d)))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('fetchReminders error: $e');
    }
  }

  Future<void> addReminder({
    required String userId,
    String? childId,
    required ReminderType type,
    required String scheduledTime,
    required List<int> days,
  }) async {
    try {
      final docRef = await db.collection('user_reminders').add({
        'user_id': userId,
        if (childId != null) 'child_id': childId,
        'reminder_type': type.name,
        'scheduled_time': scheduledTime,
        'scheduled_days': days,
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
      });
      final snap = await docRef.get();
      _reminders.add(UserReminder.fromJson(docToJson(snap)));
      notifyListeners();
    } catch (e) {
      debugPrint('addReminder error: $e');
    }
  }

  Future<void> deleteReminder(String reminderId) async {
    try {
      await db
          .collection('user_reminders')
          .doc(reminderId)
          .update({'is_active': false});
      _reminders.removeWhere((r) => r.id == reminderId);
      notifyListeners();
    } catch (e) {
      debugPrint('deleteReminder error: $e');
    }
  }
}
