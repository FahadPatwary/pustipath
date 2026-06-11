import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/role_definition.dart';
import '../models/permission.dart';
import '../models/feature_flag.dart';
import '../models/enums.dart';
import '../services/role_service.dart';
import '../services/permission_service.dart';
import '../services/feature_flag_service.dart';

/// Manages role, permission, and feature flag state for the current user.
///
/// **Lifecycle:**
/// 1. App starts → `RoleProvider` created with services
/// 2. User logs in → `loadForRole(roleId)` called
/// 3. Services fetch data (cache → Firestore)
/// 4. Provider notifies listeners → UI rebuilds
/// 5. User logs out → `clear()` called
///
/// **Usage:**
/// ```dart
/// // In widget tree
/// final provider = context.watch<RoleProvider>();
///
/// if (provider.isLoading) return CircularProgressIndicator();
/// if (provider.hasPermission('view_children')) { ... }
/// if (provider.isFeatureEnabled('view_analytics')) { ... }
/// ```
class RoleProvider extends ChangeNotifier {
  final RoleService _roleService;
  final PermissionService _permissionService;
  final FeatureFlagService _featureFlagService;

  // ── State ─────────────────────────────────────────────────────────────

  RoleDefinition? _currentRole;
  List<RoleDefinition> _allRoles = [];
  List<Permission> _permissions = [];
  List<FeatureFlag> _featureFlags = [];

  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<RoleDefinition>>? _rolesSub;
  StreamSubscription<List<Permission>>? _permissionsSub;
  StreamSubscription<List<FeatureFlag>>? _flagsSub;

  RoleProvider({
    required RoleService roleService,
    required PermissionService permissionService,
    required FeatureFlagService featureFlagService,
  })  : _roleService = roleService,
        _permissionService = permissionService,
        _featureFlagService = featureFlagService;

  // ── Getters ───────────────────────────────────────────────────────────

  RoleDefinition? get currentRole => _currentRole;
  List<RoleDefinition> get allRoles => List.unmodifiable(_allRoles);
  List<Permission> get permissions => List.unmodifiable(_permissions);
  List<FeatureFlag> get featureFlags => List.unmodifiable(_featureFlags);

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasRole => _currentRole != null;

  // ── Public API ────────────────────────────────────────────────────────

  /// Loads all data for the given [roleId].
  ///
  /// This is the primary entry point called after user login.
  /// Fetches roles, permissions, and feature flags in parallel.
  Future<void> loadForRole(String roleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load all data in parallel
      await Future.wait([
        _loadRoles(roleId),
        _loadPermissions(roleId),
        _loadFeatureFlags(roleId),
      ]);

      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Checks if the current role has [permissionId].
  ///
  /// Delegates to [PermissionService.hasPermission] — completes in <1ms.
  bool hasPermission(String permissionId) {
    return _permissionService.hasPermission(permissionId);
  }

  /// Checks if the current role has a permission with [action] on [resourceType].
  bool hasPermissionFor({
    required PermissionAction action,
    required String resourceType,
  }) {
    return _permissionService.hasPermissionFor(
      action: action,
      resourceType: resourceType,
    );
  }

  /// Checks if [featureId] is enabled for the current role.
  ///
  /// Delegates to [FeatureFlagService.isFeatureEnabledForRole].
  bool isFeatureEnabled(String featureId) {
    if (_currentRole == null) return false;
    return _featureFlagService.isFeatureEnabledForRole(
      featureId,
      _currentRole!.roleId,
    );
  }

  /// Starts real-time listeners for role data changes.
  ///
  /// Call this after [loadForRole] to keep data in sync with Firestore.
  void startListening(String roleId) {
    stopListening();

    _rolesSub = _roleService.watchRoles().listen((roles) {
      _allRoles = roles;
      _currentRole = roles.where((r) => r.roleId == roleId).firstOrNull;
      notifyListeners();
    });

    _permissionsSub =
        _permissionService.watchPermissions(roleId).listen((perms) {
      _permissions = perms;
      notifyListeners();
    });

    _flagsSub = _featureFlagService.watchFeatureFlags().listen((flags) {
      _featureFlags = flags;
      notifyListeners();
    });
  }

  /// Stops all real-time listeners.
  void stopListening() {
    _rolesSub?.cancel();
    _rolesSub = null;
    _permissionsSub?.cancel();
    _permissionsSub = null;
    _flagsSub?.cancel();
    _flagsSub = null;
  }

  /// Clears all state and stops listeners.
  void clear() {
    stopListening();
    _currentRole = null;
    _allRoles = [];
    _permissions = [];
    _featureFlags = [];
    _error = null;
    _isLoading = false;
    _permissionService.clearPermissions();
    _featureFlagService.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }

  // ── Private ───────────────────────────────────────────────────────────

  Future<void> _loadRoles(String roleId) async {
    _allRoles = await _roleService.getRoles();
    _currentRole = _allRoles.where((r) => r.roleId == roleId).firstOrNull;
  }

  Future<void> _loadPermissions(String roleId) async {
    await _permissionService.loadPermissions(roleId);
    _permissions = _permissionService.permissions;
  }

  Future<void> _loadFeatureFlags(String roleId) async {
    await _featureFlagService.loadFeatureFlags();
    await _featureFlagService.loadRoleMappings(roleId);
    _featureFlags = _featureFlagService.flags;
  }
}
