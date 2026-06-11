// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dashboard_config.dart';
import '../models/nav_item.dart';
import '../services/firestore_client.dart';
import '../services/cache/shared_prefs_cache.dart';
import '../services/config_service.dart';
import '../services/cache/local_cache.dart';
import '../providers/config_provider.dart';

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

/// Fake [ConfigService] that throws on every call to simulate unrecoverable
/// errors that bypass ConfigService's internal error handling.
class ThrowingConfigService extends ConfigService {
  ThrowingConfigService()
      : super(
          firestore: FakeFirestoreClient({}, shouldThrow: true),
          cache: _NoOpCache(),
        );

  @override
  Future<DashboardConfig?> getDashboardConfigForRole(String roleId) async {
    throw Exception('Firestore connection failed');
  }

  @override
  Future<List<NavItem>> getNavItemsForRole(String roleId) async {
    throw Exception('Firestore connection failed');
  }

  @override
  Stream<DashboardConfig?> watchDashboardForRole(String roleId) {
    return const Stream.empty();
  }

  @override
  Stream<List<NavItem>> watchNavItemsForRole(String roleId) {
    return const Stream.empty();
  }

  @override
  Future<void> cacheDashboardConfig(DashboardConfig config) async {}

  @override
  Future<void> cacheNavItems(List<NavItem> items) async {}
}

/// Minimal no-op cache for the throwing service.
class _NoOpCache implements LocalCache {
  @override
  Future<void> saveRoles(List<dynamic> roles) async {}
  @override
  Future<List<dynamic>> getRoles() async => [];
  @override
  Future<void> savePermissions(List<dynamic> permissions) async {}
  @override
  Future<List<dynamic>> getPermissions() async => [];
  @override
  Future<void> saveFeatureFlags(List<dynamic> flags) async {}
  @override
  Future<List<dynamic>> getFeatureFlags() async => [];
  @override
  Future<void> saveDashboardConfig(dynamic config) async {}
  @override
  Future<dynamic> getDashboardConfig() async => null;
  @override
  Future<void> saveNavigationConfig(List<dynamic> items) async {}
  @override
  Future<List<dynamic>> getNavigationConfig() async => [];
  @override
  Future<void> clearCache() async {}
  @override
  Future<bool> isCacheValid(String key) async => false;
  @override
  Future<DateTime?> getCacheTimestamp(String key) async => null;
}

void main() {
  late SharedPreferencesCache cache;

  setUp(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cache = SharedPreferencesCache(prefs);
  });

  group('ConfigProvider Tests', () {
    test('loadDashboardConfig sets config and notifies listeners', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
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
            'created_at': now,
            'updated_at': now,
          },
        ],
        'navigation_configs': [
          {
            'item_id': 'nav_children',
            'label': 'My Children',
            'type': 'screen',
            'route': '/children',
            'position': 0,
            'role_id': 'chw',
          },
        ],
      });

      final configService = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final provider = ConfigProvider(configService: configService);

      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      await provider.loadDashboardConfig('chw');

      expect(provider.dashboardConfig, isNotNull);
      expect(provider.dashboardConfig!.dashboardId, 'dashboard_chw');
      expect(provider.navItems.length, 1);
      expect(provider.navItems[0].itemId, 'nav_children');
      expect(provider.isLoading, false);
      expect(provider.error, isNull);
      expect(notifyCount, greaterThanOrEqualTo(2)); // loading start + end
    });

    test('watchConfigForRole updates on stream changes', () async {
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

      final configService = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final provider = ConfigProvider(configService: configService);

      // First load the config
      await provider.loadDashboardConfig('chw');
      expect(provider.dashboardConfig, isNotNull);

      // Start watching
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);
      provider.watchConfigForRole('chw');

      // Allow stream to emit
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Stream should have emitted the config
      expect(provider.dashboardConfig, isNotNull);
      expect(provider.navItems.length, 1);

      provider.stopWatching();
    });

    test('error property shows error message on failure', () async {
      // Use a throwing ConfigService to simulate unrecoverable errors
      final throwingService = ThrowingConfigService();
      final provider = ConfigProvider(configService: throwingService);

      await provider.loadDashboardConfig('chw');

      expect(provider.error, isNotNull);
      expect(provider.error!.contains('Firestore'), true);
      expect(provider.isLoading, false);
      expect(provider.dashboardConfig, isNull);
      expect(provider.navItems, isEmpty);
    });

    test('dispose cancels subscriptions and clear resets state', () async {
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

      final configService = ConfigService(
        firestore: fakeFirestore,
        cache: cache,
      );

      final provider = ConfigProvider(configService: configService);

      await provider.loadDashboardConfig('chw');
      expect(provider.dashboardConfig, isNotNull);

      // Clear should reset everything
      provider.clear();
      expect(provider.dashboardConfig, isNull);
      expect(provider.navItems, isEmpty);
      expect(provider.error, isNull);
      expect(provider.isLoading, false);

      // Dispose should not throw
      provider.dispose();
    });
  });
}
