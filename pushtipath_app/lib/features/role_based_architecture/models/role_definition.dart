import 'package:equatable/equatable.dart';
import '../utils/date_parser.dart';

/// Represents a user role in the system (e.g., CHW, Supervisor, Mother).
class RoleDefinition extends Equatable {
  final String roleId;
  final String displayName;
  final String description;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RoleDefinition({
    required this.roleId,
    required this.displayName,
    required this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RoleDefinition.fromFirestore(Map<String, dynamic> json) {
    return RoleDefinition(
      roleId: json['role_id'] as String,
      displayName: json['display_name'] as String,
      description: json['description'] as String,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'role_id': roleId,
      'display_name': displayName,
      'description': description,
      'is_active': isActive,
      'created_at': serializeDate(createdAt),
      'updated_at': serializeDate(updatedAt),
    };
  }

  @override
  List<Object?> get props => [
        roleId,
        displayName,
        description,
        isActive,
        createdAt,
        updatedAt,
      ];
}
