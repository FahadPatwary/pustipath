import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/services/local_notification_service.dart';

/// Handles FCM token registration and message routing.
/// Call [initialize] once after Firebase.initializeApp().
class FcmService {
  static final FcmService _instance = FcmService._();
  factory FcmService() => _instance;
  FcmService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> initialize(String userId) async {
    // Request permission (required on iOS, good practice on Android 13+)
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('FCM permission denied');
      return;
    }

    // Save token to Firestore so Cloud Functions can send targeted pushes
    await _saveToken(userId);

    // Refresh token listener
    _fcm.onTokenRefresh.listen((token) => _persistToken(userId, token));

    // Foreground messages — show as local notification
    FirebaseMessaging.onMessage.listen((message) {
      _handleForegroundMessage(message);
    });

    // Tapped from background (app was in background, user tapped notification)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('FCM opened from background: ${message.data}');
    });

    // Terminated state — check if app was launched from a notification
    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      debugPrint('FCM launched from terminated: ${initial.data}');
    }
  }

  Future<void> _saveToken(String userId) async {
    final token = await _fcm.getToken();
    if (token != null) await _persistToken(userId, token);
  }

  Future<void> _persistToken(String userId, String token) async {
    try {
      await _db.collection('users').doc(userId).update({
        'fcm_token': token,
        'fcm_token_updated_at': FieldValue.serverTimestamp(),
        'platform': defaultTargetPlatform.name,
      });
    } catch (e) {
      debugPrint('FCM token save error: $e');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    LocalNotificationService().showImmediate(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title ?? 'PustiPath',
      body: notification.body ?? '',
    );
  }

  /// Call on logout to remove the token so user stops receiving pushes.
  Future<void> clearToken(String userId) async {
    try {
      await _fcm.deleteToken();
      await _db.collection('users').doc(userId).update({
        'fcm_token': FieldValue.delete(),
      });
    } catch (e) {
      debugPrint('FCM clear token error: $e');
    }
  }
}

/// Top-level background message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background message: ${message.messageId}');
}
