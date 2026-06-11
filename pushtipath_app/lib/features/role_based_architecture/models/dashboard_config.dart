import 'package:equatable/equatable.dart';
import 'enums.dart';
import '../utils/date_parser.dart';

/// Configuration for a single dashboard UI component.
class ComponentConfig extends Equatable {
  final String componentId;
  final ComponentType type;
  final int position;
  final Map<String, dynamic> data;
  final List<String> requiredPermissions;
  final List<String> requiredFeatures;
  final bool visible;

  const ComponentConfig({
    required this.componentId,
    required this.type,
    required this.position,
    required this.data,
    this.requiredPermissions = const [],
    this.requiredFeatures = const [],
    this.visible = true,
  });

  factory ComponentConfig.fromFirestore(Map<String, dynamic> json) {
    return ComponentConfig(
      componentId: json['component_id'] as String,
      type: ComponentType.values.byName(json['type'] as String),
      position: json['position'] as int,
      data: json['data'] as Map<String, dynamic>? ?? {},
      requiredPermissions:
          List<String>.from(json['required_permissions'] as List? ?? []),
      requiredFeatures:
          List<String>.from(json['required_features'] as List? ?? []),
      visible: json['visible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'component_id': componentId,
      'type': type.name,
      'position': position,
      'data': data,
      'required_permissions': requiredPermissions,
      'required_features': requiredFeatures,
      'visible': visible,
    };
  }

  @override
  List<Object?> get props => [
        componentId,
        type,
        position,
        data,
        requiredPermissions,
        requiredFeatures,
        visible,
      ];
}

/// Full dashboard configuration for a specific role.
class DashboardConfig extends Equatable {
  final String dashboardId;
  final String roleId;
  final String displayName;
  final List<ComponentConfig> components;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DashboardConfig({
    required this.dashboardId,
    required this.roleId,
    required this.displayName,
    required this.components,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DashboardConfig.fromFirestore(Map<String, dynamic> json) {
    return DashboardConfig(
      dashboardId: json['dashboard_id'] as String,
      roleId: json['role_id'] as String,
      displayName: json['display_name'] as String,
      components: (json['components'] as List?)
              ?.map((c) =>
                  ComponentConfig.fromFirestore(c as Map<String, dynamic>))
              .toList() ??
          [],
      version: json['version'] as int? ?? 1,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'dashboard_id': dashboardId,
      'role_id': roleId,
      'display_name': displayName,
      'components': components.map((c) => c.toFirestore()).toList(),
      'version': version,
      'created_at': serializeDate(createdAt),
      'updated_at': serializeDate(updatedAt),
    };
  }

  @override
  List<Object?> get props => [
        dashboardId,
        roleId,
        displayName,
        components,
        version,
        createdAt,
        updatedAt,
      ];
}
