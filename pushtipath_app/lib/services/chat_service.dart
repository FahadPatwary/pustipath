import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';

DateTime _parseTs(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  if (v is String && v.isNotEmpty) return DateTime.parse(v);
  return DateTime.now();
}

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime createdAt;
  bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> j, String id) => ChatMessage(
        id: id,
        senderId: j['sender_id'] as String? ?? '',
        receiverId: j['receiver_id'] as String? ?? '',
        content: j['content'] as String? ?? '',
        createdAt: _parseTs(j['created_at']),
        isRead: j['is_read'] as bool? ?? false,
      );
}

/// A person the current user can chat with (an assigned CHW or an assigned
/// mother), resolved from the `chw_assignments` collection.
///
/// [role] is a stable role KEY (e.g. `'chw'`, `'mother'`, `'volunteer'`), NOT a
/// localized display label — the UI relies on it for permission checks, icons
/// and colors, and renders its own translated label.
class ChatContact {
  final String id;
  final String name;
  final String role;
  const ChatContact({required this.id, required this.name, required this.role});
}

class ChatService extends ChangeNotifier {
  final Map<String, List<ChatMessage>> _conversations = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<ChatMessage> messagesFor(String otherUserId) =>
      List.unmodifiable(_conversations[otherUserId] ?? []);

  /// Deterministic conversation id from two uids (sorted, joined by '_').
  /// Matches the web/security-rules convention.
  String _convId(String a, String b) => ([a, b]..sort()).join('_');

  CollectionReference<Map<String, dynamic>> _messagesRef(String myId, String otherId) =>
      db.collection('conversations').doc(_convId(myId, otherId)).collection('messages');

