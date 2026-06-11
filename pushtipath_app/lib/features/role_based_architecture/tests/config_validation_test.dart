// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dashboard_config.dart';
import '../models/permission.dart';
import '../models/feature_flag.dart';
import '../models/enums.dart';
import '../services/firestore_client.dart';
import '../services/cache/shared_prefs_cache.dart';
import '../services/config_service.dart';
import '../utils/config_validator.dart';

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
  // ── ConfigValidator: DashboardConfig ──────────────────────────────────

  group('ConfigValidator - DashboardConfig', () {
    test('valid config passes validation', () {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard',
        components: [
          const ComponentConfig(
            componentId: 'hero_1',
            type: ComponentType.heroCard,
            position: 0,
            data: {},
          ),
          const ComponentConfig(
            componentId: 'stats_1',
            type: ComponentType.statCard,
            position: 1,
            data: {},
          ),
        ],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      // Should not throw
      ConfigValidator.validateDashboardConfig(config);
    });

    test('missing dashboard_id throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: '',
        roleId: 'chw',
        displayName: 'CHW Dashboard',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateDashboardConfig(config),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('dashboard_id'),
        )),
      );
    });

    test('empty components allowed', () {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_empty',
        roleId: 'chw',
        displayName: 'Empty Dashboard',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      // Should not throw — empty components is valid
      ConfigValidator.validateDashboardConfig(config);
    });

    test('duplicate component positions throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_dup',
        roleId: 'chw',
        displayName: 'Dup Dashboard',
        components: [
          const ComponentConfig(
            componentId: 'a',
            type: ComponentType.heroCard,
            position: 0,
            data: {},
          ),
          const ComponentConfig(
            componentId: 'b',
            type: ComponentType.statCard,
            position: 0, // duplicate!
            data: {},
          ),
        ],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateDashboardConfig(config),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('Duplicate position'),
        )),
      );
    });

    test('non-sequential positions throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_gap',
        roleId: 'chw',
        displayName: 'Gap Dashboard',
        components: [
          const ComponentConfig(
            componentId: 'a',
            type: ComponentType.heroCard,
            position: 0,
            data: {},
          ),
          const ComponentConfig(
            componentId: 'b',
            type: ComponentType.statCard,
            position: 2, // gap! should be 1
            data: {},
          ),
        ],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateDashboardConfig(config),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('sequential'),
        )),
      );
    });

    test('missing role_id throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_test',
        roleId: '',
        displayName: 'Test Dashboard',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateDashboardConfig(config),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('role_id'),
        )),
      );
    });
  });

  // ── ConfigValidator: Permission ───────────────────────────────────────

  group('ConfigValidator - Permission', () {
    test('valid permission passes', () {
      const permission = Permission(
        permissionId: 'view_children',
        resourceType: 'child',
        action: PermissionAction.view,
        displayName: 'View Children',
        description: 'Can view',
      );

      // Should not throw
      ConfigValidator.validatePermission(permission);
    });

    test('empty permission_id throws ValidationException', () {
      const permission = Permission(
        permissionId: '',
        resourceType: 'child',
        action: PermissionAction.view,
        displayName: 'View',
        description: 'View',
      );

      expect(
        () => ConfigValidator.validatePermission(permission),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('permission_id'),
        )),
      );
    });

    test('empty resource_type throws ValidationException', () {
      const permission = Permission(
        permissionId: 'test',
        resourceType: '',
        action: PermissionAction.view,
        displayName: 'Test',
        description: 'Test',
      );

      expect(
        () => ConfigValidator.validatePermission(permission),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('resource_type'),
        )),
      );
    });
  });

  // ── ConfigValidator: FeatureFlag ──────────────────────────────────────

  group('ConfigValidator - FeatureFlag', () {
    test('valid flag passes', () {
      final now = DateTime(2026, 6, 1);
      final flag = FeatureFlag(
        featureId: 'view_children',
        displayName: 'View Children',
        description: 'Can view',
        isEnabled: true,
        rolloutPercentage: 50,
        createdAt: now,
        updatedAt: now,
      );

      // Should not throw
      ConfigValidator.validateFeatureFlag(flag);
    });

    test('rollout < 0 throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final flag = FeatureFlag(
        featureId: 'test',
        displayName: 'Test',
        description: 'Test',
        isEnabled: true,
        rolloutPercentage: -1,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateFeatureFlag(flag),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('rollout_percentage'),
        )),
      );
    });

    test('rollout > 100 throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final flag = FeatureFlag(
        featureId: 'test',
        displayName: 'Test',
        description: 'Test',
        isEnabled: true,
        rolloutPercentage: 101,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateFeatureFlag(flag),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('rollout_percentage'),
        )),
      );
    });

    test('future timestamp throws ValidationException', () {
      final future = DateTime(2099, 12, 31);
      final flag = FeatureFlag(
        featureId: 'test',
        displayName: 'Test',
        description: 'Test',
        isEnabled: true,
        rolloutPercentage: 50,
        createdAt: future,
        updatedAt: future,
      );

      expect(
        () => ConfigValidator.validateFeatureFlag(flag),
        throwsA(isA<ValidationException>()),
      );
    });

    test('empty feature_id throws ValidationException', () {
      final now = DateTime(2026, 6, 1);
      final flag = FeatureFlag(
        featureId: '',
        displayName: 'Test',
        description: 'Test',
        isEnabled: true,
        rolloutPercentage: 50,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => ConfigValidator.validateFeatureFlag(flag),
        throwsA(isA<ValidationException>().having(
          (e) => e.message,
          'message',
          contains('feature_id'),
        )),
      );
    });
  });

  // ── Config Versioning ─────────────────────────────────────────────────

  group('Config Versioning', () {
    late SharedPreferencesCache cache;
    late ConfigService service;

    setUp(() async {
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      cache = SharedPreferencesCache(prefs);
      service = ConfigService(
        firestore: FakeFirestoreClient({}),
        cache: cache,
      );
    });

    test('version increments on update', () async {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      await service.updateDashboardConfig(config);

      // Version should have incremented to 2
      final cached = await cache.getDashboardConfig();
      expect(cached, isNotNull);
      expect(cached['version'], 2);
    });

    test('version history tracked', () async {
      final now = DateTime(2026, 6, 1);

      // Create and update 3 times
      var config = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      // v1 → v2
      await service.updateDashboardConfig(config);

      // Read back the cached v2 to update to v3
      final cached2 = await cache.getDashboardConfig();
      config = DashboardConfig.fromFirestore(cached2 as Map<String, dynamic>);

      // v2 → v3
      await service.updateDashboardConfig(config);

      final history = await service.getVersionHistory('dashboard_chw');
      expect(history.length, 2); // v1 and v2 stored (v3 is current)
      // Sorted newest-first
      expect(history[0].version, 2);
      expect(history[1].version, 1);
    });

    test('rollback restores old version', () async {
      final now = DateTime(2026, 6, 1);
      final config = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard v1',
        components: [
          const ComponentConfig(
            componentId: 'hero_1',
            type: ComponentType.heroCard,
            position: 0,
            data: {'title': 'V1'},
          ),
        ],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      // v1 → v2 (v1 stored in history)
      await service.updateDashboardConfig(config);

      // Rollback to v1
      await service.rollbackDashboardConfig('dashboard_chw', 1);

      final cached = await cache.getDashboardConfig();
      expect(cached, isNotNull);
      expect(cached['version'], 1);
      expect(cached['display_name'], 'CHW Dashboard v1');
    });

    test('version history limited to 5', () async {
      final now = DateTime(2026, 6, 1);

      // Create config and update 7 times to build history
      var config = DashboardConfig(
        dashboardId: 'dashboard_test',
        roleId: 'test',
        displayName: 'Test',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      for (var i = 0; i < 7; i++) {
        await service.updateDashboardConfig(config);
        final cached = await cache.getDashboardConfig();
        config =
            DashboardConfig.fromFirestore(cached as Map<String, dynamic>);
      }

      final history = await service.getVersionHistory('dashboard_test');
      expect(history.length, 5); // max 5 versions stored
    });
  });
}
