import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';

void main() {
  group('RolePermissionService', () {
    late RolePermissionService guardianService;
    late RolePermissionService chwService;
    late RolePermissionService volunteerService;
    late User guardianUser;
    late User chwUser;
    late User volunteerUser;

    setUp(() {
      guardianUser = User(
        id: 'guardian1',
        phoneNumber: '01700000001',
        email: 'guardian@test.com',
        role: UserRole.guardian,
        firstName: 'Guardian',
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

      guardianService = RolePermissionService(user: guardianUser);
      chwService = RolePermissionService(user: chwUser);
      volunteerService = RolePermissionService(user: volunteerUser);
    });

    group('Scanning Permissions', () {
      test('guardian cannot scan others children', () {
        expect(
          guardianService.canScanChild('other_guardian', childId: 'child1'),
          false,
        );
      });

      test('chw can scan any child', () {
        expect(
          chwService.canScanChild('any_guardian', childId: 'child1'),
          true,
        );
      });

      test('volunteer cannot scan unassigned children', () {
        expect(
          volunteerService.canScanChild('any_guardian', childId: 'other_child'),
          false,
        );
      });

      test('guardian can access scan feature', () {
        expect(guardianService.canAccessScanFeature(), true);
      });
    });

    group('Child Data Access', () {
      test('can view child data returns true for guardian own child', () {
        expect(
          guardianService.canViewChildData('guardian1', childId: 'child1'),
          true,
        );
      });

      test('can edit child data for guardian', () {
        expect(guardianService.canEditChildData('guardian1'), true);
      });

      test('guardian cannot edit other guardian child', () {
        expect(guardianService.canEditChildData('other_guardian'), false);
      });
    });

    group('Community Permissions', () {
      test('all roles can view community heatmap', () {
        expect(guardianService.canViewCommunityHeatmap(), true);
        expect(chwService.canViewCommunityHeatmap(), true);
        expect(volunteerService.canViewCommunityHeatmap(), true);
      });

      test('chw can edit community data', () {
        expect(chwService.canEditCommunityData(), true);
      });

      test('all roles can view active helpers', () {
        expect(guardianService.canViewActiveHelpers(), true);
      });
    });

    group('Location Permissions', () {
      test('chw and volunteer can update location', () {
        expect(chwService.canUpdateLocation(), true);
        expect(volunteerService.canUpdateLocation(), true);
      });
    });

    group('Chat Permissions', () {
      test('guardian can chat with chw', () {
        expect(
          guardianService.canChatWith(UserRole.chw),
          true,
        );
      });

      test('chw can chat with multiple roles', () {
        expect(chwService.canChatWith(UserRole.guardian), true);
        expect(chwService.canChatWith(UserRole.volunteer), true);
      });

      test('volunteer can chat with chw', () {
        expect(
          volunteerService.canChatWith(UserRole.chw),
          true,
        );
      });
    });

    group('Task Permissions', () {
      test('chw can create tasks', () {
        expect(chwService.canCreateTasks(), true);
      });

      test('all roles can view tasks', () {
        expect(guardianService.canViewTasks(), true);
        expect(chwService.canViewTasks(), true);
        expect(volunteerService.canViewTasks(), true);
      });

      test('volunteer can complete tasks', () {
        expect(volunteerService.canCompleteTasks(), true);
      });
    });

    group('Academy Permissions', () {
      test('all roles can access academy', () {
        expect(guardianService.canTeachAcademy(), true);
      });
    });

    group('Volunteer Management', () {
      test('chw can manage volunteers', () {
        expect(chwService.canManageVolunteers(), true);
      });
    });

    group('Child Addition', () {
      test('guardian can add children', () {
        expect(guardianService.canAddChildren(), true);
      });

      test('chw cannot add children', () {
        expect(chwService.canAddChildren(), false);
      });
    });

    group('Verification Status', () {
      test('needs verification returns false for verified user', () {
        expect(chwService.needsVerification(), false);
      });

      test('is verified returns true for verified user', () {
        expect(chwService.isVerified(), true);
      });
    });

    group('Dashboard Access', () {
      test('has dashboard permission', () {
        expect(guardianService.hasDashboard(), true);
      });

      test('gets dashboard type', () {
        final dashboardType = guardianService.getDashboardType();
        expect(dashboardType, isNotEmpty);
      });
    });

    group('Access Denied Messages', () {
      test('should return message for scan feature', () {
        final message = guardianService.getAccessDeniedMessage('scan');
        expect(message, isNotEmpty);
      });

      test('should return message for edit feature', () {
        final message = guardianService.getAccessDeniedMessage('edit');
        expect(message, isNotEmpty);
      });

      test('should return message for any feature', () {
        final message = guardianService.getAccessDeniedMessage('unknown');
        expect(message, isNotEmpty);
      });
    });

    group('All Permission Methods Exist', () {
      test('should have 16 permission checking methods', () {
        expect(guardianService.canScanChild(''), isA<bool>());
        expect(guardianService.canAccessScanFeature(), isA<bool>());
        expect(
          guardianService.canViewChildData(''),
          isA<bool>(),
        );
        expect(guardianService.canEditChildData(''), isA<bool>());
        expect(guardianService.canViewCommunityHeatmap(), isA<bool>());
        expect(guardianService.canEditCommunityData(), isA<bool>());
        expect(guardianService.canViewActiveHelpers(), isA<bool>());
        expect(guardianService.canUpdateLocation(), isA<bool>());
        expect(guardianService.canChatWith(UserRole.guardian), isA<bool>());
        expect(guardianService.canCreateTasks(), isA<bool>());
        expect(guardianService.canViewTasks(), isA<bool>());
        expect(guardianService.canCompleteTasks(), isA<bool>());
        expect(guardianService.canTeachAcademy(), isA<bool>());
        expect(guardianService.canManageVolunteers(), isA<bool>());
        expect(guardianService.canAddChildren(), isA<bool>());
        expect(guardianService.getAccessDeniedMessage('test'), isA<String>());
      });
    });

    group('Permission Consistency', () {
      test('guardian permissions should be restricted', () {
        expect(guardianService.canCreateTasks(), false);
        expect(guardianService.canManageVolunteers(), false);
      });

      test('chw permissions should be comprehensive', () {
        expect(chwService.canCreateTasks(), true);
        expect(chwService.canManageVolunteers(), true);
        expect(chwService.canEditCommunityData(), true);
      });

      test('volunteer permissions should be focused on tasks', () {
        expect(volunteerService.canCompleteTasks(), true);
        expect(volunteerService.canCreateTasks(), false);
      });
    });

    group('Method Return Types', () {
      test('all permission methods return boolean', () {
        expect(guardianService.canScanChild(''), isA<bool>());
        expect(guardianService.canAccessScanFeature(), isA<bool>());
        expect(guardianService.canViewChildData(''), isA<bool>());
        expect(guardianService.canEditChildData(''), isA<bool>());
      });

      test('all message methods return string', () {
        expect(guardianService.getAccessDeniedMessage('test'), isA<String>());
        expect(guardianService.getDashboardType(), isA<String>());
      });
    });
  });
}
