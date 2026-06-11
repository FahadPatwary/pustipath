class ConfigService {
  static const String firebaseProjectId = 'pushtipath-healthcare';
  static const String firebaseApiKey = 'AIzaSyD_placeholder_key';
  static const String firebaseAppId = 'pushtipath_app';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String childrenCollection = 'children';
  static const String scansCollection = 'scans';
  static const String tasksCollection = 'tasks';
  static const String academyCollection = 'academy';
  static const String communityCollection = 'community';
  static const String chatsCollection = 'chats';
  static const String notificationsCollection = 'notifications';
  static const String analyticsCollection = 'analytics';

  // Pagination
  static const int defaultPageSize = 20;
  static const int dashboardPageSize = 10;

  // Cache settings
  static const Duration cacheDuration = Duration(minutes: 15);
  static const Duration shortCacheDuration = Duration(minutes: 5);
  static const Duration longCacheDuration = Duration(hours: 1);

  // Timeouts
  static const Duration queryTimeout = Duration(seconds: 30);
  static const Duration fileUploadTimeout = Duration(minutes: 5);

  // Role-based configurations
  static const Map<String, int> roleDataLimits = {
    'guardian': 10,
    'chw': 1000,
    'volunteer': 100,
  };

  static const Map<String, List<String>> rolePermittedFields = {
    'guardian': [
      'children',
      'scans',
      'academyProgress',
      'communityPosts',
      'notifications',
    ],
    'chw': [
      'areaChildren',
      'areaScans',
      'assignedVolunteers',
      'tasks',
      'analytics',
      'reports',
    ],
    'volunteer': [
      'assignedChildren',
      'assignedTasks',
      'activityLog',
      'points',
      'badges',
    ],
  };

  // Feature flags
  static const bool enableOfflineMode = true;
  static const bool enableAnalytics = true;
  static const bool enableReporting = true;

  // API endpoints (when using REST API)
  static const String apiBaseUrl = 'https://api.pushtipath.example.com';
  static const String apiVersion = '/v1';

  // Get collection path for role-specific data
  static String getCollectionPath(String role, String collectionName) {
    switch (role) {
      case 'guardian':
        return '$usersCollection/{userId}/$collectionName';
      case 'chw':
        return '$analyticsCollection/chw/$collectionName';
      case 'volunteer':
        return '$analyticsCollection/volunteer/$collectionName';
      default:
        return collectionName;
    }
  }

  // Get query limit for role
  static int getQueryLimit(String role) {
    return roleDataLimits[role] ?? defaultPageSize;
  }

  // Get permitted fields for role
  static List<String> getPermittedFields(String role) {
    return rolePermittedFields[role] ?? [];
  }

  // Validate role
  static bool isValidRole(String role) {
    return ['guardian', 'chw', 'volunteer'].contains(role);
  }

  // Get cache duration based on data type
  static Duration getCacheDuration(String dataType) {
    switch (dataType) {
      case 'user_profile':
        return longCacheDuration;
      case 'analytics':
        return cacheDuration;
      case 'real_time':
        return shortCacheDuration;
      default:
        return cacheDuration;
    }
  }
}
