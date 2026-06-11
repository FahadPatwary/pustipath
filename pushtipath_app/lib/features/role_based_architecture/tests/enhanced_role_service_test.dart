// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_client.dart';
import '../services/cache/shared_prefs_cache.dart';
import '../services/role_service.dart';

/// Fake [FirestoreClient] that returns configurable canned data.
class FakeFirestoreClient implements FirestoreClient {
  final Map<String, List<Map<String, dynamic>>> _data;
  final bool shouldThrow;

  FakeFirestoreClient(this._data, {this.shouldThrow = false});

  @override
  Future<FirestoreQueryResult> query(
    String collection, {
    String? field,
    dynamic value,
  }) async {
    if (shouldThrow) throw Exception('Firestore unavailable');

    final docs = _data[collection] ?? [];
    if (field != null && value != null) {
      final filtered = docs.where((doc) => doc[field] == value).toList();
      return FirestoreQueryResult(filtered);
    }
    return FirestoreQueryResult(docs);
  }

  @override
  Stream<List<Map<String, dynamic>>> watch(
    String collection, {
    String? field,
    dynamic value,
  }) {
    if (shouldThrow) {
      return Stream.error(Exception('Firestore unavailable'));
    }

    final docs = _data[collection] ?? [];
    if (field != null && value != null) {
      return Stream.value(
          docs.where((doc) => doc[field] == value).toList());
    }
    return Stream.value(docs);
  }
}

void main() {
  late SharedPreferencesCache cache;

  setUp(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cache = SharedPreferencesCache(prefs);
  });

  // ── Task 3.1: Enhanced RoleService Validation ─────────────────────────

  group('RoleService - validateUserHasExactlyOneRole', () {
    test('user with exactly 1 role validates true', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [
          {
            'role_id': 'chw',
            'display_name': 'CHW',
            'description': 'Worker',
            'is_active': true,
          },
        ],
        'users': [
          {
            'uid': 'user_1',
            'roles': ['chw'],
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final result = await service.validateUserHasExactlyOneRole('user_1');
      expect(result, true);
    });

    test('user with 0 roles validates false', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [],
        'users': [
          {
            'uid': 'user_2',
            'roles': <String>[],
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final result = await service.validateUserHasExactlyOneRole('user_2');
      expect(result, false);
    });

    test('user with 2 roles validates false', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [
          {
            'role_id': 'chw',
            'display_name': 'CHW',
            'description': 'Worker',
            'is_active': true,
          },
          {
            'role_id': 'supervisor',
            'display_name': 'Supervisor',
            'description': 'Supervisor',
            'is_active': true,
          },
        ],
        'users': [
          {
            'uid': 'user_3',
            'roles': ['chw', 'supervisor'],
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final result = await service.validateUserHasExactlyOneRole('user_3');
      expect(result, false);
    });

    test('nonexistent user validates false', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [],
        'users': [],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final result =
          await service.validateUserHasExactlyOneRole('nonexistent');
      expect(result, false);
    });

    test('validation returns false on Firestore failure', () async {
      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final result = await service.validateUserHasExactlyOneRole('user_1');
      expect(result, false);
    });
  });

  // ── Task 3.1: getAllActiveRoles ────────────────────────────────────────

  group('RoleService - getAllActiveRoles', () {
    test('returns only active roles sorted by display name', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [
          {
            'role_id': 'admin',
            'display_name': 'Administrator',
            'description': 'Admin',
            'is_active': true,
          },
          {
            'role_id': 'chw',
            'display_name': 'Community Health Worker',
            'description': 'Worker',
            'is_active': true,
          },
          {
            'role_id': 'inactive',
            'display_name': 'Archived Role',
            'description': 'Old role',
            'is_active': false,
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final activeRoles = await service.getAllActiveRoles();
      expect(activeRoles.length, 2);
      // Sorted by display_name: "Administrator" < "Community Health Worker"
      expect(activeRoles[0].displayName, 'Administrator');
      expect(activeRoles[1].displayName, 'Community Health Worker');
      // Verify no inactive roles
      expect(activeRoles.every((r) => r.isActive), true);
    });
  });

  // ── Task 3.1: roleExists ──────────────────────────────────────────────

  group('RoleService - roleExists', () {
    test('returns true for active role', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [
          {
            'role_id': 'chw',
            'display_name': 'CHW',
            'description': 'Worker',
            'is_active': true,
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      expect(await service.roleExists('chw'), true);
    });

    test('returns false for inactive role', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [
          {
            'role_id': 'old_role',
            'display_name': 'Old',
            'description': 'Old',
            'is_active': false,
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      expect(await service.roleExists('old_role'), false);
    });

    test('returns false for nonexistent role', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      expect(await service.roleExists('nonexistent'), false);
    });
  });
}
