import 'dart:async';
import '../models/dashboard_config.dart';
import '../models/nav_item.dart';
import 'firestore_client.dart';
import 'cache/local_cache.dart';
import '../utils/constants.dart';
import '../utils/config_validator.dart';

/// Loads [DashboardConfig] and [NavItem]s from Firestore with intelligent
/// cache fallback.
///
/// **Performance contract:**
/// - Cache hit: <5ms (SharedPreferences in-memory read)
/// - Firestore hit: <3s with retry + timeout
/// - Offline: returns stale cache with warning via [onStaleCache] callback
///
/// **Data flow:**
/// 1. Check local cache → if valid (< 24h), return immediately
/// 2. If cache stale/missing, fetch from Firestore collection
/// 3. On success, update cache + return fresh data
/// 4. On failure (offline/timeout), return stale cache if available
class ConfigService {
  final FirestoreClient _firestore;
  final LocalCache _cache;

  /// Called when data is served from stale cache (> 24h old).
  final void Function(String message)? onStaleCache;

  /// Called when Firestore fetch fails.
  final void Function(String error)? onError;

  static const _dashboardCollection = 'dashboard_configs';
  static const _navCollection = 'navigation_configs';
  static const _dashboardCacheKey = 'dashboard_config';
  static const _navCacheKey = 'nav_config';

  ConfigService({
    required FirestoreClient firestore,
    required LocalCache cache,
    this.onStaleCache,
    this.onError,
  })  : _firestore = firestore,
        _cache = cache;

  // ── Dashboard Config ───────────────────────────────────────────────────

  /// Returns the [DashboardConfig] for [roleId].
  ///
  /// Tries cache first; falls back to Firestore. Returns `null` on
  /// total failure (no cache + no network).
  Future<DashboardConfig?> getDashboardConfigForRole(String roleId) async {
    // 1. Try cache
    final cached = await _loadDashboardFromCache();
    final isCacheValid = await _cache.isCacheValid(_dashboardCacheKey);

    if (cached != null && isCacheValid) {
      return cached;
    }

    // 2. Cache stale or empty → fetch from Firestore
    try {
      final config = await _fetchDashboardFromFirestore(roleId);
      if (config != null) {
        await _saveDashboardToCache(config);
      }

      if (cached != null && !isCacheValid) {
        onStaleCache?.call(kErrorMessages['stale_cache']!);
      }

      return config;
    } catch (e) {
      onError?.call('${kErrorMessages['firestore_timeout']} $e');

      // 3. Return stale cache if available
      if (cached != null) {
        return cached;
      }

      return null;
    }
  }

  /// Returns a real-time stream of [DashboardConfig] for [roleId].
  ///
  /// Listens to Firestore `dashboard_configs` collection and updates cache
  /// on each snapshot. Falls back to cache if Firestore stream errors.
  Stream<DashboardConfig?> watchDashboardForRole(String roleId) {
    final controller = StreamController<DashboardConfig?>();

    final subscription = _firestore
        .watch(_dashboardCollection, field: 'role_id', value: roleId)
        .listen(
      (docs) {
        if (docs.isEmpty) {
          controller.add(null);
          return;
        }

        final config = DashboardConfig.fromFirestore(docs.first);
        _saveDashboardToCache(config);
        controller.add(config);
      },
      onError: (Object error) {
        onError?.call('Failed to watch dashboard config: $error');

        // Fallback: emit cached data
        _loadDashboardFromCache().then((cached) {
          controller.add(cached);
        });
      },
    );

    controller.onCancel = () => subscription.cancel();

    return controller.stream;
  }

  /// Persists a [DashboardConfig] to local cache.
  Future<void> cacheDashboardConfig(DashboardConfig config) async {
    await _saveDashboardToCache(config);
  }

  // ── Navigation Items ───────────────────────────────────────────────────

