import 'dart:async';
import '../models/role_definition.dart';
import 'firestore_client.dart';
import 'cache/local_cache.dart';
import '../utils/constants.dart';

/// Loads [RoleDefinition]s from Firestore with intelligent cache fallback.
///
/// **Performance contract:**
/// - Cache hit: <5ms (SharedPreferences in-memory read)
/// - Firestore hit: <3s with retry + timeout
/// - Offline: returns stale cache with warning via [onStaleCache] callback
///
/// **Data flow:**
/// 1. Check local cache → if valid (< 24h), return immediately
/// 2. If cache stale/missing, fetch from Firestore `roles` collection
/// 3. On success, update cache + return fresh data
/// 4. On failure (offline/timeout), return stale cache if available
class RoleService {
  final FirestoreClient _firestore;
  final LocalCache _cache;

  /// Called when data is served from stale cache (> 24h old).
  final void Function(String message)? onStaleCache;

  /// Called when Firestore fetch fails.
  final void Function(String error)? onError;

  static const _collection = 'roles';
  static const _usersCollection = 'users';
  static const _cacheKey = 'roles';

  RoleService({
    required FirestoreClient firestore,
    required LocalCache cache,
    this.onStaleCache,
    this.onError,
  })  : _firestore = firestore,
        _cache = cache;

  // ── Public API ──────────────────────────────────────────────────────────

  /// Returns all active roles.
  ///
  /// Tries cache first; falls back to Firestore. Returns empty list on
  /// total failure (no cache + no network).
  Future<List<RoleDefinition>> getRoles() async {
    // 1. Try cache
    final cached = await _loadFromCache();
    final isCacheValid = await _cache.isCacheValid(_cacheKey);

    if (cached.isNotEmpty && isCacheValid) {
      return cached;
    }

    // 2. Cache stale or empty → fetch from Firestore
    try {
      final roles = await _fetchFromFirestore();
      await _saveToCache(roles);

      if (cached.isNotEmpty && !isCacheValid) {
        onStaleCache?.call(kErrorMessages['stale_cache']!);
      }

      return roles;
    } catch (e) {
      onError?.call('${kErrorMessages['firestore_timeout']} $e');

      // 3. Return stale cache if available
      if (cached.isNotEmpty) {
        return cached;
      }

      return [];
    }
  }

  /// Returns a single role by ID, or `null` if not found.
  Future<RoleDefinition?> getRoleById(String roleId) async {
    final roles = await getRoles();
    try {
      return roles.firstWhere((r) => r.roleId == roleId);
    } on StateError {
      return null;
    }
  }

  /// Returns all active roles sorted by display name.
  ///
  /// Uses cache-first strategy. Falls back to cache on Firestore failure.
  Future<List<RoleDefinition>> getAllActiveRoles() async {
    try {
      final roles = await getRoles();
      final active = roles.where((r) => r.isActive).toList()
        ..sort((a, b) => a.displayName.compareTo(b.displayName));
      return active;
    } catch (e) {
      onError?.call('Failed to get active roles: $e');
      final cached = await _loadFromCache();
      return cached.where((r) => r.isActive).toList()
        ..sort((a, b) => a.displayName.compareTo(b.displayName));
    }
  }

  /// Checks if a role with [roleId] exists and is active.
  ///
  /// Returns `false` if the role doesn't exist or is inactive.
  Future<bool> roleExists(String roleId) async {
    try {
      final role = await getRoleById(roleId);
      return role?.isActive ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Validates that [userId] has exactly one role assigned.
  ///
  /// Queries the `users` collection to count roles. Returns `true` only
  /// if the user has exactly 1 role. Returns `false` on any error.
  Future<bool> validateUserHasExactlyOneRole(String userId) async {
    try {
      final result = await _firestore
          .query(_usersCollection, field: 'uid', value: userId)
          .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

      if (result.docs.isEmpty) return false;

      final userDoc = result.docs.first;
      final roles = userDoc['roles'] as List<dynamic>?;
      return roles != null && roles.length == 1;
    } catch (e) {
      onError?.call('Failed to validate user roles: $e');
      return false;
    }
  }

  /// Returns a real-time stream of all active roles.
  ///
  /// Listens to Firestore `roles` collection and updates cache on each
  /// snapshot. Falls back to cache if Firestore stream errors.
  Stream<List<RoleDefinition>> watchRoles() {
    final controller = StreamController<List<RoleDefinition>>();

    final subscription = _firestore
        .watch(_collection, field: 'is_active', value: true)
        .listen(
      (docs) {
        final roles = docs
            .map((doc) => RoleDefinition.fromFirestore(doc))
            .toList();

        // Update cache in background
        _saveToCache(roles);

        controller.add(roles);
      },
      onError: (Object error) {
        onError?.call('${kErrorMessages['role_load_failed']} $error');

        // Fallback: emit cached data
        _loadFromCache().then((cached) {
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

  // ── Firestore ───────────────────────────────────────────────────────────

  /// Fetches roles from Firestore with retry + timeout.
  Future<List<RoleDefinition>> _fetchFromFirestore() async {
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        final result = await _firestore
            .query(_collection, field: 'is_active', value: true)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

        return result.docs
            .map((doc) => RoleDefinition.fromFirestore(doc))
            .toList();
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

  Future<List<RoleDefinition>> _loadFromCache() async {
    final raw = await _cache.getRoles();
    return raw
        .map((item) =>
            RoleDefinition.fromFirestore(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveToCache(List<RoleDefinition> roles) async {
    final jsonList = roles.map((r) => r.toFirestore()).toList();
    await _cache.saveRoles(jsonList);
  }
}
