import 'dart:async';
import '../models/permission.dart';
import '../models/enums.dart';
import 'firestore_client.dart';
import 'cache/local_cache.dart';
import '../utils/constants.dart';

/// Checks permissions in <50ms using an in-memory cache.
///
/// **Performance contract:**
/// - `hasPermission()` completes in <1ms (Map lookup)
/// - `loadPermissions()` from cache: <5ms
/// - `loadPermissions()` from Firestore: <3s with retry
///
/// **Data flow:**
/// 1. On init or explicit load, fetch permissions for a role
/// 2. Store in `_permissionMap` (keyed by permissionId) for O(1) lookup
/// 3. `hasPermission(permissionId)` does a single Map lookup
///
/// **Firestore schema:**
/// Collection: `role_permissions`
/// Document fields: role_id, permission_id, resource_type, action, display_name, description
class PermissionService {
  final FirestoreClient _firestore;
  final LocalCache _cache;
  final void Function(String error)? onError;

  /// In-memory permission map keyed by permissionId for O(1) lookup.
  final Map<String, Permission> _permissionMap = {};

  /// The currently loaded role ID.
  String? _currentRoleId;

  static const _collection = 'role_permissions';
  static const _cacheKey = 'permissions';

  PermissionService({
    required FirestoreClient firestore,
    required LocalCache cache,
    this.onError,
  })  : _firestore = firestore,
        _cache = cache;

  // ── Public API ──────────────────────────────────────────────────────────

  /// Returns the currently loaded role ID, or null if not loaded.
  String? get currentRoleId => _currentRoleId;

  /// Returns all loaded permissions (read-only view).
  List<Permission> get permissions => _permissionMap.values.toList();

  /// Checks if the current role has [permissionId].
  ///
  /// Completes in <1ms — single Map lookup.
  /// Returns `false` if permissions not loaded or permission not found.
  bool hasPermission(String permissionId) {
    assert(permissionId.isNotEmpty);
    return _permissionMap.containsKey(permissionId);
  }

  /// Checks if the current role has a permission with the given [action]
  /// on the given [resourceType].
  ///
  /// Completes in <1ms — iterates cached permissions (typically <20).
  bool hasPermissionFor({
    required PermissionAction action,
    required String resourceType,
  }) {
    return _permissionMap.values.any(
      (p) => p.action == action && p.resourceType == resourceType,
    );
  }

  /// Loads permissions for [roleId] into memory.
  ///
  /// Tries cache first; falls back to Firestore. After this call,
  /// [hasPermission] and [hasPermissionFor] return accurate results.
  Future<void> loadPermissions(String roleId) async {
    _currentRoleId = roleId;
    _permissionMap.clear();

    // 1. Try cache
    final cached = await _loadFromCache();
    final isCacheValid = await _cache.isCacheValid(_cacheKey);

    if (cached.isNotEmpty && isCacheValid) {
      _populateMap(cached);
      return;
    }

    // 2. Fetch from Firestore
    try {
      final permissions = await _fetchFromFirestore(roleId);
      _populateMap(permissions);
      await _saveToCache(permissions);
    } catch (e) {
      onError?.call('${kErrorMessages['permission_denied']} $e');

      // 3. Fallback to stale cache
      if (cached.isNotEmpty) {
        _populateMap(cached);
      }
    }
  }

  /// Returns a real-time stream of permissions for [roleId].
  Stream<List<Permission>> watchPermissions(String roleId) {
    final controller = StreamController<List<Permission>>();

    final subscription = _firestore
        .watch(_collection, field: 'role_id', value: roleId)
        .listen(
      (docs) {
        final permissions = docs
            .map((doc) => Permission.fromFirestore(doc))
            .toList();

        _currentRoleId = roleId;
        _populateMap(permissions);
        _saveToCache(permissions);

        controller.add(permissions);
      },
      onError: (Object error) {
        onError?.call('Permission stream error: $error');

        // Fallback to cache
        _loadFromCache().then((cached) {
          if (cached.isNotEmpty) {
            _populateMap(cached);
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

  /// Clears the in-memory permission cache.
  void clearPermissions() {
    _permissionMap.clear();
    _currentRoleId = null;
  }

  // ── Firestore ───────────────────────────────────────────────────────────

  Future<List<Permission>> _fetchFromFirestore(String roleId) async {
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        final result = await _firestore
            .query(_collection, field: 'role_id', value: roleId)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

        return result.docs
            .map((doc) => Permission.fromFirestore(doc))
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

  Future<List<Permission>> _loadFromCache() async {
    final raw = await _cache.getPermissions();
    return raw
        .map((item) => Permission.fromFirestore(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveToCache(List<Permission> permissions) async {
    final jsonList = permissions.map((p) => p.toFirestore()).toList();
    await _cache.savePermissions(jsonList);
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  void _populateMap(List<Permission> permissions) {
    _permissionMap.clear();
    for (final p in permissions) {
      _permissionMap[p.permissionId] = p;
    }
  }
}