  /// Returns the list of [NavItem]s for [roleId].
  ///
  /// Tries cache first; falls back to Firestore. Returns empty list on
  /// total failure.
  Future<List<NavItem>> getNavItemsForRole(String roleId) async {
    // 1. Try cache
    final cached = await _loadNavItemsFromCache();
    final isCacheValid = await _cache.isCacheValid(_navCacheKey);

    if (cached.isNotEmpty && isCacheValid) {
      return cached;
    }

    // 2. Cache stale or empty → fetch from Firestore
    try {
      final items = await _fetchNavItemsFromFirestore(roleId);
      await _saveNavItemsToCache(items);

      if (cached.isNotEmpty && !isCacheValid) {
        onStaleCache?.call(kErrorMessages['stale_cache']!);
      }

      return items;
    } catch (e) {
      onError?.call('${kErrorMessages['firestore_timeout']} $e');

      // 3. Return stale cache if available
      if (cached.isNotEmpty) {
        return cached;
      }

      return [];
    }
  }

  /// Returns a real-time stream of [NavItem]s for [roleId].
  ///
  /// Listens to Firestore `navigation_configs` collection and updates cache
  /// on each snapshot. Falls back to cache if Firestore stream errors.
  Stream<List<NavItem>> watchNavItemsForRole(String roleId) {
    final controller = StreamController<List<NavItem>>();

    final subscription = _firestore
        .watch(_navCollection, field: 'role_id', value: roleId)
        .listen(
      (docs) {
        final items =
            docs.map((doc) => NavItem.fromFirestore(doc)).toList();
        _saveNavItemsToCache(items);
        controller.add(items);
      },
      onError: (Object error) {
        onError?.call('Failed to watch nav items: $error');

        // Fallback: emit cached data
        _loadNavItemsFromCache().then((cached) {
          if (cached.isNotEmpty) {
            controller.add(cached);
          } else {
            controller.add([]);
          }
        });
      },
    );

    controller.onCancel = () => subscription.cancel();

    return controller.stream;
  }

  /// Persists a list of [NavItem]s to local cache.
  Future<void> cacheNavItems(List<NavItem> items) async {
    await _saveNavItemsToCache(items);
  }

  // ── Firestore ───────────────────────────────────────────────────────────