  Future<void> loadMessages({
    required String myId,
    required String otherId,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snap = await _messagesRef(myId, otherId).orderBy('created_at').get();
      _conversations[otherId] =
          snap.docs.map((d) => ChatMessage.fromMap(d.data(), d.id)).toList();
    } catch (e) {
      debugPrint('loadMessages error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void subscribeToConversation({
    required String myId,
    required String otherId,
  }) {
    _sub?.cancel();
    _sub = _messagesRef(myId, otherId)
        .orderBy('created_at')
        .snapshots()
        .listen((snap) {
      _conversations[otherId] =
          snap.docs.map((d) => ChatMessage.fromMap(d.data(), d.id)).toList();
      notifyListeners();
    }, onError: (e) => debugPrint('chat subscribe error: $e'));
  }

  Future<ChatMessage?> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    if (content.trim().isEmpty) return null;
    try {
      final convRef =
          db.collection('conversations').doc(_convId(senderId, receiverId));

      // Ensure the conversation doc exists & is queryable from the chat list.
      await convRef.set({
        'participants': [senderId, receiverId],
        'last_message': content.trim(),
        'last_sender_id': senderId,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final docRef = await convRef.collection('messages').add({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content.trim(),
        'is_read': false,
        'created_at': FieldValue.serverTimestamp(),
      });
      // Local echo (the snapshot listener will reconcile shortly).
      final msg = ChatMessage(
        id: docRef.id,
        senderId: senderId,
        receiverId: receiverId,
        content: content.trim(),
        createdAt: DateTime.now(),
      );
      final list = _conversations.putIfAbsent(receiverId, () => []);
      if (!list.any((m) => m.id == msg.id)) list.add(msg);
      notifyListeners();
      return msg;
    } catch (e) {
      debugPrint('sendMessage error: $e');
      return null;
    }
  }

  Future<void> markConversationRead({
    required String myId,
    required String otherId,
  }) async {
    try {
      final received = await _messagesRef(myId, otherId)
          .where('receiver_id', isEqualTo: myId)
          .get();
      final unread =
          received.docs.where((d) => d.data()['is_read'] != true).toList();
      if (unread.isNotEmpty) {
        final batch = db.batch();
        for (final d in unread) {
          batch.update(d.reference, {'is_read': true});
        }
        await batch.commit();
      }
      final msgs = _conversations[otherId];
      if (msgs != null) {
        for (final m in msgs) {
          if (m.receiverId == myId) m.isRead = true;
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('markConversationRead error: $e');
    }
  }

  /// Resolves chat contacts:
  /// - A mother sees the CHW(s) covering her zone — both directly assigned
  ///   (`chw_assignments`) AND assigned to an area whose locations match her
  ///   district/upazila (`areas` + `chw_area_assignments`). The zone path means
  ///   she sees her CHW even if she registered after the CHW was assigned.
  /// - A CHW sees the mothers in their directly-assigned set plus the mothers
  ///   living in the areas assigned to them.
  Future<List<ChatContact>> fetchContacts({
    required String myId,
    required bool isChw,
  }) async {
    try {
      final otherIds = <String>{};

      // ── 1. Direct assignments ──────────────────────────────────────────────
      final selfField = isChw ? 'chw_id' : 'mother_id';
      final otherField = isChw ? 'mother_id' : 'chw_id';
      final direct = await db
          .collection('chw_assignments')
          .where(selfField, isEqualTo: myId)
          .get();
      for (final d in direct.docs) {
        if (d.data()['is_active'] == false) continue;
        final id = d.data()[otherField] as String?;
        if (id != null) otherIds.add(id);
      }

      if (!isChw) {
        // ── 2. Mother → CHWs by zone ─────────────────────────────────────────
        final me = await db.collection('users').doc(myId).get();
        final myDistrict =
            (me.data()?['district'] as String?)?.toLowerCase().trim();
        final myUpazila =
            (me.data()?['upazila'] as String?)?.toLowerCase().trim();

        if (myDistrict != null && myDistrict.isNotEmpty) {
          final areas =
              await db.collection('areas').where('is_active', isEqualTo: true).get();
          for (final a in areas.docs) {
            final locs = (a.data()['locations'] as List? ?? []);
            final inZone = locs.any((l) {
              final m = Map<String, dynamic>.from(l as Map);
              final d = (m['district'] as String?)?.toLowerCase().trim();
              final u = (m['upazila'] as String?)?.toLowerCase().trim();
              if (d == null || d != myDistrict) return false;
              if (u != null && u.isNotEmpty && myUpazila != null && myUpazila.isNotEmpty) {
                return u == myUpazila;
              }
              return true;
            });
            if (!inZone) continue;
            final caa = await db
                .collection('chw_area_assignments')
                .where('area_id', isEqualTo: a.id)
                .get();
            for (final d in caa.docs) {
              if (d.data()['is_active'] == false) continue;
              final id = d.data()['chw_id'] as String?;
              if (id != null) otherIds.add(id);
            }
          }
        }
      } else {
        // ── 3. CHW → mothers by zone (areas assigned to me) ──────────────────
        final myAreas = await db
            .collection('chw_area_assignments')
            .where('chw_id', isEqualTo: myId)
            .get();
        final areaIds = myAreas.docs
            .where((d) => d.data()['is_active'] != false)
            .map((d) => d.data()['area_id'] as String?)
            .whereType<String>()
            .toList();
        for (final areaId in areaIds) {
          final areaDoc = await db.collection('areas').doc(areaId).get();
          final locs = (areaDoc.data()?['locations'] as List? ?? []);
          for (final l in locs) {
            final m = Map<String, dynamic>.from(l as Map);
            final district = m['district'] as String?;
            if (district == null || district.isEmpty) continue;
            final upazila = (m['upazila'] as String?)?.toLowerCase().trim();
            // Single-field equality avoids composite-index requirements.
            final q = await db
                .collection('users')
                .where('district', isEqualTo: district)
                .get();
            for (final ud in q.docs) {
              final data = ud.data();
              final role = (data['role'] ?? data['role_id'])?.toString();
              if (role != 'mother' && role != 'guardian') continue;
              final uUpa = (data['upazila'] as String?)?.toLowerCase().trim();
              if (upazila == null || upazila.isEmpty || uUpa == upazila) {
                otherIds.add(ud.id);
              }
            }
          }
        }
      }

      otherIds.remove(myId);

      // ── 4. Resolve names ───────────────────────────────────────────────────
      final contacts = <ChatContact>[];
      for (final id in otherIds) {
        final userDoc = await db.collection('users').doc(id).get();
        final data = userDoc.data();
        final name = (data?['full_name'] as String?) ??
            (isChw ? 'অভিভাবক' : 'স্বাস্থ্যকর্মী');
        // Stable role KEY (not a localized label) so the UI's permission and
        // icon logic works. Fall back to the expected counterpart role.
        final roleKey = (data?['role'] ?? data?['role_id'])?.toString() ??
            (isChw ? 'mother' : 'chw');
        contacts.add(ChatContact(id: id, name: name, role: roleKey));
      }
      return contacts;
    } catch (e) {
      debugPrint('fetchContacts error: $e');
      return [];
    }
  }

  void unsubscribe() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    unsubscribe();
    super.dispose();
  }
}
