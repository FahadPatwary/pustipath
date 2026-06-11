import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';
import 'package:pushtipath_app/services/task_service.dart';

class VolunteerTasksScreen extends StatefulWidget {
  const VolunteerTasksScreen({super.key});

  @override
  State<VolunteerTasksScreen> createState() => _VolunteerTasksScreenState();
}

class _VolunteerTasksScreenState extends State<VolunteerTasksScreen> {
  int _tabIndex = 0;

  final TaskService _taskService = TaskService();
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;
  bool _loaded = false;
  User? _user;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _user = context.read<FirebaseAuthService>().currentUser;
    _subscribe();
  }

  /// Live subscription — tasks appear and update in real time (e.g. the moment
  /// a CHW assigns one), with no need to reopen the screen.
  void _subscribe() {
    final user = _user;
    if (user == null) {
      debugPrint('[VolTasks] currentUser is null — cannot load tasks');
      if (mounted) setState(() => _loading = false);
      return;
    }
    _sub?.cancel();
    _sub = _taskService.watchTasksByRole(user).listen(
      (tasks) {
        debugPrint('[VolTasks] uid=${user.id} live tasks=${tasks.length}');
        if (!mounted) return;
        setState(() {
          _tasks = tasks;
          _loading = false;
        });
      },
      onError: (e) {
        debugPrint('[VolTasks] stream error: $e');
        if (mounted) setState(() => _loading = false);
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _completeTask(String taskId) async {
    final user = _user;
    if (user == null) return;
    final ok = await _taskService.updateTaskStatus(
      taskId: taskId,
      status: 'completed',
      user: user,
    );
    if (!mounted) return;
    // The live stream auto-refreshes the list after the update.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'কাজটি সম্পন্ন হিসেবে চিহ্নিত হয়েছে।'
            : 'কাজ আপডেট করা যায়নি। আবার চেষ্টা করুন।'),
        backgroundColor: ok ? AppColors.primary : null,
      ),
    );
  }

  String _formatDue(dynamic dueDate) {
    final dt = dueDate is Timestamp ? dueDate.toDate() : null;
    if (dt == null) return '';
    return 'সময়সীমা: ${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = context.watch<FirebaseAuthService>().currentUser;
    final permissionService =
        user != null ? RolePermissionService(user: user) : null;
    final canCreateTasks = permissionService?.canCreateTasks() ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          l10n.volunteerTasks,
          style: AppTextStyles.titleSm.copyWith(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: false,
        actions: [
          // Only show "Add Task" button to CHW
          if (canCreateTasks)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppColors.primary),
                  tooltip: 'কাজ তৈরি করুন',
                  onPressed: () => _showAddTaskDialog(context),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: AppColors.primary),
                tooltip: 'বিজ্ঞপ্তি',
                onPressed: () =>
                    Navigator.pushNamed(context, '/notifications'),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _PointsCard(),
          ),
          const SizedBox(height: 12),
          _TabBar(
            index: _tabIndex,
            onTap: (i) => setState(() => _tabIndex = i),
          ),
          Expanded(child: _buildTabBody()),
        ],
      ),
    );
  }

  Widget _buildTabBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    final list = _tabIndex == 0
        ? _tasks.where((t) => (t['status'] as String?) != 'completed').toList()
        : _tasks.where((t) => (t['status'] as String?) == 'completed').toList();

    if (list.isEmpty) {
      return _emptyState(_tabIndex == 0
          ? 'এই মুহূর্তে কোনো চলমান কাজ নেই।'
          : 'এখনও কোনো সম্পন্ন কাজ নেই।');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _taskCard(list[i]),
      ),
    );
  }

  Widget _taskCard(Map<String, dynamic> t) {
    final completed = (t['status'] as String?) == 'completed';
    final title = (t['title'] as String?) ?? 'কাজ';
    final desc = (t['description'] as String?) ?? '';
    final subtitle = completed
        ? (desc.isNotEmpty ? '$desc • সম্পন্ন' : 'সম্পন্ন')
        : (desc.isNotEmpty ? desc : _formatDue(t['dueDate']));
    final canComplete = !completed && _canComplete;
    final accent = completed ? Colors.grey.shade600 : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              completed ? Icons.check_circle : Icons.assignment_outlined,
              color: accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color:
                        completed ? AppColors.textMuted : AppColors.textPrimary,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: canComplete
                ? () => _completeTask(t['id'] as String)
                : () => _showTaskDetail(title, subtitle),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: canComplete ? AppColors.primary : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                canComplete ? 'সম্পন্ন' : 'বিস্তারিত',
                style: AppTextStyles.labelSm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: canComplete ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('নতুন কাজ তৈরি করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'কাজের শিরোনাম',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: 'বিস্তারিত বিবরণ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('কাজ তৈরি হয়েছে!'),
                  backgroundColor: AppColors.primary,
                ),
              );
              Navigator.pop(ctx);
            },
            child: const Text('তৈরি করুন'),
          ),
        ],
      ),
    );
  }

  bool get _canComplete =>
      _user != null && RolePermissionService(user: _user!).canCompleteTasks();

  Widget _emptyState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(message,
                style:
                    AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  void _showTaskDetail(String title, String subtitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('কাজের বিবরণ', style: AppTextStyles.titleSm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.bodyMd),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(subtitle,
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.textMuted)),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ঠিক আছে',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'অর্জিত পয়েন্ট',
                        style: AppTextStyles.bodyMd.copyWith(
                            color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '১২৫০',
                        style: AppTextStyles.displayLg
                            .copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.emoji_events,
                        color: Colors.white, size: 32),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.trending_up,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text('+৫০%',
                        style: AppTextStyles.labelSm
                            .copyWith(color: Colors.white)),
                    const SizedBox(width: 6),
                    Text('গত সপ্তাহের তুলনায়',
                        style: AppTextStyles.bodySm.copyWith(
                            color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: -16,
            bottom: -16,
            child: Icon(Icons.stars,
                size: 100,
                color: Colors.white.withValues(alpha: 0.08)),
          ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _TabBar({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg.withValues(alpha: 0.97),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(child: _TabItem('চলমান কাজ', 0, index, onTap)),
          Expanded(child: _TabItem('সম্পন্ন', 1, index, onTap)),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final int idx;
  final int activeIdx;
  final ValueChanged<int> onTap;
  const _TabItem(this.label, this.idx, this.activeIdx, this.onTap);

  @override
  Widget build(BuildContext context) {
    final active = idx == activeIdx;
    return GestureDetector(
      onTap: () => onTap(idx),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
              color: active ? AppColors.primary : AppColors.textMuted),
        ),
      ),
    );
  }
}
