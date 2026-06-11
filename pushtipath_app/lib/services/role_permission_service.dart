import 'package:pushtipath_app/models/user.dart';

/// Simple role-based permission service for feature-level access control.
/// Provides high-level methods like canScan(), canView(), etc.
class RolePermissionService {
  final User user;

  RolePermissionService({required this.user});

  // ── Scanning Permissions ───────────────────────────────────────────────────

  /// Whether user can scan a specific child.
  /// - Mother: can scan own children only
  /// - CHW: can scan any child in their area
  /// - Volunteer: can scan assigned children only
  bool canScanChild(String childMotherId, {String? childId}) {
    return switch (user.role) {
      UserRole.guardian => childMotherId == user.id,
      UserRole.chw => true, // CHW can scan any child
      UserRole.volunteer =>
        user.assignedChildrenIds?.contains(childId) ?? false,
    };
  }

  /// Get list of child IDs that user can scan.
  /// Returns full list for CHW (they'll filter from available),
  /// but actual scanning is restricted at scan_entry_screen level.
  bool canAccessScanFeature() {
    return switch (user.role) {
      UserRole.guardian => true,
      UserRole.chw => true,
      UserRole.volunteer => user.assignedChildrenIds?.isNotEmpty ?? false,
    };
  }

  // ── Children Viewing Permissions ───────────────────────────────────────────

  /// Whether user can view a specific child's data.
  bool canViewChildData(String childMotherId, {String? childId}) {
    return switch (user.role) {
      UserRole.guardian => childMotherId == user.id,
      UserRole.chw => true, // CHW can view any child
      UserRole.volunteer =>
        user.assignedChildrenIds?.contains(childId) ?? false,
    };
  }

  /// Whether user can edit a child's profile/data.
  /// Only mother and CHW can edit, volunteers are read-only.
  bool canEditChildData(String childMotherId) {
    return switch (user.role) {
      UserRole.guardian => childMotherId == user.id,
      UserRole.chw => true,
      UserRole.volunteer => false,
    };
  }

  // ── Community Features ─────────────────────────────────────────────────────

  /// Whether user can view community heatmap.
  bool canViewCommunityHeatmap() => true; // All roles can view

  /// Whether user can edit/manage community features (mark children, assign volunteers).
  bool canEditCommunityData() {
    return switch (user.role) {
      UserRole.guardian => false,
      UserRole.chw => true,
      UserRole.volunteer => false,
    };
  }

  /// Whether user can view active helpers map.
  bool canViewActiveHelpers() => true; // All roles can view

  /// Whether user can update their own location (for CHW/Volunteer).
  bool canUpdateLocation() {
    return switch (user.role) {
      UserRole.guardian => false,
      UserRole.chw => true,
      UserRole.volunteer => true,
    };
  }

  // ── Chat Permissions ──────────────────────────────────────────────────────

  /// Whether user can chat with someone based on their role.
  /// - Mother: only with CHW
  /// - CHW: with Mothers and Volunteers
  /// - Volunteer: with CHW and assigned mothers
  bool canChatWith(UserRole recipientRole) {
    return switch (user.role) {
      UserRole.guardian => recipientRole == UserRole.chw,
      UserRole.chw => recipientRole == UserRole.guardian || recipientRole == UserRole.volunteer,
      UserRole.volunteer => recipientRole == UserRole.chw,
    };
  }

  // ── Task Permissions (Volunteer Tasks) ──────────────────────────────────────

  /// Whether user can create/assign tasks.
  bool canCreateTasks() {
    return user.role == UserRole.chw;
  }

  /// Whether user can view tasks.
  bool canViewTasks() {
    return switch (user.role) {
      UserRole.guardian => false,
      UserRole.chw => true,
      UserRole.volunteer => true,
    };
  }

  /// Whether user can complete/update tasks.
  bool canCompleteTasks() {
    return user.role == UserRole.volunteer;
  }

  // ── Dashboard Permissions ──────────────────────────────────────────────────

  /// Whether user should see a dashboard.
  bool hasDashboard() {
    return switch (user.role) {
      UserRole.guardian => false, // Mother doesn't have dashboard
      UserRole.chw => true,
      UserRole.volunteer => true,
    };
  }

  /// Get dashboard type for user.
  String? getDashboardType() {
    return switch (user.role) {
      UserRole.guardian => null,
      UserRole.chw => 'chw_dashboard',
      UserRole.volunteer => 'volunteer_dashboard',
    };
  }

  // ── Verification Permissions (CHW) ───────────────────────────────────────

  /// Whether user needs to complete verification.
  bool needsVerification() {
    return user.role == UserRole.chw &&
           (user.verificationStatus == null || user.verificationStatus == 'pending');
  }

  /// Whether user is verified.
  bool isVerified() {
    return user.role != UserRole.chw || user.verificationStatus == 'verified';
  }

  // ── Feature Visibility ──────────────────────────────────────────────────────

  /// Whether to show academy teach mode (CHW can teach, mothers/volunteers learn).
  bool canTeachAcademy() {
    return user.role == UserRole.chw;
  }

  /// Whether to show volunteer management features.
  bool canManageVolunteers() {
    return user.role == UserRole.chw;
  }

  /// Whether to show "Add Child" feature.
  bool canAddChildren() {
    return user.role == UserRole.guardian;
  }

  // ── Access Denial Messages ──────────────────────────────────────────────────

  /// Get a friendly error message for denied access.
  String getAccessDeniedMessage(String feature) {
    return switch (user.role) {
      UserRole.guardian => 'এই বৈশিষ্ট্যটি শুধুমাত্র স্বাস্থ্যকর্মী এবং স্বেচ্ছাসেবীদের জন্য।',
      UserRole.chw => 'আপনার এই অনুমতি নেই।',
      UserRole.volunteer => 'এই বৈশিষ্ট্যটি আপনার জন্য উপলব্ধ নয়।',
    };
  }
}
