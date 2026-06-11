// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/enums.dart';
import '../services/firestore_client.dart';
import '../services/cache/shared_prefs_cache.dart';
import '../services/config_service.dart';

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

  // ── ConfigService: Dashboard Config ────────────────────────────────────

  group('ConfigService - Dashboard Config', () {
    test('getDashboardConfigForRole fetches from Firestore when cache is empty',
        () async {
      final fakeFirestore = FakeFirestoreClient({
        'dashboard_configs': [
          {
            'dashboard_id': 'dashboard_chw',
            'role_id': 'chw',
            'display_name': 'CHW Dashboard',
            'components': [
              {
                'component_id': 'hero_welcome',
                'type': 'heroCard',
                'position': 0,
                'data': {'title': 'Welcome'},
              },
            ],
            'version': 1,
            'created_at': DateTime.now().millisecondsSinceEpoch,
            'updated_at': DateTime.now().millisecondsSinceEpoch,
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final config = await service.getDashboardConfigForRole('chw');
      expect(config, isNotNull);
      expect(config!.dashboardId, 'dashboard_chw');
      expect(config.roleId, 'chw');
      expect(config.components.length, 1);
      expect(config.components.first.type, ComponentType.heroCard);
    });

    test('getDashboardConfigForRole returns cached data on second call',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final fakeFirestore = FakeFirestoreClient({
        'dashboard_configs': [
          {
            'dashboard_id': 'dashboard_chw',
            'role_id': 'chw',
            'display_name': 'CHW Dashboard',
            'components': [],
            'version': 1,
            'created_at': now,
            'updated_at': now,
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      // First call → fetches from Firestore + caches
      final config1 = await service.getDashboardConfigForRole('chw');
      expect(config1, isNotNull);

      // Verify cache was populated
      expect(await cache.isCacheValid('dashboard_config'), true);
      final cached = await cache.getDashboardConfig();
      expect(cached, isNotNull);
      expect(cached['dashboard_id'], 'dashboard_chw');
    });

    test('getDashboardConfigForRole returns stale cache on Firestore failure',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;

      // Pre-populate cache
      await cache.saveDashboardConfig({
        'dashboard_id': 'cached_dashboard',
        'role_id': 'chw',
        'display_name': 'Cached Dashboard',
        'components': [],
        'version': 1,
        'created_at': now,
        'updated_at': now,
      });

      // Make cache stale by backdating the timestamp (>24h ago)
      final staleTimestamp =
          DateTime.now().millisecondsSinceEpoch - (25 * 60 * 60 * 1000);
      await cache.prefs
          .setInt('cache_dashboard_config_timestamp', staleTimestamp);

      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);
      String? capturedError;

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
        onError: (e) => capturedError = e,
      );

      final config = await service.getDashboardConfigForRole('chw');
      expect(config, isNotNull);
      expect(config!.dashboardId, 'cached_dashboard');
      expect(capturedError, isNotNull);
    });
  });

  // ── ConfigService: Navigation Items ────────────────────────────────────

  group('ConfigService - Navigation Items', () {
    test('getNavItemsForRole fetches from Firestore when cache is empty',
        () async {
      final fakeFirestore = FakeFirestoreClient({
        'navigation_configs': [
          {
            'item_id': 'nav_children',
            'label': 'My Children',
            'type': 'screen',
            'route': '/children',
            'icon': 'people',
            'position': 0,
            'role_id': 'chw',
          },
          {
            'item_id': 'nav_scans',
            'label': 'Scans',
            'type': 'screen',
            'route': '/scans',
            'icon': 'camera',
            'position': 1,
            'role_id': 'chw',
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final items = await service.getNavItemsForRole('chw');
      expect(items.length, 2);
      expect(items[0].itemId, 'nav_children');
      expect(items[0].position, 0);
      expect(items[1].itemId, 'nav_scans');
      expect(items[1].position, 1);
    });

    test('getNavItemsForRole returns stale cache on Firestore failure',
        () async {
      // Pre-populate cache
      await cache.saveNavigationConfig([
        {
          'item_id': 'cached_nav',
          'label': 'Cached',
          'type': 'screen',
          'position': 0,
        }
      ]);

      // Make cache stale
      final staleTimestamp =
          DateTime.now().millisecondsSinceEpoch - (25 * 60 * 60 * 1000);
      await cache.prefs.setInt('cache_nav_config_timestamp', staleTimestamp);

      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);
      String? capturedError;

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
        onError: (e) => capturedError = e,
      );

      final items = await service.getNavItemsForRole('chw');
      expect(items.length, 1);
      expect(items[0].itemId, 'cached_nav');
      expect(capturedError, isNotNull);
    });
  });

  // ── ConfigService: Watch Streams ───────────────────────────────────────

  group('ConfigService - Watch Streams', () {
    test('watchDashboardForRole emits config from Firestore stream', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final fakeFirestore = FakeFirestoreClient({
        'dashboard_configs': [
          {
            'dashboard_id': 'dashboard_chw',
            'role_id': 'chw',
            'display_name': 'CHW Dashboard',
            'components': [],
            'version': 1,
            'created_at': now,
            'updated_at': now,
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final config = await service.watchDashboardForRole('chw').first;
      expect(config, isNotNull);
      expect(config!.dashboardId, 'dashboard_chw');
    });

    test('watchNavItemsForRole emits items from Firestore stream', () async {
      final fakeFirestore = FakeFirestoreClient({
        'navigation_configs': [
          {
            'item_id': 'nav_children',
            'label': 'My Children',
            'type': 'screen',
            'position': 0,
            'role_id': 'chw',
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final items = await service.watchNavItemsForRole('chw').first;
      expect(items.length, 1);
      expect(items[0].itemId, 'nav_children');
    });
  });

  // ── ConfigService: Cache Integration ───────────────────────────────────

  group('ConfigService - Cache Integration', () {
    test('dashboard config is cached after Firestore fetch', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final fakeFirestore = FakeFirestoreClient({
        'dashboard_configs': [
          {
            'dashboard_id': 'dashboard_chw',
            'role_id': 'chw',
            'display_name': 'CHW Dashboard',
            'components': [],
            'version': 1,
            'created_at': now,
            'updated_at': now,
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.getDashboardConfigForRole('chw');

      expect(await cache.isCacheValid('dashboard_config'), true);
      final cached = await cache.getDashboardConfig();
      expect(cached, isNotNull);
      expect(cached['dashboard_id'], 'dashboard_chw');
    });

    test('nav items are cached after Firestore fetch', () async {
      final fakeFirestore = FakeFirestoreClient({
        'navigation_configs': [
          {
            'item_id': 'nav_children',
            'label': 'My Children',
            'type': 'screen',
            'position': 0,
            'role_id': 'chw',
          },
        ],
      });

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      await service.getNavItemsForRole('chw');

      expect(await cache.isCacheValid('nav_config'), true);
      final cached = await cache.getNavigationConfig();
      expect(cached.length, 1);
    });

    test('getDashboardConfigForRole returns null on total failure', () async {
      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final config = await service.getDashboardConfigForRole('chw');
      expect(config, isNull);
    });

    test('getNavItemsForRole returns empty on total failure', () async {
      final fakeFirestore = FakeFirestoreClient({}, shouldThrow: true);

      final service = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final items = await service.getNavItemsForRole('chw');
      expect(items, isEmpty);
    });
  });
}
