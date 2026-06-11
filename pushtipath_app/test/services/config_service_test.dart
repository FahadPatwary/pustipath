import 'package:flutter_test/flutter_test.dart';
import 'package:pushtipath_app/services/config_service.dart';

void main() {
  group('ConfigService', () {
    group('Firebase Configuration', () {
      test('should have valid project ID', () {
        expect(
          ConfigService.firebaseProjectId,
          equals('pushtipath-healthcare'),
        );
      });

      test('should have valid app ID', () {
        expect(
          ConfigService.firebaseAppId,
          equals('pushtipath_app'),
        );
      });

      test('should have API key defined', () {
        expect(
          ConfigService.firebaseApiKey,
          isNotEmpty,
        );
      });
    });

    group('Collection Names', () {
      test('should define all required collections', () {
        expect(ConfigService.usersCollection, equals('users'));
        expect(ConfigService.childrenCollection, equals('children'));
        expect(ConfigService.scansCollection, equals('scans'));
        expect(ConfigService.tasksCollection, equals('tasks'));
        expect(ConfigService.academyCollection, equals('academy'));
        expect(ConfigService.communityCollection, equals('community'));
        expect(ConfigService.chatsCollection, equals('chats'));
        expect(ConfigService.notificationsCollection, equals('notifications'));
        expect(ConfigService.analyticsCollection, equals('analytics'));
      });
    });

    group('Role Data Limits', () {
      test('should have limits for all roles', () {
        expect(ConfigService.roleDataLimits.containsKey('guardian'), true);
        expect(ConfigService.roleDataLimits.containsKey('chw'), true);
        expect(ConfigService.roleDataLimits.containsKey('volunteer'), true);
      });

      test('guardian should have limit of 10', () {
        expect(ConfigService.roleDataLimits['guardian'], equals(10));
      });

      test('chw should have limit of 1000', () {
        expect(ConfigService.roleDataLimits['chw'], equals(1000));
      });

      test('volunteer should have limit of 100', () {
        expect(ConfigService.roleDataLimits['volunteer'], equals(100));
      });

      test('should enforce limits via getQueryLimit', () {
        expect(ConfigService.getQueryLimit('guardian'), equals(10));
        expect(ConfigService.getQueryLimit('chw'), equals(1000));
        expect(ConfigService.getQueryLimit('volunteer'), equals(100));
      });

      test('should return default limit for unknown role', () {
        expect(
          ConfigService.getQueryLimit('unknown'),
          equals(ConfigService.defaultPageSize),
        );
      });
    });

    group('Permitted Fields', () {
      test('should have fields for all roles', () {
        expect(
          ConfigService.rolePermittedFields.containsKey('guardian'),
          true,
        );
        expect(ConfigService.rolePermittedFields.containsKey('chw'), true);
        expect(
          ConfigService.rolePermittedFields.containsKey('volunteer'),
          true,
        );
      });

      test('guardian should have 5 permitted fields', () {
        expect(
          ConfigService.rolePermittedFields['guardian']!.length,
          equals(5),
        );
      });

      test('chw should have 6 permitted fields', () {
        expect(ConfigService.rolePermittedFields['chw']!.length, equals(6));
      });

      test('volunteer should have 5 permitted fields', () {
        expect(
          ConfigService.rolePermittedFields['volunteer']!.length,
          equals(5),
        );
      });

      test('guardian permitted fields should include children', () {
        expect(
          ConfigService.rolePermittedFields['guardian']!.contains('children'),
          true,
        );
      });

      test('chw permitted fields should include tasks', () {
        expect(
          ConfigService.rolePermittedFields['chw']!.contains('tasks'),
          true,
        );
      });

      test('volunteer permitted fields should include assignedTasks', () {
        expect(
          ConfigService.rolePermittedFields['volunteer']!
              .contains('assignedTasks'),
          true,
        );
      });
    });

    group('Cache Duration', () {
      test('should have short cache duration', () {
        expect(ConfigService.shortCacheDuration, equals(Duration(minutes: 5)));
      });

      test('should have medium cache duration', () {
        expect(ConfigService.cacheDuration, equals(Duration(minutes: 15)));
      });

      test('should have long cache duration', () {
        expect(ConfigService.longCacheDuration, equals(Duration(hours: 1)));
      });

      test('user profile should use long cache', () {
        expect(
          ConfigService.getCacheDuration('user_profile'),
          equals(ConfigService.longCacheDuration),
        );
      });

      test('analytics should use medium cache', () {
        expect(
          ConfigService.getCacheDuration('analytics'),
          equals(ConfigService.cacheDuration),
        );
      });

      test('real-time should use short cache', () {
        expect(
          ConfigService.getCacheDuration('real_time'),
          equals(ConfigService.shortCacheDuration),
        );
      });
    });

    group('Role Validation', () {
      test('should validate guardian role', () {
        expect(ConfigService.isValidRole('guardian'), true);
      });

      test('should validate chw role', () {
        expect(ConfigService.isValidRole('chw'), true);
      });

      test('should validate volunteer role', () {
        expect(ConfigService.isValidRole('volunteer'), true);
      });

      test('should reject invalid role', () {
        expect(ConfigService.isValidRole('invalid'), false);
      });

      test('should reject empty role', () {
        expect(ConfigService.isValidRole(''), false);
      });
    });

    group('Feature Flags', () {
      test('should have offline mode enabled', () {
        expect(ConfigService.enableOfflineMode, true);
      });

      test('should have analytics enabled', () {
        expect(ConfigService.enableAnalytics, true);
      });

      test('should have reporting enabled', () {
        expect(ConfigService.enableReporting, true);
      });
    });

    group('Helper Methods', () {
      test('getCollectionPath should return guardian path', () {
        final path = ConfigService.getCollectionPath('guardian', 'children');
        expect(path, contains('users'));
        expect(path, contains('children'));
      });

      test('getCollectionPath should return chw analytics path', () {
        final path = ConfigService.getCollectionPath('chw', 'reports');
        expect(path, contains('analytics'));
      });

      test('getPermittedFields should return guardian fields', () {
        final fields = ConfigService.getPermittedFields('guardian');
        expect(fields.isNotEmpty, true);
        expect(fields, isA<List<String>>());
      });

      test('getPermittedFields should return empty for unknown role', () {
        final fields = ConfigService.getPermittedFields('unknown');
        expect(fields.isEmpty, true);
      });
    });

    group('Timeouts', () {
      test('should have query timeout', () {
        expect(
          ConfigService.queryTimeout,
          equals(Duration(seconds: 30)),
        );
      });

      test('should have file upload timeout', () {
        expect(
          ConfigService.fileUploadTimeout,
          equals(Duration(minutes: 5)),
        );
      });
    });

    group('Pagination', () {
      test('should have default page size', () {
        expect(ConfigService.defaultPageSize, equals(20));
      });

      test('should have dashboard page size', () {
        expect(ConfigService.dashboardPageSize, equals(10));
      });
    });
  });
}