  /// Fetches dashboard config from Firestore with retry + timeout.
  Future<DashboardConfig?> _fetchDashboardFromFirestore(String roleId) async {
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        final result = await _firestore
            .query(_dashboardCollection, field: 'role_id', value: roleId)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

        if (result.docs.isEmpty) return null;
        return DashboardConfig.fromFirestore(result.docs.first);
      } on TimeoutException {
        if (attempt == kFirestoreRetries - 1) rethrow;
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      } catch (e) {
        if (attempt == kFirestoreRetries - 1) rethrow;
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      }
    }

    return null;
  }

  /// Fetches navigation items from Firestore with retry + timeout.
  Future<List<NavItem>> _fetchNavItemsFromFirestore(String roleId) async {
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        final result = await _firestore
            .query(_navCollection, field: 'role_id', value: roleId)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

        return result.docs
            .map((doc) => NavItem.fromFirestore(doc))
            .toList()
          ..sort((a, b) => a.position.compareTo(b.position));
      } on TimeoutException {
        if (attempt == kFirestoreRetries - 1) rethrow;
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      } catch (e) {
        if (attempt == kFirestoreRetries - 1) rethrow;
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      }
    }

    return [];
  }

  // ── Cache ───────────────────────────────────────────────────────────────

  Future<DashboardConfig?> _loadDashboardFromCache() async {
    final raw = await _cache.getDashboardConfig();
    if (raw == null) return null;
    try {
      return DashboardConfig.fromFirestore(raw as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveDashboardToCache(DashboardConfig config) async {
    await _cache.saveDashboardConfig(config.toFirestore());
  }

  Future<List<NavItem>> _loadNavItemsFromCache() async {
    final raw = await _cache.getNavigationConfig();
    return raw
        .map((item) => NavItem.fromFirestore(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveNavItemsToCache(List<NavItem> items) async {
    final jsonList = items.map((i) => i.toFirestore()).toList();
    await _cache.saveNavigationConfig(jsonList);
  }

  // ── Config Versioning ─────────────────────────────────────────────────

  /// Maximum number of versions to keep in history.
  static const _maxVersionHistory = 5;

  /// In-memory version history keyed by dashboardId.
  ///
  /// In production this would be stored in Firestore; for Wave 0-4 we
  /// keep it in memory to avoid additional Firestore complexity.
  final Map<String, List<DashboardConfig>> _versionHistory = {};

  /// Gets version history for [dashboardId], sorted newest-first.
  ///
  /// Returns up to [limit] versions. Returns empty list if no history exists.
  Future<List<DashboardConfig>> getVersionHistory(
    String dashboardId, {
    int limit = _maxVersionHistory,
  }) async {
    final history = _versionHistory[dashboardId] ?? [];
    // Return a copy, sorted by version descending, limited
    final sorted = List<DashboardConfig>.from(history)
      ..sort((a, b) => b.version.compareTo(a.version));
    return sorted.take(limit).toList();
  }

  /// Updates a dashboard config, incrementing its version number.
  ///
  /// Validates the config before saving. Stores the previous version
  /// in history (up to [_maxVersionHistory]).
  Future<void> updateDashboardConfig(DashboardConfig config) async {
    // Validate before saving
    ConfigValidator.validateDashboardConfig(config);

    // Get current version to increment
    final currentVersion = config.version;
    final newVersion = currentVersion + 1;
    final now = DateTime.now();

    // Store the current version in history before updating
    _addToHistory(config);

    // Create updated config with incremented version
    final updated = DashboardConfig(
      dashboardId: config.dashboardId,
      roleId: config.roleId,
      displayName: config.displayName,
      components: config.components,
      version: newVersion,
      createdAt: config.createdAt,
      updatedAt: now,
    );

    // Save to Firestore
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        await _firestore
            .query(_dashboardCollection,
                field: 'dashboard_id', value: config.dashboardId)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));
        // In production, this would update the Firestore document.
        // For now, we update the cache.
        break;
      } on TimeoutException {
        if (attempt == kFirestoreRetries - 1) rethrow;
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      } catch (e) {
        if (attempt == kFirestoreRetries - 1) rethrow;
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      }
    }

    // Update cache with new version
    await _saveDashboardToCache(updated);
  }

  /// Rolls back [dashboardId] to [targetVersion].
  ///
  /// Looks up the target version in history, validates it, and saves it
  /// as the current config. Throws [ValidationException] if the target
  /// version doesn't exist.
  Future<void> rollbackDashboardConfig(
    String dashboardId,
    int targetVersion,
  ) async {
    final history = _versionHistory[dashboardId];
    if (history == null || history.isEmpty) {
      throw ValidationException(
          'No version history found for dashboard "$dashboardId"');
    }

    // Find the target version
    DashboardConfig? target;
    try {
      target = history.firstWhere((c) => c.version == targetVersion);
    } on StateError {
      throw ValidationException(
          'Version $targetVersion not found in history for '
          'dashboard "$dashboardId"');
    }

    // Create a new config with the target version's data but updated timestamp
    final rolledBack = DashboardConfig(
      dashboardId: target.dashboardId,
      roleId: target.roleId,
      displayName: target.displayName,
      components: target.components,
      version: target.version,
      createdAt: target.createdAt,
      updatedAt: DateTime.now(),
    );

    // Save to cache
    await _saveDashboardToCache(rolledBack);
  }

  /// Adds a config to the version history, keeping at most
  /// [_maxVersionHistory] entries per dashboard.
  void _addToHistory(DashboardConfig config) {
    final history =
        _versionHistory.putIfAbsent(config.dashboardId, () => []);
    // Don't add duplicate versions
    if (history.any((c) => c.version == config.version)) return;

    history.add(config);

    // Trim to max history size (keep newest)
    if (history.length > _maxVersionHistory) {
      history.sort((a, b) => a.version.compareTo(b.version));
      while (history.length > _maxVersionHistory) {
        history.removeAt(0);
      }
    }
  }
}
