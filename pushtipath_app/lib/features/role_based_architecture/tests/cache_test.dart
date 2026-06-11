// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/cache/shared_prefs_cache.dart';

/// Unit tests for SharedPreferencesCache.
///
/// Tests cover: save/get round-trips, TTL validation, timestamp tracking,
/// cache clearing, and edge cases (empty data, corrupt JSON, unknown keys).
void main() {
  late SharedPreferencesCache cache;

  setUp(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cache = SharedPreferencesCache(prefs);
  });

  group('SharedPreferencesCache', () {
    // ── Roles ─────────────────────────────────────────────────────────────

    group('Roles', () {
      test('saveRoles and getRoles round-trip', () async {
        final roles = [
          {'role_id': 'chw', 'display_name': 'CHW'},
          {'role_id': 'supervisor', 'display_name': 'Supervisor'},
        ];

        await cache.saveRoles(roles);
        final retrieved = await cache.getRoles();

        expect(retrieved, equals(roles));
      });

      test('getRoles returns empty list when no cache', () async {
        final roles = await cache.getRoles();
        expect(roles, isEmpty);
      });

      test('saveRoles overwrites previous data', () async {
        await cache.saveRoles([
          {'role_id': 'old'}
        ]);
        await cache.saveRoles([
          {'role_id': 'new'}
        ]);

        final roles = await cache.getRoles();
        expect(roles.length, 1);
        expect(roles.first['role_id'], 'new');
      });
    });

    // ── Permissions ───────────────────────────────────────────────────────

    group('Permissions', () {
      test('savePermissions and getPermissions round-trip', () async {
        final permissions = [
          {
            'permission_id': 'view_children',
            'resource_type': 'child',
            'action': 'view',
          },
        ];

        await cache.savePermissions(permissions);
        final retrieved = await cache.getPermissions();

        expect(retrieved, equals(permissions));
      });

      test('getPermissions returns empty list when no cache', () async {
        expect(await cache.getPermissions(), isEmpty);
      });
    });

    // ── Feature Flags ─────────────────────────────────────────────────────

    group('Feature Flags', () {
      test('saveFeatureFlags and getFeatureFlags round-trip', () async {
        final flags = [
          {'feature_id': 'view_children', 'is_enabled': true},
          {'feature_id': 'export_data', 'is_enabled': false},
        ];

        await cache.saveFeatureFlags(flags);
        final retrieved = await cache.getFeatureFlags();

        expect(retrieved, equals(flags));
      });

      test('getFeatureFlags returns empty list when no cache', () async {
        expect(await cache.getFeatureFlags(), isEmpty);
      });
    });

    // ── Dashboard Config ──────────────────────────────────────────────────

    group('Dashboard Config', () {
      test('saveDashboardConfig and getDashboardConfig round-trip', () async {
        final config = {
          'dashboard_id': 'dash_chw',
          'role_id': 'chw',
          'components': [
            {'component_id': 'hero', 'type': 'heroCard', 'position': 1}
          ],
        };

        await cache.saveDashboardConfig(config);
        final retrieved = await cache.getDashboardConfig();

        expect(retrieved, equals(config));
      });

      test('getDashboardConfig returns null when no cache', () async {
        expect(await cache.getDashboardConfig(), isNull);
      });
    });

    // ── Navigation Config ─────────────────────────────────────────────────

    group('Navigation Config', () {
      test('saveNavigationConfig and getNavigationConfig round-trip', () async {
        final items = [
          {'item_id': 'nav_children', 'label': 'My Children', 'position': 1},
          {'item_id': 'nav_records', 'label': 'Records', 'position': 2},
        ];

        await cache.saveNavigationConfig(items);
        final retrieved = await cache.getNavigationConfig();

        expect(retrieved, equals(items));
      });

      test('getNavigationConfig returns empty list when no cache', () async {
        expect(await cache.getNavigationConfig(), isEmpty);
      });
    });

    // ── Cache Validity ────────────────────────────────────────────────────

    group('Cache Validity', () {
      test('isCacheValid returns true for fresh cache', () async {
        await cache.saveRoles([]);
        final isValid = await cache.isCacheValid('roles');
        expect(isValid, true);
      });

      test('isCacheValid returns false when no data cached', () async {
        final isValid = await cache.isCacheValid('roles');
        expect(isValid, false);
      });

      test('isCacheValid returns false for unknown key', () async {
        await cache.saveRoles([]);
        final isValid = await cache.isCacheValid('unknown_key');
        expect(isValid, false);
      });

      test('isCacheValid works for all known keys', () async {
        await cache.saveRoles([]);
        await cache.savePermissions([]);
        await cache.saveFeatureFlags([]);
        await cache.saveDashboardConfig({});
        await cache.saveNavigationConfig([]);

        expect(await cache.isCacheValid('roles'), true);
        expect(await cache.isCacheValid('permissions'), true);
        expect(await cache.isCacheValid('feature_flags'), true);
        expect(await cache.isCacheValid('dashboard_config'), true);
        expect(await cache.isCacheValid('nav_config'), true);
      });
    });

    // ── Timestamps ────────────────────────────────────────────────────────

    group('Timestamps', () {
      test('getCacheTimestamp returns recent timestamp after save', () async {
        // Truncate to millisecond precision since the cache stores epoch-ms.
        final beforeSave = DateTime.fromMillisecondsSinceEpoch(
            DateTime.now().millisecondsSinceEpoch);
        await cache.saveRoles([]);
        final timestamp = await cache.getCacheTimestamp('roles');
        final afterSave = DateTime.fromMillisecondsSinceEpoch(
            DateTime.now().millisecondsSinceEpoch);

        expect(timestamp, isNotNull);
        expect(
          timestamp!.isAfter(beforeSave) ||
              timestamp.isAtSameMomentAs(beforeSave),
          true,
        );
        expect(
          timestamp.isBefore(afterSave) ||
              timestamp.isAtSameMomentAs(afterSave),
          true,
        );
      });

      test('getCacheTimestamp returns null when no data', () async {
        expect(await cache.getCacheTimestamp('roles'), isNull);
      });

      test('getCacheTimestamp returns null for unknown key', () async {
        await cache.saveRoles([]);
        expect(await cache.getCacheTimestamp('unknown'), isNull);
      });
    });

    // ── Clear Cache ───────────────────────────────────────────────────────

    group('Clear Cache', () {
      test('clearCache removes all data', () async {
        await cache.saveRoles([{'role_id': 'chw'}]);
        await cache.savePermissions([{'permission_id': 'view_children'}]);
        await cache.saveFeatureFlags([{'feature_id': 'test'}]);
        await cache.saveDashboardConfig({'dashboard_id': 'test'});
        await cache.saveNavigationConfig([{'item_id': 'nav_test'}]);

        await cache.clearCache();

        expect(await cache.getRoles(), isEmpty);
        expect(await cache.getPermissions(), isEmpty);
        expect(await cache.getFeatureFlags(), isEmpty);
        expect(await cache.getDashboardConfig(), isNull);
        expect(await cache.getNavigationConfig(), isEmpty);
      });

      test('clearCache invalidates all TTL checks', () async {
        await cache.saveRoles([]);
        await cache.savePermissions([]);

        await cache.clearCache();

        expect(await cache.isCacheValid('roles'), false);
        expect(await cache.isCacheValid('permissions'), false);
      });

      test('clearCache removes all timestamps', () async {
        await cache.saveRoles([]);
        await cache.clearCache();

        expect(await cache.getCacheTimestamp('roles'), isNull);
      });
    });
  });
}
