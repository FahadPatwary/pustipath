import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/data_validation_service.dart';

void main() {
  group('DataValidationService', () {
    late User guardianUser;
    late User chwUser;
    late User volunteerUser;

    setUp(() {
      guardianUser = User(
        id: 'guardian1',
        phoneNumber: '01700000001',
        email: 'guardian@test.com',
        role: UserRole.guardian,
        firstName: 'Test',
        numberOfChildren: 2,
        createdAt: DateTime(2024, 1, 1),
      );

      chwUser = User(
        id: 'chw1',
        phoneNumber: '01700000002',
        email: 'chw@test.com',
        role: UserRole.chw,
        firstName: 'CHW',
        areaId: 'area1',
        verificationStatus: 'verified',
        createdAt: DateTime(2024, 1, 1),
      );

      volunteerUser = User(
        id: 'volunteer1',
        phoneNumber: '01700000003',
        email: 'volunteer@test.com',
        role: UserRole.volunteer,
        firstName: 'Volunteer',
        assignedChildrenIds: ['child1', 'child2'],
        createdAt: DateTime(2024, 1, 1),
      );
    });

    group('Data Access Validation', () {
      test('guardian can access own data', () {
        expect(
          DataValidationService.validateDataAccess(
            currentUser: guardianUser,
            targetDataOwnerId: 'guardian1',
            dataType: 'child',
          ),
          true,
        );
      });

      test('guardian cannot access others data', () {
        expect(
          DataValidationService.validateDataAccess(
            currentUser: guardianUser,
            targetDataOwnerId: 'other_user',
            dataType: 'child',
          ),
          false,
        );
      });

      test('chw can access any area data', () {
        expect(
          DataValidationService.validateDataAccess(
            currentUser: chwUser,
            targetDataOwnerId: 'any_user',
            dataType: 'child',
          ),
          true,
        );
      });

      test('volunteer can access assigned children', () {
        expect(
          DataValidationService.validateDataAccess(
            currentUser: volunteerUser,
            targetDataOwnerId: 'child1',
            dataType: 'child',
          ),
          true,
        );
      });

      test('volunteer cannot access unassigned children', () {
        expect(
          DataValidationService.validateDataAccess(
            currentUser: volunteerUser,
            targetDataOwnerId: 'unknown_child',
            dataType: 'child',
          ),
          false,
        );
      });
    });

    group('Child Data Validation', () {
      test('should validate valid child data', () {
        final childData = {
          'id': 'child1',
          'name': 'Test Child',
          'age': 2,
          'mother_id': 'guardian1',
        };
        expect(DataValidationService.validateChildData(childData), true);
      });

      test('should reject child data missing id', () {
        final childData = {
          'name': 'Test Child',
          'age': 2,
          'mother_id': 'guardian1',
        };
        expect(DataValidationService.validateChildData(childData), false);
      });

      test('should reject child data missing name', () {
        final childData = {
          'id': 'child1',
          'age': 2,
          'mother_id': 'guardian1',
        };
        expect(DataValidationService.validateChildData(childData), false);
      });
    });

    group('Scan Data Validation', () {
      test('should validate valid scan data', () {
        final scanData = {
          'id': 'scan1',
          'childId': 'child1',
          'date': DateTime.now(),
          'measurements': {'weight': 12.5, 'height': 90},
          'riskStatus': 'normal',
        };
        expect(DataValidationService.validateScanData(scanData), true);
      });

      test('should reject scan data missing measurements', () {
        final scanData = {
          'id': 'scan1',
          'childId': 'child1',
          'date': DateTime.now(),
          'riskStatus': 'normal',
        };
        expect(DataValidationService.validateScanData(scanData), false);
      });
    });

    group('User Update Validation', () {
      test('guardian should be able to update allowed fields', () {
        final updateData = {
          'firstName': 'New Name',
          'numberOfChildren': 3,
        };
        expect(
          DataValidationService.validateUserUpdate(updateData, 'guardian'),
          true,
        );
      });

      test('guardian cannot update restricted fields', () {
        final updateData = {
          'role': 'chw',
        };
        expect(
          DataValidationService.validateUserUpdate(updateData, 'guardian'),
          false,
        );
      });

      test('chw can update allowed fields', () {
        final updateData = {
          'firstName': 'New Name',
          'upazila': 'New Area',
        };
        expect(
          DataValidationService.validateUserUpdate(updateData, 'chw'),
          true,
        );
      });

      test('chw cannot update createdAt', () {
        final updateData = {
          'firstName': 'New Name',
          'createdAt': DateTime.now(),
        };
        expect(
          DataValidationService.validateUserUpdate(updateData, 'chw'),
          false,
        );
      });

      test('volunteer can update allowed fields', () {
        final updateData = {
          'firstName': 'New Name',
          'phoneNumber': '01234567890',
        };
        expect(
          DataValidationService.validateUserUpdate(updateData, 'volunteer'),
          true,
        );
      });
    });

    group('Field Access Validation', () {
      test('guardian can read children field', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'guardian',
            field: 'children',
            operation: 'read',
          ),
          true,
        );
      });

      test('guardian can write children field', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'guardian',
            field: 'children',
            operation: 'write',
          ),
          true,
        );
      });

      test('guardian cannot delete children field', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'guardian',
            field: 'children',
            operation: 'delete',
          ),
          false,
        );
      });

      test('chw can read assignedVolunteers', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'chw',
            field: 'assignedVolunteers',
            operation: 'read',
          ),
          true,
        );
      });

      test('chw can write assignedVolunteers', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'chw',
            field: 'assignedVolunteers',
            operation: 'write',
          ),
          true,
        );
      });

      test('volunteer cannot write to assignedChildrenIds', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'volunteer',
            field: 'assignedChildrenIds',
            operation: 'write',
          ),
          false,
        );
      });

      test('invalid role has no access', () {
        expect(
          DataValidationService.validateFieldAccess(
            role: 'invalid',
            field: 'children',
            operation: 'read',
          ),
          false,
        );
      });
    });

    group('Data Sanitization', () {
      test('should remove non-permitted fields for guardian', () {
        final data = {
          'firstName': 'John',
          'role': 'guardian',
          'areaId': 'area1',
        };
        final sanitized =
            DataValidationService.sanitizeDataForRole(data, 'guardian');
        expect(sanitized.containsKey('role'), false);
        expect(sanitized.containsKey('areaId'), false);
      });

      test('should keep permitted fields for guardian', () {
        final data = {
          'firstName': 'John',
          'children': ['child1'],
        };
        final sanitized =
            DataValidationService.sanitizeDataForRole(data, 'guardian');
        expect(sanitized.containsKey('children'), true);
      });

      test('should handle chw role sanitization', () {
        final data = {
          'firstName': 'CHW',
          'areaId': 'area1',
          'numberOfChildren': 5,
        };
        final sanitized =
            DataValidationService.sanitizeDataForRole(data, 'chw');
        expect(sanitized.containsKey('areaId'), true);
        expect(sanitized.containsKey('numberOfChildren'), false);
      });
    });

    group('Query Constraint Validation', () {
      test('guardian limit should be enforced', () {
        expect(
          DataValidationService.validateQueryConstraints(
            role: 'guardian',
            limit: 10,
          ),
          true,
        );
      });

      test('guardian should reject limit > 10', () {
        expect(
          DataValidationService.validateQueryConstraints(
            role: 'guardian',
            limit: 11,
          ),
          false,
        );
      });

      test('chw should accept limit <= 1000', () {
        expect(
          DataValidationService.validateQueryConstraints(
            role: 'chw',
            limit: 1000,
          ),
          true,
        );
      });

      test('volunteer should reject limit > 100', () {
        expect(
          DataValidationService.validateQueryConstraints(
            role: 'volunteer',
            limit: 101,
          ),
          false,
        );
      });

      test('should validate allowed order fields', () {
        expect(
          DataValidationService.validateQueryConstraints(
            role: 'guardian',
            limit: 10,
            orderBy: ['date', 'name'],
          ),
          true,
        );
      });

      test('should reject invalid order fields', () {
        expect(
          DataValidationService.validateQueryConstraints(
            role: 'guardian',
            limit: 10,
            orderBy: ['invalid_field'],
          ),
          false,
        );
      });
    });

    group('Analytics Data Validation', () {
      test('should validate correct analytics data', () {
        final data = {
          'userId': 'user1',
          'action': 'scan',
          'timestamp': DateTime.now(),
        };
        expect(DataValidationService.validateAnalyticsData(data), true);
      });

      test('should reject missing userId', () {
        final data = {
          'action': 'scan',
          'timestamp': DateTime.now(),
        };
        expect(DataValidationService.validateAnalyticsData(data), false);
      });

      test('should reject missing timestamp', () {
        final data = {
          'userId': 'user1',
          'action': 'scan',
        };
        expect(DataValidationService.validateAnalyticsData(data), false);
      });
    });

    group('Notification Access Validation', () {
      test('chw can send notifications', () {
        expect(
          DataValidationService.validateNotificationAccess(
            user: chwUser,
            recipientIds: ['user1', 'user2'],
          ),
          true,
        );
      });

      test('guardian can send to specific users', () {
        expect(
          DataValidationService.validateNotificationAccess(
            user: guardianUser,
            recipientIds: ['guardian1'],
          ),
          true,
        );
      });

      test('guardian cannot send to others', () {
        expect(
          DataValidationService.validateNotificationAccess(
            user: guardianUser,
            recipientIds: ['other_user'],
          ),
          false,
        );
      });
    });
  });
}
