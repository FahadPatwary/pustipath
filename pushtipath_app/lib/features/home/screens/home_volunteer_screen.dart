import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/app_drawer.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/task_service.dart';

class HomeVolunteerScreen extends StatefulWidget {
  const HomeVolunteerScreen({super.key});

  @override
  State<HomeVolunteerScreen> createState() => _HomeVolunteerScreenState();
}

class _HomeVolunteerScreenState extends State<HomeVolunteerScreen> {
  final TaskService _taskService = TaskService();
  List<Map<String, dynamic>> _tasks = [];
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  User? _user;
  bool _subscribed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _user ??= context.read<FirebaseAuthService>().currentUser;
    if (!_subscribed && _user != null) {
      _subscribed = true;
      _sub = _taskService.watchTasksByRole(_user!).listen((tasks) {
        if (mounted) setState(() => _tasks = tasks);
      }, onError: (e) => debugPrint('[VolHome] stream error: $e'));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<FirebaseAuthService>().currentUser;
    final displayName = user?.firstName ?? user?.fullName ?? 'স্বেচ্ছাসেবী';
    final assignedChildrenCount = user?.assignedChildrenIds?.length ?? 0;

    final pendingCount =
        _tasks.where((t) => (t['status'] as String?) != 'completed').length;
    final completedTasks =
        _tasks.where((t) => (t['status'] as String?) == 'completed').toList();
    final completedCount = completedTasks.length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      drawer: const Phase5Drawer(),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 64,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'স্বাগতম, $displayName!',
              style: AppTextStyles.titleSm.copyWith(height: 1.2),
            ),
            Text(
              'স্বেচ্ছাসেবী',
              style: AppTextStyles.bodySm.copyWith(height: 1.2),
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded,
                    color: AppColors.textPrimary),
                onPressed: () =>
                    Navigator.pushNamed(context, '/notifications'),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.riskRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Primary action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/volunteer_tasks'),
                      icon: const Icon(Icons.task_alt_rounded),
                      label: const Text('আমার কাজগুলি দেখুন'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.purple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/volunteer_dashboard'),
                      icon: const Icon(Icons.dashboard_rounded),
                      label: const Text('আমার ড্যাশবোর্ড'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.purple.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.task_alt_rounded,
                      iconColor: Colors.purple,
                      bgColor: Colors.purple.withValues(alpha: 0.1),
                      count: '$pendingCount',
                      label: 'পেন্ডিং কাজ',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.check_circle_rounded,
                      iconColor: Colors.green,
                      bgColor: Colors.green.withValues(alpha: 0.1),
                      count: '$completedCount',
                      label: 'সম্পন্ন',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.child_care_rounded,
                      iconColor: AppColors.primary,
                      bgColor: AppColors.primary50,
                      count: '$assignedChildrenCount',
                      label: 'নির্ধারিত সন্তান',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Assigned children section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'আমার নির্ধারিত সন্তান',
                style: AppTextStyles.titleMd,
              ),
            ),
            const SizedBox(height: 12),
            if (assignedChildrenCount == 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.child_care_rounded,
                          size: 40,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'এখনও কোনো সন্তান নির্ধারিত হয়নি',
                          style: AppTextStyles.bodyMd
                              .copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // Recent activity section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'সম্প্রতি সম্পন্ন কাজ',
                style: AppTextStyles.titleMd,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: completedTasks.isEmpty
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Center(
                        child: Text(
                          'সম্পন্ন কাজ এখানে দেখা যাবে',
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  : Column(
                      children: completedTasks.take(3).map((t) {
                        final title = (t['title'] as String?) ?? 'কাজ';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green.shade600, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(title,
                                    style: AppTextStyles.bodyMd,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 24),

            // Quick actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'দ্রুত কাজ',
                style: AppTextStyles.titleMd,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _QuickActionButton(
                    icon: Icons.location_on_rounded,
                    label: 'কাছাকাছি সাহায্য খুঁজুন',
                    onTap: () =>
                        Navigator.pushNamed(context, '/active_helpers'),
                  ),
                  const SizedBox(height: 10),
                  _QuickActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'চ্যাট',
                    onTap: () => Navigator.pushNamed(context, '/chat_list'),
                  ),
                  const SizedBox(height: 10),
                  _QuickActionButton(
                    icon: Icons.map_rounded,
                    label: 'এলাকার হিটম্যাপ',
                    onTap: () =>
                        Navigator.pushNamed(context, '/community_heatmap'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String count;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            count,
            style: AppTextStyles.titleSm.copyWith(color: iconColor),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
