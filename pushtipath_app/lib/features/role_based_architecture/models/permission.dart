import 'package:equatable/equatable.dart';
import 'enums.dart';

/// Represents a granular permission on a resource type.
class Permission extends Equatable {
  final String permissionId;
  final String resourceType;
  final PermissionAction action;
  final String displayName;
  final String description;

  const Permission({
    required this.permissionId,
    required this.resourceType,
    required this.action,
    required this.displayName,
    required this.description,
  });

  factory Permission.fromFirestore(Map<String, dynamic> json) {
    return Permission(
      permissionId: json['permission_id'] as String,
      resourceType: json['resource_type'] as String,
      action: PermissionAction.values.byName(json['action'] as String),
      displayName: json['display_name'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'permission_id': permissionId,
      'resource_type': resourceType,
      'action': action.name,
      'display_name': displayName,
      'description': description,
    };
  }

  @override
  List<Object?> get props => [
        permissionId,
        resourceType,
        action,
        displayName,
        description,
      ];
}
