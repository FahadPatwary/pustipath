import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

class Phase5Drawer extends StatelessWidget {
  const Phase5Drawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watch<FirebaseAuthService>().currentUser;
    final displayName = user?.fullName ?? user?.firstName ?? l.drawerUser;
    final roleLabel = user == null ? l.drawerUser : _roleLabel(l, user.role);
    final role = user?.role ?? UserRole.guardian;

    return Drawer(
      backgroundColor: AppColors.surfaceCard,
      child: Column(
        children: [
          // Gradient header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getRoleIcon(role),
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l.pushtipath,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        roleLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Menu items (role-aware)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: _buildMenuItems(context, l, role),
            ),
          ),

          // Version footer
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Text(
              'PushtiPath v1.0.0',
              style: AppTextStyles.bodySm,
            ),
          ),
        ],
      ),
    );
  }

  String _roleLabel(AppLocalizations l, UserRole role) {
    return switch (role) {
      UserRole.guardian => l.roleGuardian,
      UserRole.chw => l.roleChw,
      UserRole.volunteer => l.roleVolunteer,
    };
  }

  IconData _getRoleIcon(UserRole role) {
    return switch (role) {
      UserRole.guardian => Icons.child_care_rounded,
      UserRole.chw => Icons.medical_services_rounded,
      UserRole.volunteer => Icons.volunteer_activism,
    };
  }

  List<Widget> _buildMenuItems(
      BuildContext context, AppLocalizations l, UserRole role) {
    final items = <Widget>[];

    switch (role) {
      case UserRole.guardian:
        items.addAll(_guardianMenuItems(context, l));
      case UserRole.chw:
        items.addAll(_chwMenuItems(context, l));
      case UserRole.volunteer:
        items.addAll(_volunteerMenuItems(context, l));
    }

    return items;
  }

  List<Widget> _guardianMenuItems(BuildContext context, AppLocalizations l) {
    return [
      _GroupLabel(l.drawerMyFamily),
      _DrawerItem(Icons.child_care_rounded, l.drawerMyChildren, '/home_mother', context),
      _DrawerItem(Icons.add_rounded, l.addChild, '/add_child', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerHealth),
      _DrawerItem(Icons.camera_alt_rounded, l.drawerNutritionScan, '/scan_entry', context),
      _DrawerItem(Icons.trending_up_rounded, l.growthChart, '/growth_chart', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerEducation),
      _DrawerItem(Icons.school_rounded, l.academy, '/academy_home', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerCommunity),
      _DrawerItem(Icons.map_rounded, l.communityHeatmap, '/community_heatmap', context),
      _DrawerItem(Icons.location_on_rounded, l.drawerNearbyHelpers, '/active_helpers', context),
      _DrawerItem(Icons.chat_bubble_outline_rounded, l.chatCalls, '/chat_list', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerSupport),
      _DrawerItem(Icons.emergency_rounded, l.emergencyHelp, '/emergency_help', context),
      _DrawerItem(Icons.info_outline_rounded, l.impactAbout, '/impact_about', context),
      const SizedBox(height: 8),
      _GroupLabel(l.settings),
      _DrawerItem(Icons.settings_rounded, l.settings, '/settings', context),
    ];
  }

  List<Widget> _chwMenuItems(BuildContext context, AppLocalizations l) {
    return [
      _GroupLabel(l.drawerMyWork),
      _DrawerItem(Icons.home_rounded, l.drawerHome, '/home_chw', context),
      _DrawerItem(Icons.location_on_rounded, l.drawerMyArea, '/community_heatmap', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerHealthManagement),
      _DrawerItem(Icons.camera_alt_rounded, l.drawerScan, '/scan_entry', context),
      _DrawerItem(Icons.people_rounded, l.drawerAllChildren, '/help_request_map', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerTeamManagement),
      _DrawerItem(Icons.volunteer_activism, l.drawerVolunteerAssignment, '/volunteer_tasks', context),
      _DrawerItem(Icons.location_on_rounded, l.drawerActiveHelpers, '/active_helpers', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerCommunication),
      _DrawerItem(Icons.chat_bubble_outline_rounded, l.chatCalls, '/chat_list', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerSupport),
      _DrawerItem(Icons.info_outline_rounded, l.impactAbout, '/impact_about', context),
      const SizedBox(height: 8),
      _GroupLabel(l.settings),
      _DrawerItem(Icons.verified_user_rounded, l.drawerMyVerification, '/chw_verification', context),
      _DrawerItem(Icons.settings_rounded, l.settings, '/settings', context),
    ];
  }

  List<Widget> _volunteerMenuItems(BuildContext context, AppLocalizations l) {
    return [
      _GroupLabel(l.drawerMyTasksSection),
      _DrawerItem(Icons.home_rounded, l.drawerHome, '/home_volunteer', context),
      _DrawerItem(Icons.task_alt_rounded, l.myTasks, '/volunteer_tasks', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerSupport),
      _DrawerItem(Icons.location_on_rounded, l.drawerHelpAroundMe, '/active_helpers', context),
      _DrawerItem(Icons.chat_bubble_outline_rounded, l.chatCalls, '/chat_list', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerCommunity),
      _DrawerItem(Icons.map_rounded, l.communityHeatmap, '/community_heatmap', context),
      const SizedBox(height: 8),
      _GroupLabel(l.drawerEducation),
      _DrawerItem(Icons.school_rounded, l.academy, '/academy_home', context),
      const SizedBox(height: 8),
      _GroupLabel(l.settings),
      _DrawerItem(Icons.settings_rounded, l.settings, '/settings', context),
      _DrawerItem(Icons.info_outline_rounded, l.impactAbout, '/impact_about', context),
    ];
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.sectionCap,
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final BuildContext parentContext;

  const _DrawerItem(this.icon, this.label, this.route, this.parentContext);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 18),
      ),
      title: Text(label, style: AppTextStyles.bodyMd.copyWith(color: AppColors.textPrimary)),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(parentContext, route);
      },
    );
  }
}
