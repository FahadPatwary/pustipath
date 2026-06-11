// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/enums.dart';
import '../services/firestore_client.dart';
import '../services/cache/shared_prefs_cache.dart';
import '../services/role_service.dart';
import '../services/permission_service.dart';
import '../services/feature_flag_service.dart';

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

  // ── RoleService ──────────────────────────────────────────────────────────

  group('RoleService', () {
    test('getRoles fetches from Firestore when cache is empty', () async {
      final fakeFirestore = FakeFirestoreClient({
        'roles': [
          {
            'role_id': 'chw',
            'display_name': 'Community Health Worker',
            'description': 'Field worker',
            'is_active': true,
          },
          {
            'role_id': 'supervisor',
            'display_name': 'Supervisor',
            'description': 'Supervises CHWs',
            'is_active': true,
          },
        ],
      });

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final roles = await service.getRoles();
      expect(roles.length, 2);
      expect(roles[0].roleId, 'chw');
      expect(roles[1].roleId, 'supervisor');
    });

    test('getRoleById returns correct role', () async {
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

      final role = await service.getRoleById('chw');
      expect(role, isNotNull);
      expect(role!.roleId, 'chw');
      expect(role.displayName, 'CHW');
    });

    test('getRoleById returns null for unknown role', () async {
      final fakeFirestore = FakeFirestoreClient({'roles': []});

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final role = await service.getRoleById('nonexistent');
      expect(role, isNull);
    });

    test('getRoles returns cached data on second call', () async {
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

      // First call → fetches from Firestore + caches
      final roles1 = await service.getRoles();
      expect(roles1.length, 1);

      // Verify cache was populated
      expect(await cache.isCacheValid('roles'), true);
      final cached = await cache.getRoles();
      expect(cached.length, 1);
      expect(cached[0]['role_id'], 'chw');
    });

    test('getRoles returns stale cache on Firestore failure', () async {
      // Pre-populate cache
      await cache.saveRoles([
        {
          'role_id': 'cached_role',
          'display_name': 'Cached',
          'description': 'From cache',
          'is_active': true,
        }
      ]);

      // Make cache stale by backdating the timestamp (>24h ago)
      final staleTimestamp =
          DateTime.now().millisecondsSinceEpoch - (25 * 60 * 60 * 1000);
      await cache.prefs.setInt('cache_roles_timestamp', staleTimestamp);

      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);
      String? capturedError;

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
        onError: (e) => capturedError = e,
      );

      final roles = await service.getRoles();
      expect(roles.length, 1);
      expect(roles[0].roleId, 'cached_role');
      expect(capturedError, isNotNull);
    });

    test('getRoles returns empty list on total failure', () async {
      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);

      final service = RoleService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final roles = await service.getRoles();
      expect(roles, isEmpty);
    });

    test('watchRoles emits roles from Firestore stream', () async {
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

      final roles = await service.watchRoles().first;
      expect(roles.length, 1);
      expect(roles[0].roleId, 'chw');
    });
  });

  // ── PermissionService ────────────────────────────────────────────────────

  group('PermissionService', () {
    test('hasPermission returns false when no permissions loaded', () {
      final service = PermissionService(
        firestore: FakeFirestoreClient({}),
        cache: cache,
      );

      expect(service.hasPermission('view_children'), false);
      expect(service.permissions, isEmpty);
      expect(service.currentRoleId, isNull);
    });

    test('hasPermissionFor returns false when empty', () {
      final service = PermissionService(
        firestore: FakeFirestoreClient({}),
        cache: cache,
      );

      expect(
        service.hasPermissionFor(
          action: PermissionAction.view,
          resourceType: 'child',
        ),
        false,
      );
    });

    test('loadPermissions fetches from Firestore', () async {
      final fakeFirestore = FakeFirestoreClient({
        'role_permissions': [
          {
            'role_id': 'chw',
            'permission_id': 'view_children',
            'resource_type': 'child',
            'action': 'view',
            'display_name': 'View Children',
            'description': 'Can view',
          },
          {
            'role_id': 'chw',
            'permission_id': 'edit_children',
            'resource_type': 'child',
            'action': 'edit',
            'display_name': 'Edit Children',
            'description': 'Can edit',
          },
        ],
      });

      final service = PermissionService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadPermissions('chw');

      expect(service.currentRoleId, 'chw');
      expect(service.permissions.length, 2);
      expect(service.hasPermission('view_children'), true);
      expect(service.hasPermission('edit_children'), true);
      expect(service.hasPermission('delete_children'), false);
    });

    test('hasPermissionFor works after loading', () async {
      final fakeFirestore = FakeFirestoreClient({
        'role_permissions': [
          {
            'role_id': 'supervisor',
            'permission_id': 'view_children',
            'resource_type': 'child',
            'action': 'view',
            'display_name': 'View',
            'description': 'View',
          },
          {
            'role_id': 'supervisor',
            'permission_id': 'approve_records',
            'resource_type': 'health_record',
            'action': 'approve',
            'display_name': 'Approve',
            'description': 'Approve',
          },
        ],
      });

      final service = PermissionService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadPermissions('supervisor');

      expect(
        service.hasPermissionFor(
          action: PermissionAction.view,
          resourceType: 'child',
        ),
        true,
      );
      expect(
        service.hasPermissionFor(
          action: PermissionAction.approve,
          resourceType: 'health_record',
        ),
        true,
      );
      expect(
        service.hasPermissionFor(
          action: PermissionAction.delete,
          resourceType: 'child',
        ),
        false,
      );
    });

    test('loadPermissions falls back to stale cache on failure', () async {
      // Pre-populate cache
      await cache.savePermissions([
        {
          'permission_id': 'cached_perm',
          'resource_type': 'test',
          'action': 'view',
          'display_name': 'Cached',
          'description': 'From cache',
        }
      ]);

      final service = PermissionService(
        firestore: FakeFirestoreClient({}, shouldThrow: true),
        cache: cache,
      );

      await service.loadPermissions('chw');

      expect(service.hasPermission('cached_perm'), true);
    });

    test('clearPermissions resets state', () async {
      final fakeFirestore = FakeFirestoreClient({
        'role_permissions': [
          {
            'role_id': 'chw',
            'permission_id': 'view_children',
            'resource_type': 'child',
            'action': 'view',
            'display_name': 'View',
            'description': 'View',
          },
        ],
      });

      final service = PermissionService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadPermissions('chw');
      expect(service.permissions.length, 1);

      service.clearPermissions();
      expect(service.permissions, isEmpty);
      expect(service.currentRoleId, isNull);
      expect(service.hasPermission('view_children'), false);
    });

    test('loadPermissions with all action types', () async {
      final actions = ['view', 'create', 'edit', 'delete', 'approve', 'export'];
      final perms = actions
          .map((a) => {
                'role_id': 'chw',
                'permission_id': 'test_$a',
                'resource_type': 'test',
                'action': a,
                'display_name': 'Test $a',
                'description': 'Test',
              })
          .toList();

      final fakeFirestore = FakeFirestoreClient({
        'role_permissions': perms,
      });

      final service = PermissionService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadPermissions('chw');

      expect(service.permissions.length, 6);
      for (final action in PermissionAction.values) {
        expect(
          service.hasPermissionFor(
            action: action,
            resourceType: 'test',
          ),
          true,
          reason: 'Should have ${action.name} permission',
        );
      }
    });
  });

  // ── FeatureFlagService ───────────────────────────────────────────────────

  group('FeatureFlagService', () {
    test('isFeatureEnabled returns false when no flags loaded', () {
      final service = FeatureFlagService(
        firestore: FakeFirestoreClient({}),
        cache: cache,
      );

      expect(service.isFeatureEnabled('view_children'), false);
      expect(service.flags, isEmpty);
    });

    test('isFeatureEnabledForRole returns false when empty', () {
      final service = FeatureFlagService(
        firestore: FakeFirestoreClient({}),
        cache: cache,
      );

      expect(service.isFeatureEnabledForRole('view_children', 'chw'), false);
    });

    test('loadFeatureFlags fetches from Firestore', () async {
      final fakeFirestore = FakeFirestoreClient({
        'feature_flags': [
          {
            'feature_id': 'view_children',
            'display_name': 'View Children',
            'description': 'View',
            'is_enabled': true,
            'rollout_percentage': 100,
          },
          {
            'feature_id': 'export_data',
            'display_name': 'Export',
            'description': 'Export',
            'is_enabled': false,
            'rollout_percentage': 0,
          },
        ],
      });

      final service = FeatureFlagService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadFeatureFlags();

      expect(service.flags.length, 2);
      expect(service.isFeatureEnabled('view_children'), true);
      expect(service.isFeatureEnabled('export_data'), false);
      expect(service.isFeatureEnabled('nonexistent'), false);
    });

    test('isFeatureEnabledForRole uses role mapping override', () async {
      final fakeFirestore = FakeFirestoreClient({
        'feature_flags': [
          {
            'feature_id': 'view_children',
            'display_name': 'View',
            'description': 'View',
            'is_enabled': true,
            'rollout_percentage': 100,
          },
        ],
        'role_feature_mappings': [
          {
            'mapping_id': 'm1',
            'role_id': 'chw',
            'feature_id': 'view_children',
            'is_enabled': false,
          },
        ],
      });

      final service = FeatureFlagService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadFeatureFlags();
      await service.loadRoleMappings('chw');

      // Global is enabled, but role override disables it
      expect(service.isFeatureEnabled('view_children'), true);
      expect(service.isFeatureEnabledForRole('view_children', 'chw'), false);

      // For a role without override, falls back to global
      expect(
          service.isFeatureEnabledForRole('view_children', 'supervisor'), true);
    });

    test('loadFeatureFlags falls back to cache on failure', () async {
      await cache.saveFeatureFlags([
        {
          'feature_id': 'cached_feature',
          'display_name': 'Cached',
          'description': 'From cache',
          'is_enabled': true,
          'rollout_percentage': 100,
        }
      ]);

      final service = FeatureFlagService(
        firestore: FakeFirestoreClient({}, shouldThrow: true),
        cache: cache,
      );

      await service.loadFeatureFlags();

      expect(service.flags.length, 1);
      expect(service.isFeatureEnabled('cached_feature'), true);
    });

    test('clear resets all state', () async {
      final fakeFirestore = FakeFirestoreClient({
        'feature_flags': [
          {
            'feature_id': 'test',
            'display_name': 'Test',
            'description': 'Test',
            'is_enabled': true,
            'rollout_percentage': 100,
          },
        ],
      });

      final service = FeatureFlagService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadFeatureFlags();
      expect(service.flags.length, 1);

      service.clear();
      expect(service.flags, isEmpty);
      expect(service.isFeatureEnabled('test'), false);
    });

    test('isFeatureEnabled returns false for zero rollout', () async {
      final fakeFirestore = FakeFirestoreClient({
        'feature_flags': [
          {
            'feature_id': 'limited',
            'display_name': 'Limited',
            'description': 'Limited',
            'is_enabled': true,
            'rollout_percentage': 0,
          },
        ],
      });

      final service = FeatureFlagService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadFeatureFlags();
      expect(service.isFeatureEnabled('limited'), false);
    });
  });

  // ── RoleService + Cache Integration ──────────────────────────────────────

  group('RoleService + Cache Integration', () {
    test('roles are cached after Firestore fetch', () async {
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

      await service.getRoles();

      // Verify cache was populated
      expect(await cache.isCacheValid('roles'), true);
      final cached = await cache.getRoles();
      expect(cached.length, 1);
      expect(cached[0]['role_id'], 'chw');
    });

    test('permissions are cached after Firestore fetch', () async {
      final fakeFirestore = FakeFirestoreClient({
        'role_permissions': [
          {
            'role_id': 'chw',
            'permission_id': 'view_children',
            'resource_type': 'child',
            'action': 'view',
            'display_name': 'View',
            'description': 'View',
          },
        ],
      });

      final service = PermissionService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadPermissions('chw');

      expect(await cache.isCacheValid('permissions'), true);
      final cached = await cache.getPermissions();
      expect(cached.length, 1);
    });

    test('feature flags are cached after Firestore fetch', () async {
      final fakeFirestore = FakeFirestoreClient({
        'feature_flags': [
          {
            'feature_id': 'test',
            'display_name': 'Test',
            'description': 'Test',
            'is_enabled': true,
            'rollout_percentage': 100,
          },
        ],
      });

      final service = FeatureFlagService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.loadFeatureFlags();

      expect(await cache.isCacheValid('feature_flags'), true);
      final cached = await cache.getFeatureFlags();
      expect(cached.length, 1);
    });
  });
}
