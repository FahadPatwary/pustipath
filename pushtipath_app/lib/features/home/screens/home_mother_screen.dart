import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/router/app_router.dart';
import 'package:pushtipath_app/core/widgets/app_drawer.dart';
import 'package:pushtipath_app/core/widgets/empty_state.dart';
import 'package:pushtipath_app/core/widgets/pushti_card.dart';
import 'package:pushtipath_app/core/widgets/risk_badge.dart';
import 'package:pushtipath_app/core/widgets/section_header.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/child_service.dart';
import 'package:pushtipath_app/services/offline_cache_service.dart';

class HomeMotherScreen extends StatefulWidget {
  const HomeMotherScreen({super.key});

  @override
  State<HomeMotherScreen> createState() => _HomeMotherScreenState();
}

class _HomeMotherScreenState extends State<HomeMotherScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadChildren());
  }

  void _loadChildren() {
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    if (userId != null) {
      context.read<ChildService>().fetchChildren(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watch<FirebaseAuthService>().currentUser;
    final childService = context.watch<ChildService>();
    final displayName = user?.firstName ?? user?.fullName.split(' ').firstOrNull ?? 'বন্ধু';
    final roleLabel = user?.role.displayName ?? 'মা / অভিভাবক';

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
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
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
              roleLabel,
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
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => _loadChildren(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Offline banner
              Consumer<OfflineCacheService>(
                builder: (_, svc, __) => svc.isOnline
                    ? const SizedBox.shrink()
                    : Container(
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.amber.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.wifi_off,
                                color: AppColors.amber, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'ইন্টারনেট নেই — অফলাইন মোডে চলছে',
                                style: AppTextStyles.bodySm
                                    .copyWith(color: AppColors.amber),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),

              // ── Hero summary card ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _HeroSummaryCard(
                    childService: childService, onScanTap: () {
                  Navigator.pushNamed(context, '/scan_entry');
                }),
              ),

              // ── Children section ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: SectionHeader(
                  title: 'আমার শিশুরা',
                  actionLabel: '+ যোগ করুন',
                  onAction: () =>
                      Navigator.pushNamed(context, AppRouter.addChild),
                ),
              ),
              _buildChildList(context, l, childService),

              // ── Quick Actions ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: SectionHeader(title: 'দ্রুত অ্যাকশন'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _QuickActionsGrid(childService: childService),
              ),

              // ── Today's tasks ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: SectionHeader(title: 'আজকের কাজ'),
              ),
              _buildTasksList(context, l),

              // ── Dashboard button ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/mother_dashboard'),
                    icon: const Icon(Icons.dashboard_rounded),
                    label: const Text('আমার অন্তর্দৃষ্টি দেখুন'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                  ),
                ),
              ),

              // ── Nearby workers ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: SectionHeader(title: l.nearbyHealthWorkers),
              ),
              _buildNearbyCard(context, l),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, l),
    );
  }

  Widget _buildChildList(
    BuildContext context,
    AppLocalizations l,
    ChildService childService,
  ) {
    if (childService.isLoading) {
      return const SizedBox(
        height: 180,
        child: Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (childService.children.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: EmptyState(
          icon: Icons.child_care_rounded,
          title: 'কোনো শিশু যোগ হয়নি',
          subtitle: 'নিচের বাটনে ট্যাপ করে প্রথম শিশুর তথ্য দিন।',
          actionLabel: l.addChild,
          onAction: () => Navigator.pushNamed(context, AppRouter.addChild),
        ),
      );
    }

    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: childService.children.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) =>
            _ChildCard(child: childService.children[i]),
      ),
    );
  }

  Widget _buildTasksList(BuildContext context, AppLocalizations l) {
    final tasks = [
      (
        icon: Icons.lightbulb_rounded,
        color: AppColors.primary,
        title: 'পুষ্টি পরামর্শ',
        subtitle: 'ভিটামিন-এ সমৃদ্ধ খাবার দিন',
        route: '/action_plan_hub',
      ),
      (
        icon: Icons.water_drop_rounded,
        color: AppColors.amber,
        title: 'পর্যাপ্ত পানি',
        subtitle: 'আজ শিশুকে পর্যাপ্ত পানি পান করান',
        route: '',
      ),
      (
        icon: Icons.calendar_month_rounded,
        color: const Color(0xFF1565C0),
        title: 'পরবর্তী চেকআপ',
        subtitle: 'পরবর্তী স্বাস্থ্য পরীক্ষার সময় নির্ধারণ করুন',
        route: '/notifications',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: tasks.map((t) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TaskItem(
              icon: t.icon,
              color: t.color,
              title: t.title,
              subtitle: t.subtitle,
              onTap: t.route.isNotEmpty
                  ? () => Navigator.pushNamed(context, t.route)
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNearbyCard(BuildContext context, AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/help_request_map'),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryDark, AppColors.primary],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.map_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l.activeHelpersAround,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'মানচিত্রে দেখুন →',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBar _buildBottomNav(BuildContext context, AppLocalizations l) {
    return BottomNavigationBar(
      currentIndex: 0,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textMuted,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.surfaceCard,
      elevation: 8,
      selectedFontSize: 0,
      unselectedFontSize: 0,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.document_scanner_rounded), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.groups_rounded), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: ''),
      ],
      onTap: (i) {
        if (i == 1) Navigator.pushNamed(context, '/scan_entry');
        else if (i == 2) Navigator.pushNamed(context, '/community_heatmap');
        else if (i == 3) Navigator.pushNamed(context, '/academy_home');
        else if (i == 4) Navigator.pushNamed(context, '/profile');
      },
    );
  }
}

