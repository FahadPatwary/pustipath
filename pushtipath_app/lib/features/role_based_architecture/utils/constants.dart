/// Feature IDs used across the role-based architecture.
/// These must match the values stored in Firestore.
const kFeatureIds = [
  'view_children',
  'create_health_record',
  'view_analytics',
  'manage_community',
  'approve_records',
  'export_data',
  'view_messages',
];

/// Error messages in Bangla + English for user-facing display.
const kErrorMessages = {
  'permission_denied':
      'আপনার এই কাজের অনুমতি নেই। | Permission Denied',
  'offline_mode':
      'আপনি অফলাইন মোডে আছেন। ক্যাশ থেকে ডেটা ব্যবহার করা হচ্ছে। | '
          'You are in offline mode. Using cached data.',
  'stale_cache':
      'ডেটা ৭ দিন পুরানো। অনলাইন হলে রিফ্রেশ করুন। | '
          'Data is 7 days old. Refresh when online.',
  'firestore_timeout':
      'সার্ভার প্রতিক্রিয়াশীল নয়। পুনরায় চেষ্টা করছি... | '
          'Server is not responding. Retrying...',
  'role_load_failed':
      'ভূমিকা লোড করতে ব্যর্থ। | Failed to load role.',
};

/// Known role IDs in the system.
const kRoleIds = ['chw', 'supervisor', 'mother', 'admin', 'health_official'];

/// Cache TTL: 24 hours in milliseconds.
const kCacheTtlMs = 24 * 60 * 60 * 1000;

/// Maximum number of Firestore retry attempts.
const kFirestoreRetries = 3;

/// Firestore operation timeout in milliseconds.
const kFirestoreTimeoutMs = 3000;
