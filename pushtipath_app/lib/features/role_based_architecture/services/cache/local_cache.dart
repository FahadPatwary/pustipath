/// Abstract interface for local caching of role-based architecture data.
///
/// Implementations must handle serialization/deserialization and TTL checks.
/// All methods are async to support platform-specific storage (SharedPreferences,
/// Hive, SQLite, etc.).
abstract class LocalCache {
  // ── Roles ─────────────────────────────────────────────────────────────────

  /// Persists the list of role definition maps.
  Future<void> saveRoles(List<dynamic> roles);

  /// Returns cached role definition maps, or empty list if none.
  Future<List<dynamic>> getRoles();

  // ── Permissions ───────────────────────────────────────────────────────────

  /// Persists the list of permission maps.
  Future<void> savePermissions(List<dynamic> permissions);

  /// Returns cached permission maps, or empty list if none.
  Future<List<dynamic>> getPermissions();

  // ── Feature Flags ─────────────────────────────────────────────────────────

  /// Persists the list of feature flag maps.
  Future<void> saveFeatureFlags(List<dynamic> flags);

  /// Returns cached feature flag maps, or empty list if none.
  Future<List<dynamic>> getFeatureFlags();

  // ── Dashboard Config ──────────────────────────────────────────────────────

  /// Persists a single dashboard config map.
  Future<void> saveDashboardConfig(dynamic config);

  /// Returns cached dashboard config map, or null if none.
  Future<dynamic> getDashboardConfig();

  // ── Navigation Config ─────────────────────────────────────────────────────

  /// Persists the list of navigation item maps.
  Future<void> saveNavigationConfig(List<dynamic> items);

  /// Returns cached navigation item maps, or empty list if none.
  Future<List<dynamic>> getNavigationConfig();

  // ── Cache Management ──────────────────────────────────────────────────────

  /// Removes all cached data.
  Future<void> clearCache();

  /// Returns `true` if the cache entry for [key] is within TTL.
  Future<bool> isCacheValid(String key);

  /// Returns the timestamp of the last cache write for [key], or null.
  Future<DateTime?> getCacheTimestamp(String key);
}
