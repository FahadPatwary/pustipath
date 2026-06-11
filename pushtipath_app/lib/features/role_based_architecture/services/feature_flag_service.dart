import 'dart:async';
import '../models/feature_flag.dart';
import 'firestore_client.dart';
import 'cache/local_cache.dart';
import '../utils/constants.dart';

/// Manages feature flag availability with role-based overrides.
///
/// **Performance contract:**
/// - `isFeatureEnabled()` completes in <1ms (Map lookup)
/// - `isFeatureEnabledForRole()` completes in <1ms
///
/// **Data flow:**
/// 1. Load global feature flags from `feature_flags` collection
/// 2. Load role-specific mappings from `role_feature_mappings` collection
/// 3. Merge: role override takes precedence over global flag
/// 4. Store in `_flagMap` and `_roleMappingMap` for O(1) lookup
///
/// **Firestore schema:**
/// Collection: `feature_flags`
/// Fields: feature_id, display_name, description, is_enabled, rollout_percentage, created_at, updated_at
///
/// Collection: `role_feature_mappings`
/// Fields: mapping_id, role_id, feature_id, is_enabled
class FeatureFlagService {
  final FirestoreClient _firestore;
  final LocalCache _cache;
  final void Function(String error)? onError;

  /// Global feature flags keyed by featureId.
  final Map<String, FeatureFlag> _flagMap = {};

  /// Role-specific feature mappings: `{roleId: {featureId: isEnabled}}`.
  final Map<String, Map<String, bool>> _roleMappingMap = {};

  static const _flagsCollection = 'feature_flags';
  static const _mappingsCollection = 'role_feature_mappings';
  static const _cacheKey = 'feature_flags';

  FeatureFlagService({
    required FirestoreClient firestore,
    required LocalCache cache,
    this.onError,
  })  : _firestore = firestore,
        _cache = cache;

  // ── Public API ──────────────────────────────────────────────────────────

  /// Returns all loaded feature flags.
  List<FeatureFlag> get flags => _flagMap.values.toList();

  /// Checks if [featureId] is globally enabled.
  ///
  /// Returns `false` if flag not found or disabled.
  bool isFeatureEnabled(String featureId) {
    final flag = _flagMap[featureId];
    if (flag == null) return false;
    if (!flag.isEnabled) return false;

    // Check rollout percentage (simplified: always passes for 100%)
    return flag.rolloutPercentage > 0;
  }

  /// Checks if [featureId] is enabled for a specific [roleId].
  ///
  /// Role-specific override takes precedence over global flag.
  /// Returns `false` if flag not found or disabled.
  bool isFeatureEnabledForRole(String featureId, String roleId) {
    // Check role-specific override first
    final roleMap = _roleMappingMap[roleId];
    if (roleMap != null && roleMap.containsKey(featureId)) {
      return roleMap[featureId]!;
    }

    // Fall back to global flag
    return isFeatureEnabled(featureId);
  }

  /// Loads feature flags and role mappings into memory.
  ///
  /// Tries cache first; falls back to Firestore.
  Future<void> loadFeatureFlags() async {
    _flagMap.clear();

    // 1. Try cache
    final cached = await _loadFlagsFromCache();
    final isCacheValid = await _cache.isCacheValid(_cacheKey);

    if (cached.isNotEmpty && isCacheValid) {
      _populateFlagMap(cached);
      return;
    }

    // 2. Fetch from Firestore
    try {
      final flags = await _fetchFlagsFromFirestore();
      _populateFlagMap(flags);
      await _saveFlagsToCache(flags);
    } catch (e) {
      onError?.call('Failed to load feature flags: $e');

      if (cached.isNotEmpty) {
        _populateFlagMap(cached);
      }
    }
  }

  /// Loads role-specific feature mappings for [roleId].
  Future<void> loadRoleMappings(String roleId) async {
    _roleMappingMap[roleId] = {};

    try {
      final mappings = await _fetchMappingsFromFirestore(roleId);
      for (final mapping in mappings) {
        _roleMappingMap[roleId]![mapping.featureId] = mapping.isEnabled;
      }
    } catch (e) {
      onError?.call('Failed to load role mappings for $roleId: $e');
    }
  }

  /// Returns a real-time stream of all global feature flags.
  Stream<List<FeatureFlag>> watchFeatureFlags() {
    final controller = StreamController<List<FeatureFlag>>();

    final subscription = _firestore
        .watch(_flagsCollection)
        .listen(
      (docs) {
        final flags = docs
            .map((doc) => FeatureFlag.fromFirestore(doc))
            .toList();

        _populateFlagMap(flags);
        _saveFlagsToCache(flags);

        controller.add(flags);
      },
      onError: (Object error) {
        onError?.call('Feature flag stream error: $error');

        _loadFlagsFromCache().then((cached) {
          if (cached.isNotEmpty) {
            _populateFlagMap(cached);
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

  /// Returns a real-time stream of role-specific feature mappings.
  Stream<List<RoleFeatureMapping>> watchRoleMappings(String roleId) {
    final controller = StreamController<List<RoleFeatureMapping>>();

    final subscription = _firestore
        .watch(_mappingsCollection, field: 'role_id', value: roleId)
        .listen(
      (docs) {
        final mappings = docs
            .map((doc) => RoleFeatureMapping.fromFirestore(doc))
            .toList();

        _roleMappingMap[roleId] = {};
        for (final m in mappings) {
          _roleMappingMap[roleId]![m.featureId] = m.isEnabled;
        }

        controller.add(mappings);
      },
      onError: (Object error) {
        onError?.call('Role mapping stream error: $error');
        controller.add([]);
      },
    );

    controller.onCancel = () => subscription.cancel();

    return controller.stream;
  }

  /// Clears all in-memory data.
  void clear() {
    _flagMap.clear();
    _roleMappingMap.clear();
  }

  // ── Firestore ───────────────────────────────────────────────────────────

  Future<List<FeatureFlag>> _fetchFlagsFromFirestore() async {
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        final result = await _firestore
            .query(_flagsCollection)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

        return result.docs
            .map((doc) => FeatureFlag.fromFirestore(doc))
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

  Future<List<RoleFeatureMapping>> _fetchMappingsFromFirestore(
      String roleId) async {
    for (var attempt = 0; attempt < kFirestoreRetries; attempt++) {
      try {
        final result = await _firestore
            .query(_mappingsCollection, field: 'role_id', value: roleId)
            .timeout(const Duration(milliseconds: kFirestoreTimeoutMs));

        return result.docs
            .map((doc) => RoleFeatureMapping.fromFirestore(doc))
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

  Future<List<FeatureFlag>> _loadFlagsFromCache() async {
    final raw = await _cache.getFeatureFlags();
    return raw
        .map((item) => FeatureFlag.fromFirestore(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveFlagsToCache(List<FeatureFlag> flags) async {
    final jsonList = flags.map((f) => f.toFirestore()).toList();
    await _cache.saveFeatureFlags(jsonList);
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  void _populateFlagMap(List<FeatureFlag> flags) {
    _flagMap.clear();
    for (final f in flags) {
      _flagMap[f.featureId] = f;
    }
  }
}
