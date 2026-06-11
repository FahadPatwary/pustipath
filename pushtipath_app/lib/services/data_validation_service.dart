import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/config_service.dart';

class DataValidationService {
  /// Validates if a user has permission to access specific data
  static bool validateDataAccess({
    required User currentUser,
    required String targetDataOwnerId,
    required String dataType,
  }) {
    switch (currentUser.role) {
      case 'guardian':
        return currentUser.id == targetDataOwnerId;
      case 'chw':
        return true; // CHWs can access all data in their area
      case 'volunteer':
        return currentUser.assignedChildrenIds?.contains(targetDataOwnerId) ?? false;
      default:
        return false;
    }
  }

  /// Validates child data structure
  static bool validateChildData(Map<String, dynamic> childData) {
    final requiredFields = ['id', 'name', 'age', 'mother_id'];
    return requiredFields.every((field) => childData.containsKey(field));
  }

  /// Validates scan data structure
  static bool validateScanData(Map<String, dynamic> scanData) {
    final requiredFields = [
      'id',
      'childId',
      'date',
      'measurements',
      'riskStatus'
    ];
    return requiredFields.every((field) => scanData.containsKey(field));
  }

  /// Validates task data structure
  static bool validateTaskData(Map<String, dynamic> taskData) {
    final requiredFields = ['id', 'title', 'assignedTo', 'status'];
    return requiredFields.every((field) => taskData.containsKey(field));
  }

  /// Validates user data before update
  static bool validateUserUpdate(
    Map<String, dynamic> updateData,
    String userRole,
  ) {
    const restrictedFields = ['role', 'id', 'createdAt'];

    // Check if trying to update restricted fields
    for (final field in restrictedFields) {
      if (updateData.containsKey(field)) {
        return false;
      }
    }

    // Role-specific validation
    switch (userRole) {
      case 'guardian':
        const guardianAllowed = [
          'firstName',
          'lastName',
          'email',
          'phoneNumber',
          'numberOfChildren'
        ];
        return updateData.keys.every((key) => guardianAllowed.contains(key));

      case 'chw':
        const chwAllowed = [
          'firstName',
          'lastName',
          'email',
          'phoneNumber',
          'upazila',
          'district'
        ];
        return updateData.keys.every((key) => chwAllowed.contains(key));

      case 'volunteer':
        const volunteerAllowed = [
          'firstName',
          'lastName',
          'email',
          'phoneNumber',
        ];
        return updateData.keys.every((key) => volunteerAllowed.contains(key));

      default:
        return false;
    }
  }

  /// Validates field-level access for updates
  static bool validateFieldAccess({
    required String role,
    required String field,
    required String operation,
  }) {
    // Define role-field-operation access matrix
    final accessMatrix = {
      'guardian': {
        'numberOfChildren': ['read', 'write'],
        'children': ['read', 'write'],
        'scans': ['read', 'write'],
        'academyProgress': ['read', 'write'],
      },
      'chw': {
        'areaId': ['read'],
        'verificationStatus': ['read'],
        'assignedVolunteers': ['read', 'write'],
        'areaChildren': ['read', 'write'],
        'tasks': ['read', 'write', 'delete'],
        'reports': ['read', 'write'],
      },
      'volunteer': {
        'assignedChildrenIds': ['read'],
        'assignedTasks': ['read', 'write'],
        'points': ['read'],
        'badges': ['read'],
        'activityLog': ['read', 'write'],
      },
    };

    final roleAccess = accessMatrix[role];
    if (roleAccess == null) return false;

    final fieldAccess = roleAccess[field];
    return fieldAccess?.contains(operation) ?? false;
  }

  /// Sanitizes data for role (removes fields not allowed for role)
  static Map<String, dynamic> sanitizeDataForRole(
    Map<String, dynamic> data,
    String role,
  ) {
    final allowedFields = ConfigService.getPermittedFields(role);
    return {
      for (final field in allowedFields)
        if (data.containsKey(field)) field: data[field],
    };
  }

  /// Validates query constraints based on role
  static bool validateQueryConstraints({
    required String role,
    required int limit,
    List<String>? orderBy,
  }) {
    final maxLimit = ConfigService.getQueryLimit(role);
    if (limit > maxLimit) return false;

    if (orderBy != null) {
      const allowedOrderFields = ['date', 'name', 'status'];
      return orderBy.every((field) => allowedOrderFields.contains(field));
    }

    return true;
  }

  /// Validates data for analytics (minimal processing)
  static bool validateAnalyticsData(Map<String, dynamic> data) {
    return data.containsKey('userId') &&
        data.containsKey('action') &&
        data.containsKey('timestamp');
  }

  /// Validates notification recipients
  static bool validateNotificationAccess({
    required User user,
    required List<String> recipientIds,
  }) {
    if (user.role == 'chw') {
      // CHWs can notify volunteers and guardians
      return true;
    }
    // Guardians and volunteers can only send to specific users
    return recipientIds.contains(user.id);
  }
}

