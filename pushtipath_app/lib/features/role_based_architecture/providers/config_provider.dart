import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/dashboard_config.dart';
import '../models/nav_item.dart';
import '../services/config_service.dart';

/// Manages dashboard configuration and navigation items state.
///
/// **Lifecycle:**
/// 1. App starts → `ConfigProvider` created with `ConfigService`
/// 2. User logs in → `loadDashboardConfig(roleId)` called
/// 3. Service fetches data (cache → Firestore)
/// 4. Provider notifies listeners → UI rebuilds
/// 5. User logs out → `dispose()` called
///
/// **Usage:**
/// ```dart
/// final provider = context.watch<ConfigProvider>();
///
/// if (provider.isLoading) return CircularProgressIndicator();
/// if (provider.error != null) return ErrorWidget(provider.error!);
/// final config = provider.dashboardConfig;
/// final navItems = provider.navItems;
/// ```
class ConfigProvider extends ChangeNotifier {
  final ConfigService _configService;

  // ── State ─────────────────────────────────────────────────────────────

  DashboardConfig? _dashboardConfig;
  List<NavItem> _navItems = [];

  bool _isLoading = false;
  String? _error;

  StreamSubscription<DashboardConfig?>? _dashboardSub;
  StreamSubscription<List<NavItem>>? _navSub;

  ConfigProvider({
    required ConfigService configService,
  }) : _configService = configService;

  // ── Getters ───────────────────────────────────────────────────────────

  DashboardConfig? get dashboardConfig => _dashboardConfig;
  List<NavItem> get navItems => List.unmodifiable(_navItems);

  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Public API ────────────────────────────────────────────────────────

  /// Loads dashboard config and nav items for the given [roleId].
  ///
  /// This is the primary entry point called after user login.
  /// Fetches dashboard config and nav items in parallel.
  Future<void> loadDashboardConfig(String roleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _configService.getDashboardConfigForRole(roleId),
        _configService.getNavItemsForRole(roleId),
      ]);

      _dashboardConfig = results[0] as DashboardConfig?;
      _navItems = results[1] as List<NavItem>;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Starts real-time listeners for config changes.
  ///
  /// Call this after [loadDashboardConfig] to keep config in sync
  /// with Firestore.
  void watchConfigForRole(String roleId) {
    stopWatching();

    _dashboardSub =
        _configService.watchDashboardForRole(roleId).listen((config) {
      _dashboardConfig = config;
      notifyListeners();
    });

    _navSub = _configService.watchNavItemsForRole(roleId).listen((items) {
      _navItems = items;
      notifyListeners();
    });
  }

  /// Stops all real-time listeners.
  void stopWatching() {
    _dashboardSub?.cancel();
    _dashboardSub = null;
    _navSub?.cancel();
    _navSub = null;
  }

  /// Clears all state and stops listeners.
  void clear() {
    stopWatching();
    _dashboardConfig = null;
    _navItems = [];
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stopWatching();
    super.dispose();
  }
}
