import 'package:equatable/equatable.dart';
import '../utils/date_parser.dart';

/// Represents a feature flag that controls feature availability.
class FeatureFlag extends Equatable {
  final String featureId;
  final String displayName;
  final String description;
  final bool isEnabled;
  final int rolloutPercentage;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FeatureFlag({
    required this.featureId,
    required this.displayName,
    required this.description,
    required this.isEnabled,
    this.rolloutPercentage = 100,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FeatureFlag.fromFirestore(Map<String, dynamic> json) {
    return FeatureFlag(
      featureId: json['feature_id'] as String,
      displayName: json['display_name'] as String,
      description: json['description'] as String,
      isEnabled: json['is_enabled'] as bool? ?? true,
      rolloutPercentage: json['rollout_percentage'] as int? ?? 100,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'feature_id': featureId,
      'display_name': displayName,
      'description': description,
      'is_enabled': isEnabled,
      'rollout_percentage': rolloutPercentage,
      'created_at': serializeDate(createdAt),
      'updated_at': serializeDate(updatedAt),
    };
  }

  @override
  List<Object?> get props => [
        featureId,
        displayName,
        description,
        isEnabled,
        rolloutPercentage,
        createdAt,
        updatedAt,
      ];
}

/// Maps a feature flag to a specific role with an enable/disable override.
class RoleFeatureMapping extends Equatable {
  final String mappingId;
  final String roleId;
  final String featureId;
  final bool isEnabled;

  const RoleFeatureMapping({
    required this.mappingId,
    required this.roleId,
    required this.featureId,
    required this.isEnabled,
  });

  factory RoleFeatureMapping.fromFirestore(Map<String, dynamic> json) {
    return RoleFeatureMapping(
      mappingId: json['mapping_id'] as String,
      roleId: json['role_id'] as String,
      featureId: json['feature_id'] as String,
      isEnabled: json['is_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mapping_id': mappingId,
      'role_id': roleId,
      'feature_id': featureId,
      'is_enabled': isEnabled,
    };
  }

  @override
  List<Object?> get props => [mappingId, roleId, featureId, isEnabled];
}
