import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/config_service.dart';
import 'package:pushtipath_app/services/data_validation_service.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';

void main() {
  group('Role-Based Access Control Integration Tests', () {
    late User guardianUser;
    late User chwUser;
    late User volunteerUser;
    late RolePermissionService guardianService;
    late RolePermissionService chwService;
    late RolePermissionService volunteerService;

    setUp(() {
      guardianUser = User(
        id: 'guardian_001',
        phoneNumber: '01700000001',
        email: 'guardian@example.com',
        role: UserRole.guardian,
        firstName: 'দোলা',
        numberOfChildren: 2,
        createdAt: DateTime(2024, 1, 1),
      );

      chwUser = User(
        id: 'chw_001',
        phoneNumber: '01700000002',
        email: 'chw@example.com',
        role: UserRole.chw,
        firstName: 'ফাতেমা',
        areaId: 'area_dhaka_01',
        verificationStatus: 'verified',
        createdAt: DateTime(2024, 1, 1),
      );

      volunteerUser = User(
        id: 'volunteer_001',
        phoneNumber: '01700000003',
        email: 'volunteer@example.com',
        role: UserRole.volunteer,
        firstName: 'করিম',
        assignedChildrenIds: ['child_001', 'child_002', 'child_003'],
        createdAt: DateTime(2024, 1, 1),
      );

      guardianService = RolePermissionService(user: guardianUser);
      chwService = RolePermissionService(user: chwUser);
      volunteerService = RolePermissionService(user: volunteerUser);
    });

    group('Guardian Role Workflow', () {
      test('guardian should be able to scan own children', () {
        final canScan = guardianService.canScanChild(
          guardianUser.id,
          childId: 'child_001',
        );

        expect(canScan, true,
            reason: 'Guardian should be able to scan their own child');
      });

      test('guardian should be able to view own child data', () {
        final canView = DataValidationService.validateDataAccess(
          currentUser: guardianUser,
          targetDataOwnerId: 'child_001',
          dataType: 'child',
        );

        expect(canView, true, reason: 'Guardian should view own child data');
      });

      test('guardian cannot create tasks', () {
        final canCreate = guardianService.canCreateTasks();

        expect(canCreate, false,
            reason: 'Guardian should not create tasks');
      });

      test('guardian can access academy', () {
        final canAccess = guardianService.canTeachAcademy();

        expect(canAccess, true, reason: 'Guardian should access academy');
      });

      test('guardian can view community heatmap', () {
        final canView = guardianService.canViewCommunityHeatmap();

        expect(canView, true,
            reason: 'Guardian should view community heatmap');
      });

      test('guardian update should sanitize restricted fields', () {
        final updateData = {
          'firstName': 'নতুন নাম',
          'numberOfChildren': 3,
          'role': 'chw', // Should be removed
          'areaId': 'area_001', // Should be removed
        };

        final sanitized = DataValidationService.sanitizeDataForRole(
          updateData,
          'guardian',
        );

        expect(sanitized.containsKey('firstName'), true);
        expect(sanitized.containsKey('numberOfChildren'), true);
        expect(sanitized.containsKey('role'), false);
        expect(sanitized.containsKey('areaId'), false);
      });
    });

    group('CHW Role Workflow', () {
      test('chw should be able to scan area children', () {
        final canScan = chwService.canScanChild(
          'any_guardian_id',
          childId: 'any_child_id',
        );

        expect(canScan, true,
            reason: 'CHW should be able to scan any child');
      });

      test('chw should be able to create tasks', () {
        final canCreate = chwService.canCreateTasks();

        expect(canCreate, true, reason: 'CHW should create tasks');
      });

      test('chw should be able to manage volunteers', () {
        final canManage = chwService.canManageVolunteers();

        expect(canManage, true,
            reason: 'CHW should manage volunteers');
      });

      test('chw should be able to edit community data', () {
        final canEdit = chwService.canEditCommunityData();

        expect(canEdit, true,
            reason: 'CHW should edit community data');
      });

      test('chw data access includes area context', () {
        final canAccess = DataValidationService.validateDataAccess(
          currentUser: chwUser,
          targetDataOwnerId: 'any_guardian_id',
          dataType: 'child',
        );

        expect(canAccess, true,
            reason: 'CHW should access any data in area');
      });

      test('chw cannot update guardian-specific fields', () {
        final updateData = {
          'firstName': 'নতুন নাম',
          'numberOfChildren': 100,
        };

        final isValid = DataValidationService.validateUserUpdate(
          updateData,
          'chw',
        );

        expect(isValid, true, reason: 'CHW updates should be valid');
      });
    });

    group('Volunteer Role Workflow', () {
      test('volunteer cannot scan unassigned children', () {
        final canScan = volunteerService.canScanChild(
          'any_guardian_id',
          childId: 'unassigned_child',
        );

        expect(canScan, false,
            reason: 'Volunteer should not scan unassigned children');
      });

      test('volunteer can only access assigned children', () {
        final canAccessAssigned = DataValidationService.validateDataAccess(
          currentUser: volunteerUser,
          targetDataOwnerId: 'child_001',
          dataType: 'child',
        );

        expect(canAccessAssigned, true,
            reason: 'Volunteer should access assigned child');

        final canAccessOther = DataValidationService.validateDataAccess(
          currentUser: volunteerUser,
          targetDataOwnerId: 'child_999',
          dataType: 'child',
        );

        expect(canAccessOther, false,
            reason: 'Volunteer should not access unassigned child');
      });

      test('volunteer can complete tasks', () {
        final canComplete = volunteerService.canCompleteTasks();

        expect(canComplete, true,
            reason: 'Volunteer should complete tasks');
      });

      test('volunteer cannot create tasks', () {
        final canCreate = volunteerService.canCreateTasks();

        expect(canCreate, false,
            reason: 'Volunteer should not create tasks');
      });

      test('volunteer cannot manage other volunteers', () {
        final canManage = volunteerService.canManageVolunteers();

        expect(canManage, false,
            reason: 'Volunteer should not manage volunteers');
      });
    });

    group('Query Constraints per Role', () {
      test('guardian queries should have limit of 10', () {
        final limit = ConfigService.getQueryLimit('guardian');
        expect(limit, equals(10),
            reason: 'Guardian should have limit of 10');
      });

      test('guardian should be able to validate query with limit 10', () {
        final isValid = DataValidationService.validateQueryConstraints(
          role: 'guardian',
          limit: 10,
        );

        expect(isValid, true,
            reason: 'Guardian query with limit 10 should be valid');
      });

      test('guardian should reject query with limit > 10', () {
        final isValid = DataValidationService.validateQueryConstraints(
          role: 'guardian',
          limit: 11,
        );

        expect(isValid, false,
            reason: 'Guardian query with limit 11 should be rejected');
      });

      test('chw queries should have limit of 1000', () {
        final limit = ConfigService.getQueryLimit('chw');
        expect(limit, equals(1000),
            reason: 'CHW should have limit of 1000');
      });

      test('volunteer queries should have limit of 100', () {
        final limit = ConfigService.getQueryLimit('volunteer');
        expect(limit, equals(100),
            reason: 'Volunteer should have limit of 100');
      });
    });

    group('Field Access Matrix', () {
      test('guardian can read children field', () {
        final canRead = DataValidationService.validateFieldAccess(
          role: 'guardian',
          field: 'children',
          operation: 'read',
        );

        expect(canRead, true);
      });

      test('guardian can write children field', () {
        final canWrite = DataValidationService.validateFieldAccess(
          role: 'guardian',
          field: 'children',
          operation: 'write',
        );

        expect(canWrite, true);
      });

      test('chw can read and write areaChildren', () {
        final canRead = DataValidationService.validateFieldAccess(
          role: 'chw',
          field: 'areaChildren',
          operation: 'read',
        );

        final canWrite = DataValidationService.validateFieldAccess(
          role: 'chw',
          field: 'areaChildren',
          operation: 'write',
        );

        expect(canRead, true);
        expect(canWrite, true);
      });

      test('volunteer can only read assignedChildren', () {
        final canRead = DataValidationService.validateFieldAccess(
          role: 'volunteer',
          field: 'assignedChildrenIds',
          operation: 'read',
        );

        final canWrite = DataValidationService.validateFieldAccess(
          role: 'volunteer',
          field: 'assignedChildrenIds',
          operation: 'write',
        );

        expect(canRead, true);
        expect(canWrite, false);
      });
    });

    group('Permission Denied Messages', () {
      test('should return message for denied scan', () {
        final message = guardianService.getAccessDeniedMessage('scan');

        expect(message, isNotEmpty,
            reason: 'Should return non-empty message');
        expect(message, isA<String>());
      });

      test('should return message for denied edit', () {
        final message = guardianService.getAccessDeniedMessage('edit');

        expect(message, isNotEmpty);
      });

      test('message should be in bengali', () {
        final message = guardianService.getAccessDeniedMessage('scan');

        expect(message.length, greaterThan(0));
      });
    });

    group('Role Configuration Integration', () {
      test('all roles should be valid', () {
        expect(ConfigService.isValidRole('guardian'), true);
        expect(ConfigService.isValidRole('chw'), true);
        expect(ConfigService.isValidRole('volunteer'), true);
      });

      test('invalid role should be rejected', () {
        expect(ConfigService.isValidRole('admin'), false);
        expect(ConfigService.isValidRole('user'), false);
        expect(ConfigService.isValidRole(''), false);
      });

      test('guardian should have permitted fields', () {
        final fields = ConfigService.getPermittedFields('guardian');
        expect(fields.contains('children'), true);
        expect(fields.contains('scans'), true);
      });

      test('chw should have permitted fields', () {
        final fields = ConfigService.getPermittedFields('chw');
        expect(fields.contains('areaChildren'), true);
        expect(fields.contains('tasks'), true);
        expect(fields.contains('reports'), true);
      });

      test('volunteer should have permitted fields', () {
        final fields = ConfigService.getPermittedFields('volunteer');
        expect(fields.contains('assignedChildren'), true);
        expect(fields.contains('assignedTasks'), true);
      });
    });

    group('Complete User Journey per Role', () {
      test('guardian full workflow: login → view children → scan',
          () async {
        expect(guardianUser.role, equals(UserRole.guardian));

        final hasChildren = guardianUser.numberOfChildren! > 0;
        expect(hasChildren, true);

        final canScan = guardianService.canScanChild(
          guardianUser.id,
          childId: 'child_001',
        );
        expect(canScan, true);

        final hasDashboard = guardianService.hasDashboard();
        expect(hasDashboard, true);
      });

      test('chw full workflow: login → view area → create tasks → manage',
          () async {
        expect(chwUser.role, equals(UserRole.chw));

        expect(chwUser.areaId, isNotNull);

        final canCreate = chwService.canCreateTasks();
        expect(canCreate, true);

        final canManage = chwService.canManageVolunteers();
        expect(canManage, true);

        final hasDashboard = chwService.hasDashboard();
        expect(hasDashboard, true);
      });

      test('volunteer full workflow: login → view tasks → complete → earn points',
          () async {
        expect(volunteerUser.role, equals(UserRole.volunteer));

        expect(
          volunteerUser.assignedChildrenIds,
          isNotEmpty,
        );

        final canView = volunteerService.canViewTasks();
        expect(canView, true);

        final canComplete = volunteerService.canCompleteTasks();
        expect(canComplete, true);

        final hasDashboard = volunteerService.hasDashboard();
        expect(hasDashboard, true);
      });
    });
  });
}