// ─── Hero summary card ────────────────────────────────────────────────────────

class _HeroSummaryCard extends StatelessWidget {
  final ChildService childService;
  final VoidCallback onScanTap;

  const _HeroSummaryCard({
    required this.childService,
    required this.onScanTap,
  });

  @override
  Widget build(BuildContext context) {
    final children = childService.children;
    final total = children.length;
    final atRisk = children.where((c) => c.currentRiskStatus == 'red').length;
    final normal = children.where((c) =>
        c.currentRiskStatus == null || c.currentRiskStatus == 'green').length;
    final scanText = total == 0
        ? 'কোনো শিশু যোগ করা হয়নি'
        : '$normal জন স্বাভাবিক অবস্থায়';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF00C060)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circle
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'সারসংক্ষেপ',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '$total',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'জন শিশু',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (atRisk > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF6B6B),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$atRisk ঝুঁকিতে',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      scanText,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onScanTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.camera_alt_rounded,
                                size: 14, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text(
                              'স্ক্যান',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Child card ───────────────────────────────────────────────────────────────

class _ChildCard extends StatelessWidget {
  final Child child;
  const _ChildCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isFemale = child.gender == 'female';
    final avatarBg =
        isFemale ? const Color(0xFFFCE4EC) : const Color(0xFFE3F2FD);
    final avatarFg = isFemale ? const Color(0xFFC2185B) : const Color(0xFF1565C0);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRouter.childProfile,
        arguments: {'child': child},
      ),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: avatarBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFemale ? Icons.girl_rounded : Icons.boy_rounded,
                size: 28,
                color: avatarFg,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              child.name,
              style: AppTextStyles.labelMd.copyWith(color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              child.ageDisplay,
              style: AppTextStyles.bodySm,
            ),
            const SizedBox(height: 8),
            RiskBadge(status: child.currentRiskStatus ?? 'green'),
          ],
        ),
      ),
    );
  }
}

// ─── Quick actions 2×2 grid ───────────────────────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  final ChildService childService;
  const _QuickActionsGrid({required this.childService});

  @override
  Widget build(BuildContext context) {
    final firstChild =
        childService.children.isNotEmpty ? childService.children.first : null;

    final actions = [
      (
        icon: Icons.document_scanner_rounded,
        color: AppColors.primary,
        label: 'স্ক্যান',
        subtitle: 'পুষ্টি যাচাই',
        onTap: () => Navigator.pushNamed(context, '/scan_entry'),
      ),
      (
        icon: Icons.show_chart_rounded,
        color: const Color(0xFF388E3C),
        label: 'বৃদ্ধি চার্ট',
        subtitle: firstChild?.name ?? 'শিশু যোগ করুন',
        onTap: firstChild != null
            ? () => Navigator.pushNamed(context, AppRouter.growthChart,
                arguments: firstChild)
            : () => Navigator.pushNamed(context, AppRouter.addChild),
      ),
      (
        icon: Icons.restaurant_menu_rounded,
        color: const Color(0xFF0D7377),
        label: 'রেসিপি',
        subtitle: 'পুষ্টিকর খাবার',
        onTap: () => Navigator.pushNamed(context, '/local_recipes'),
      ),
      (
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF7B1FA2),
        label: 'একাডেমি',
        subtitle: 'শিখুন ও বাড়ুন',
        onTap: () => Navigator.pushNamed(context, '/academy_home'),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: actions.map((a) {
        return PushtiCard(
          onTap: a.onTap,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: a.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(a.icon, color: a.color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      a.label,
                      style: AppTextStyles.labelMd.copyWith(color: a.color),
                    ),
                    Text(
                      a.subtitle,
                      style: AppTextStyles.bodySm,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─── Task item ────────────────────────────────────────────────────────────────

class _TaskItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _TaskItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PushtiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMd),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: AppTextStyles.bodySm,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
        ],
      ),
    );
  }
}
