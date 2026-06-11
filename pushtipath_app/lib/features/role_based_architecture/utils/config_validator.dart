import '../models/dashboard_config.dart';
import '../models/permission.dart';
import '../models/feature_flag.dart';
import '../models/enums.dart';

/// Exception thrown when a configuration validation check fails.
class ValidationException implements Exception {
  final String message;
  const ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}

/// Validates dashboard, permission, and feature flag configurations.
///
/// All methods are static and throw [ValidationException] on failure.
/// Use before saving configs to Firestore to prevent bad data.
///
/// **Usage:**
/// ```dart
/// try {
///   ConfigValidator.validateDashboardConfig(config);
///   // safe to save
/// } on ValidationException catch (e) {
///   // show error to user
/// }
/// ```
class ConfigValidator {
  /// Validates a [DashboardConfig] schema.
  ///
  /// Rules:
  /// - `dashboardId` must not be empty
  /// - `roleId` must not be empty
  /// - `components` list must not be null
  /// - All component IDs must be non-empty
  /// - Component positions must be unique and sequential (0, 1, 2...)
  /// - All component types must be valid [ComponentType] values
  static void validateDashboardConfig(DashboardConfig config) {
    if (config.dashboardId.isEmpty) {
      throw const ValidationException('dashboard_id must not be empty');
    }

    if (config.roleId.isEmpty) {
      throw const ValidationException('role_id must not be empty');
    }

    // Validate each component
    final positions = <int>{};
    for (var i = 0; i < config.components.length; i++) {
      final component = config.components[i];

      if (component.componentId.isEmpty) {
        throw ValidationException(
            'Component at index $i has empty component_id');
      }

      // Check that the type is a valid ComponentType
      if (!ComponentType.values.contains(component.type)) {
        throw ValidationException(
            'Component "${component.componentId}" has invalid type');
      }

      // Check position uniqueness
      if (!positions.add(component.position)) {
        throw ValidationException(
            'Duplicate position ${component.position} in component '
            '"${component.componentId}"');
      }
    }

    // Check positions are sequential starting from 0
    if (config.components.isNotEmpty) {
      final sortedPositions = positions.toList()..sort();
      for (var i = 0; i < sortedPositions.length; i++) {
        if (sortedPositions[i] != i) {
          throw ValidationException(
              'Component positions must be sequential starting from 0. '
              'Expected $i but found ${sortedPositions[i]}');
        }
      }
    }
  }

  /// Validates a [Permission] schema.
  ///
  /// Rules:
  /// - `permissionId` must not be empty
  /// - `resourceType` must not be empty
  /// - `action` must be a valid [PermissionAction] value
  static void validatePermission(Permission permission) {
    if (permission.permissionId.isEmpty) {
      throw const ValidationException('permission_id must not be empty');
    }

    if (permission.resourceType.isEmpty) {
      throw const ValidationException('resource_type must not be empty');
    }

    if (!PermissionAction.values.contains(permission.action)) {
      throw const ValidationException('action must be a valid PermissionAction');
    }
  }

  /// Validates a [FeatureFlag] schema.
  ///
  /// Rules:
  /// - `featureId` must not be empty
  /// - `rolloutPercentage` must be 0-100
  /// - `createdAt` must not be in the future
  /// - `updatedAt` must not be in the future
  static void validateFeatureFlag(FeatureFlag flag) {
    if (flag.featureId.isEmpty) {
      throw const ValidationException('feature_id must not be empty');
    }

    if (flag.rolloutPercentage < 0 || flag.rolloutPercentage > 100) {
      throw ValidationException(
          'rollout_percentage must be 0-100, got ${flag.rolloutPercentage}');
    }

    final now = DateTime.now();
    if (flag.createdAt.isAfter(now)) {
      throw const ValidationException('created_at must not be in the future');
    }

    if (flag.updatedAt.isAfter(now)) {
      throw const ValidationException('updated_at must not be in the future');
    }
  }
}
