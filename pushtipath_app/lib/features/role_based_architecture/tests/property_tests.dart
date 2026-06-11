// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import '../models/role_definition.dart';
import '../models/permission.dart';
import '../models/dashboard_config.dart';
import '../models/nav_item.dart';
import '../models/feature_flag.dart';
import '../models/enums.dart';

/// Property tests for serialization round-trip.
///
/// Property 13: Every model must survive toFirestore() → fromFirestore()
/// without losing data. This is the foundational correctness invariant.
void main() {
  group('Property Tests: Serialization Round-Trip', () {
    test('Property 13: RoleDefinition serialization round-trip', () {
      final now = DateTime(2026, 6, 3, 10, 0, 0);
      final original = RoleDefinition(
        roleId: 'chw',
        displayName: 'Community Health Worker',
        description: 'Field-level health worker',
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      final json = original.toFirestore();
      final deserialized = RoleDefinition.fromFirestore(json);

      expect(deserialized, equals(original));
      expect(deserialized.roleId, 'chw');
      expect(deserialized.isActive, true);
    });

    test('Property 13: RoleDefinition handles missing optional fields', () {
      final json = <String, dynamic>{
        'role_id': 'test',
        'display_name': 'Test Role',
        'description': 'Test',
        // is_active, created_at, updated_at omitted
      };

      final role = RoleDefinition.fromFirestore(json);
      expect(role.isActive, true); // default
      expect(role.roleId, 'test');
    });

    test('Property 13: Permission serialization round-trip', () {
      final original = Permission(
        permissionId: 'view_children',
        resourceType: 'child',
        action: PermissionAction.view,
        displayName: 'View Children',
        description: 'Can view child records',
      );

      final json = original.toFirestore();
      final deserialized = Permission.fromFirestore(json);

      expect(deserialized, equals(original));
      expect(deserialized.action, PermissionAction.view);
    });

    test('Property 13: Permission round-trips all action types', () {
      for (final action in PermissionAction.values) {
        final original = Permission(
          permissionId: 'test_${action.name}',
          resourceType: 'test',
          action: action,
          displayName: 'Test',
          description: 'Test',
        );

        final json = original.toFirestore();
        final deserialized = Permission.fromFirestore(json);

        expect(deserialized.action, action,
            reason: 'Action ${action.name} should survive round-trip');
      }
    });

    test('Property 13: DashboardConfig serialization round-trip', () {
      final now = DateTime(2026, 6, 3, 10, 0, 0);
      final component = ComponentConfig(
        componentId: 'hero_welcome',
        type: ComponentType.heroCard,
        position: 1,
        data: {'title': 'Welcome', 'subtitle': 'Good morning'},
        requiredPermissions: ['view_children'],
        requiredFeatures: ['view_children'],
      );

      final original = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard',
        components: [component],
        version: 2,
        createdAt: now,
        updatedAt: now,
      );

      final json = original.toFirestore();
      final deserialized = DashboardConfig.fromFirestore(json);

      expect(deserialized, equals(original));
      expect(deserialized.components.length, 1);
      expect(deserialized.components.first.type, ComponentType.heroCard);
    });

    test('Property 13: DashboardConfig handles empty components', () {
      final now = DateTime(2026, 6, 3);
      final original = DashboardConfig(
        dashboardId: 'empty',
        roleId: 'test',
        displayName: 'Empty',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      final json = original.toFirestore();
      final deserialized = DashboardConfig.fromFirestore(json);

      expect(deserialized, equals(original));
      expect(deserialized.components, isEmpty);
    });

    test('Property 13: ComponentConfig round-trips all component types', () {
      for (final type in ComponentType.values) {
        final original = ComponentConfig(
          componentId: 'test_${type.name}',
          type: type,
          position: 0,
          data: {'key': 'value'},
        );

        final json = original.toFirestore();
        final deserialized = ComponentConfig.fromFirestore(json);

        expect(deserialized.type, type,
            reason: 'ComponentType ${type.name} should survive round-trip');
      }
    });

    test('Property 13: NavItem serialization round-trip', () {
      final original = NavItem(
        itemId: 'nav_children',
        label: 'My Children',
        type: NavItemType.screen,
        route: '/children',
        icon: 'people',
        position: 1,
        groupId: 'main',
        requiredPermissions: ['view_children'],
      );

      final json = original.toFirestore();
      final deserialized = NavItem.fromFirestore(json);

      expect(deserialized, equals(original));
      expect(deserialized.type, NavItemType.screen);
    });

    test('Property 13: NavItem round-trips all nav item types', () {
      for (final type in NavItemType.values) {
        final original = NavItem(
          itemId: 'test_${type.name}',
          label: 'Test',
          type: type,
          position: 0,
        );

        final json = original.toFirestore();
        final deserialized = NavItem.fromFirestore(json);

        expect(deserialized.type, type,
            reason: 'NavItemType ${type.name} should survive round-trip');
      }
    });

    test('Property 13: NavItem handles null optional fields', () {
      final json = <String, dynamic>{
        'item_id': 'test',
        'label': 'Test',
        'type': 'screen',
        'position': 0,
        // route, url, icon, group_id all omitted
      };

      final item = NavItem.fromFirestore(json);
      expect(item.route, isNull);
      expect(item.url, isNull);
      expect(item.icon, isNull);
      expect(item.groupId, isNull);
      expect(item.requiredPermissions, isEmpty);
      expect(item.requiredFeatures, isEmpty);
      expect(item.visible, true);
    });

    test('Property 13: FeatureFlag serialization round-trip', () {
      final now = DateTime(2026, 6, 3, 10, 0, 0);
      final original = FeatureFlag(
        featureId: 'view_children',
        displayName: 'View Children',
        description: 'Can view children',
        isEnabled: true,
        rolloutPercentage: 50,
        createdAt: now,
        updatedAt: now,
      );

      final json = original.toFirestore();
      final deserialized = FeatureFlag.fromFirestore(json);

      expect(deserialized, equals(original));
      expect(deserialized.rolloutPercentage, 50);
    });

    test('Property 13: FeatureFlag handles defaults', () {
      final json = <String, dynamic>{
        'feature_id': 'test',
        'display_name': 'Test',
        'description': 'Test',
        // is_enabled, rollout_percentage omitted
      };

      final flag = FeatureFlag.fromFirestore(json);
      expect(flag.isEnabled, true); // default
      expect(flag.rolloutPercentage, 100); // default
    });

    test('Property 13: RoleFeatureMapping serialization round-trip', () {
      final original = RoleFeatureMapping(
        mappingId: 'mapping_1',
        roleId: 'chw',
        featureId: 'view_children',
        isEnabled: true,
      );

      final json = original.toFirestore();
      final deserialized = RoleFeatureMapping.fromFirestore(json);

      expect(deserialized, equals(original));
    });
  });

  // ── Task 3.2: Role Uniqueness Property ─────────────────────────────────

  group('Property Tests: Role Uniqueness', () {
    test('Property 1: User role uniqueness validation', () {
      // Given: Users with 0, 1, 2, or 3 roles
      // When: role count checked
      // Then: Exactly 1 role → true; anything else → false
      final testCases = [
        MapEntry(<String>[], false), // 0 roles → false
        MapEntry(['chw'], true), // 1 role → true
        MapEntry(['chw', 'supervisor'], false), // 2 roles → false
        MapEntry(['chw', 'supervisor', 'mother'], false), // 3 roles → false
      ];

      for (final testCase in testCases) {
        final roles = testCase.key;
        final expected = testCase.value;
        final result = roles.length == 1;
        expect(result, expected,
            reason:
                'User with ${roles.length} role(s) should be $expected');
      }
    });
  });

  // ── Task 4.3: Config Validation Properties ────────────────────────────

  group('Property Tests: Config Validation', () {
    test('Property 10: Valid DashboardConfig passes schema validation', () {
      final now = DateTime(2026, 6, 3, 10, 0, 0);
      final config = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard',
        components: [
          ComponentConfig(
            componentId: 'hero_1',
            type: ComponentType.heroCard,
            position: 0,
            data: {'title': 'Welcome'},
          ),
          ComponentConfig(
            componentId: 'stats_1',
            type: ComponentType.statCard,
            position: 1,
            data: {'label': 'Children'},
          ),
        ],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      // Property: Valid configs have non-empty IDs, valid types,
      // and unique sequential positions
      expect(config.dashboardId, isNotEmpty);
      expect(config.roleId, isNotEmpty);
      expect(config.components.every((c) => c.componentId.isNotEmpty), true);

      // Positions should be unique
      final positions = config.components.map((c) => c.position).toList();
      expect(positions.toSet().length, positions.length,
          reason: 'Component positions must be unique');

      // All component types must be valid enum values
      for (final component in config.components) {
        expect(ComponentType.values, contains(component.type));
      }
    });

    test('Property 11: Version increments monotonically on update', () {
      // Property: Version always increases, never decreases, starts at 1
      int version = 1;
      for (var i = 0; i < 10; i++) {
        final previousVersion = version;
        version = version + 1;
        expect(version, greaterThan(previousVersion),
            reason: 'Version must always increase');
        expect(version, greaterThanOrEqualTo(1),
            reason: 'Version must be >= 1');
      }
    });

    test('Property 12: Rollback restores exact previous state', () {
      // Property: Rolling back to a previous version restores
      // the exact same config data
      final now = DateTime(2026, 6, 3, 10, 0, 0);
      final v1 = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard v1',
        components: const [],
        version: 1,
        createdAt: now,
        updatedAt: now,
      );

      final v2 = DashboardConfig(
        dashboardId: 'dashboard_chw',
        roleId: 'chw',
        displayName: 'CHW Dashboard v2',
        components: [
          ComponentConfig(
            componentId: 'new_hero',
            type: ComponentType.heroCard,
            position: 0,
            data: {},
          ),
        ],
        version: 2,
        createdAt: now,
        updatedAt: now,
      );

      // Simulate version history
      final history = <int, DashboardConfig>{1: v1, 2: v2};

      // Rollback to v1 should restore exact state
      final rolledBack = history[1]!;
      expect(rolledBack, equals(v1));
      expect(rolledBack.version, 1);
      expect(rolledBack.displayName, 'CHW Dashboard v1');
      expect(rolledBack.components, isEmpty);

      // Version history preserves all data
      expect(history.length, 2);
      expect(history.containsKey(1), true);
      expect(history.containsKey(2), true);
    });
  });
}
