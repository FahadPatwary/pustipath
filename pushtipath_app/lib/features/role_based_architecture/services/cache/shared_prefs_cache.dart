import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_cache.dart';
import '../../utils/constants.dart';

/// SharedPreferences-based implementation of [LocalCache].
///
/// Stores data as JSON strings with millisecond-epoch timestamps for TTL
/// validation. All reads are in-memory (SharedPreferences caches in RAM
/// after first load), so cache validity checks complete in <1ms.
class SharedPreferencesCache implements LocalCache {
  final SharedPreferences prefs;

  SharedPreferencesCache(this.prefs);

  // ── Cache keys ────────────────────────────────────────────────────────────

  static const _rolesKey = 'cache_roles';
  static const _rolesTimestampKey = 'cache_roles_timestamp';
  static const _permissionsKey = 'cache_permissions';
  static const _permissionsTimestampKey = 'cache_permissions_timestamp';
  static const _featureFlagsKey = 'cache_feature_flags';
  static const _featureFlagsTimestampKey = 'cache_feature_flags_timestamp';
  static const _dashboardConfigKey = 'cache_dashboard_config';
  static const _dashboardConfigTimestampKey =
      'cache_dashboard_config_timestamp';
  static const _navConfigKey = 'cache_nav_config';
  static const _navConfigTimestampKey = 'cache_nav_config_timestamp';

  // ── Roles ─────────────────────────────────────────────────────────────────

  @override
  Future<void> saveRoles(List<dynamic> roles) async {
    await prefs.setString(_rolesKey, jsonEncode(roles));
    await prefs.setInt(
        _rolesTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<List<dynamic>> getRoles() async {
    final json = prefs.getString(_rolesKey);
    if (json == null) return [];
    try {
      return jsonDecode(json) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  // ── Permissions ───────────────────────────────────────────────────────────

  @override
  Future<void> savePermissions(List<dynamic> permissions) async {
    await prefs.setString(_permissionsKey, jsonEncode(permissions));
    await prefs.setInt(
        _permissionsTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<List<dynamic>> getPermissions() async {
    final json = prefs.getString(_permissionsKey);
    if (json == null) return [];
    try {
      return jsonDecode(json) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  // ── Feature Flags ─────────────────────────────────────────────────────────

  @override
  Future<void> saveFeatureFlags(List<dynamic> flags) async {
    await prefs.setString(_featureFlagsKey, jsonEncode(flags));
    await prefs.setInt(
        _featureFlagsTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<List<dynamic>> getFeatureFlags() async {
    final json = prefs.getString(_featureFlagsKey);
    if (json == null) return [];
    try {
      return jsonDecode(json) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  // ── Dashboard Config ──────────────────────────────────────────────────────

  @override
  Future<void> saveDashboardConfig(dynamic config) async {
    await prefs.setString(_dashboardConfigKey, jsonEncode(config));
    await prefs.setInt(
        _dashboardConfigTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<dynamic> getDashboardConfig() async {
    final json = prefs.getString(_dashboardConfigKey);
    if (json == null) return null;
    try {
      return jsonDecode(json);
    } catch (_) {
      return null;
    }
  }

  // ── Navigation Config ─────────────────────────────────────────────────────

  @override
  Future<void> saveNavigationConfig(List<dynamic> items) async {
    await prefs.setString(_navConfigKey, jsonEncode(items));
    await prefs.setInt(
        _navConfigTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<List<dynamic>> getNavigationConfig() async {
    final json = prefs.getString(_navConfigKey);
    if (json == null) return [];
    try {
      return jsonDecode(json) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  // ── Cache Management ──────────────────────────────────────────────────────

  @override
  Future<void> clearCache() async {
    await Future.wait([
      prefs.remove(_rolesKey),
      prefs.remove(_rolesTimestampKey),
      prefs.remove(_permissionsKey),
      prefs.remove(_permissionsTimestampKey),
      prefs.remove(_featureFlagsKey),
      prefs.remove(_featureFlagsTimestampKey),
      prefs.remove(_dashboardConfigKey),
      prefs.remove(_dashboardConfigTimestampKey),
      prefs.remove(_navConfigKey),
      prefs.remove(_navConfigTimestampKey),
    ]);
  }

  @override
  Future<bool> isCacheValid(String key) async {
    final timestampKey = _timestampKeyFor(key);
    if (timestampKey == null) return false;

    final timestamp = prefs.getInt(timestampKey);
    if (timestamp == null) return false;

    final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;
    return cacheAge < kCacheTtlMs;
  }

  @override
  Future<DateTime?> getCacheTimestamp(String key) async {
    final timestampKey = _timestampKeyFor(key);
    if (timestampKey == null) return null;

    final timestamp = prefs.getInt(timestampKey);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Maps a logical cache key name to its timestamp SharedPreferences key.
  static String? _timestampKeyFor(String key) {
    switch (key) {
      case 'roles':
        return _rolesTimestampKey;
      case 'permissions':
        return _permissionsTimestampKey;
      case 'feature_flags':
        return _featureFlagsTimestampKey;
      case 'dashboard_config':
        return _dashboardConfigTimestampKey;
      case 'nav_config':
        return _navConfigTimestampKey;
      default:
        return null;
    }
  }
}
