import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/app_drawer.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/task_service.dart';

class HomeChwScreen extends StatefulWidget {
  const HomeChwScreen({super.key});

  @override
  State<HomeChwScreen> createState() => _HomeChwScreenState();
}

class _HomeChwScreenState extends State<HomeChwScreen> {
  final TaskService _taskService = TaskService();
  User? _user;
  bool _tasksLoaded = false;

  int _pending = 0;
  int _completed = 0;
  int _total = 0;
  List<Map<String, dynamic>> _recent = [];
  Map<String, String> _volunteerNames = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _user ??= context.read<FirebaseAuthService>().currentUser;
    if (!_tasksLoaded && _user != null) {
      _tasksLoaded = true;
      _loadTasks();
    }
  }

  Future<void> _loadTasks() async {
    final user = _user;
    if (user == null) return;
    final results = await Future.wait([
      _taskService.fetchTasksByRole(user),
      _taskService.fetchVolunteers(),
    ]);
    if (!mounted) return;
    final tasks = results[0];
    final vols = results[1];
    setState(() {
      _total = tasks.length;
      _completed = tasks.where((t) => t['status'] == 'completed').length;
      _pending = _total - _completed;
      _recent = tasks.take(3).toList();
      _volunteerNames = {
        for (final v in vols) v['id'] as String: v['name'] as String,
      };
    });
  }

  String _volunteerLabel(Map<String, dynamic> task) {
    final ids = (task['assignedVolunteers'] as List?)?.cast<String>() ?? [];
    if (ids.isEmpty) return '—';
    return ids.map((id) => _volunteerNames[id] ?? 'স্বেচ্ছাসেবী').join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<FirebaseAuthService>().currentUser;
    final displayName = user?.firstName ?? user?.fullName ?? 'স্বাস্থ্যকর্মী';
    final verificationStatus = user?.verificationStatus ?? 'pending';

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
            Text('স্বাগতম, $displayName!',
                style: AppTextStyles.titleSm.copyWith(height: 1.2)),
            Text('স্বাস্থ্যকর্মী',
                style: AppTextStyles.bodySm.copyWith(height: 1.2)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: AppColors.textPrimary),
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadTasks,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            if (verificationStatus != 'verified') _verificationBanner(verificationStatus),

            // ── Responsibilities ──────────────────────────────────────────
            _sectionTitle('আমার দায়িত্ব'),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.chat_bubble_outline_rounded,
                      color: const Color(0xFF3B82F6),
                      title: 'চ্যাট ও কল',
                      subtitle: 'অভিভাবকদের সাথে',
                      onTap: () => Navigator.pushNamed(context, '/chat_list'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.assignment_turned_in_outlined,
                      color: AppColors.primary,
                      title: 'ভলান্টিয়ার কাজ',
                      subtitle: 'বরাদ্দ ও মনিটরিং',
                      onTap: () => Navigator.pushNamed(context, '/chw_tasks'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.qr_code_scanner_rounded,
                      color: Colors.teal,
                      title: 'পুষ্টি স্ক্যান',
                      subtitle: 'শিশুর পরীক্ষা',
                      onTap: () => Navigator.pushNamed(context, '/scan_entry'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.location_on_outlined,
                      color: Colors.deepPurple,
                      title: 'আমার এলাকা',
                      subtitle: 'কভারেজ ম্যাপ',
                      onTap: () =>
                          Navigator.pushNamed(context, '/community_heatmap'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Task monitoring ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('কাজ মনিটরিং', style: AppTextStyles.titleMd),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/chw_tasks'),
                    child: Text('ব্যবস্থাপনা →',
                        style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      count: _total,
                      label: 'মোট',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(
                      count: _pending,
                      label: 'চলমান',
                      color: Colors.orange.shade800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(
                      count: _completed,
                      label: 'সম্পন্ন',
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Recent assigned tasks preview
            if (_recent.isNotEmpty) ...[
              _sectionTitle('সাম্প্রতিক বরাদ্দকৃত কাজ'),
              const SizedBox(height: 8),
              ..._recent.map((t) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: _RecentTaskTile(
                      title: (t['title'] as String?) ?? 'কাজ',
                      volunteer: _volunteerLabel(t),
                      status: (t['status'] as String?) ?? 'pending',
                      onTap: () => Navigator.pushNamed(context, '/chw_tasks'),
                    ),
                  )),
            ] else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'এখনও কোনো কাজ বরাদ্দ করেননি। স্বেচ্ছাসেবীদের কাজ দিতে "ভলান্টিয়ার কাজ" এ যান।',
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.primaryDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // Dashboard link
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/chw_dashboard'),
                  icon: const Icon(Icons.dashboard_outlined),
                  label: const Text('বিস্তারিত ড্যাশবোর্ড'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        backgroundColor: AppColors.surfaceCard,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 0,
        unselectedFontSize: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_turned_in_outlined), label: 'Tasks'),
          BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt_rounded), label: 'Scan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/chw_tasks');
          if (index == 2) Navigator.pushNamed(context, '/scan_entry');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(title, style: AppTextStyles.titleMd),
      );

  Widget _verificationBanner(String status) {
    final isRejected = status == 'rejected';
    final color = isRejected ? AppColors.riskRed : Colors.orange.shade800;
    final message = isRejected
        ? 'আপনার নিবন্ধন প্রত্যাখ্যাত হয়েছে। বিস্তারিত জানতে সহায়তা কেন্দ্রে যোগাযোগ করুন।'
        : 'আপনার অ্যাকাউন্টটি অনুমোদনের অপেক্ষায় আছে। অনুমোদনের পর আপনি এলাকায় নিযুক্ত হবেন।';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(isRejected ? Icons.cancel_rounded : Icons.hourglass_top_rounded,
                color: color, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: AppTextStyles.bodySm.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(title,
                style: AppTextStyles.titleSm
                    .copyWith(fontSize: 14, color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text(subtitle,
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  const _MiniStat(
      {required this.count, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Text('$count', style: AppTextStyles.titleMd.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _RecentTaskTile extends StatelessWidget {
  final String title;
  final String volunteer;
  final String status;
  final VoidCallback onTap;

  const _RecentTaskTile({
    required this.title,
    required this.volunteer,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'completed' => ('সম্পন্ন', Colors.green.shade700),
      'in_progress' => ('চলমান', Colors.blue.shade700),
      _ => ('অপেক্ষমাণ', Colors.orange.shade800),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.assignment_outlined, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.bodyMd
                          .copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(volunteer,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(label,
                  style: AppTextStyles.labelSm
                      .copyWith(color: color, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
