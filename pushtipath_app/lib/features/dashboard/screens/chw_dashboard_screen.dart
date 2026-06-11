import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/app_drawer.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

class ChwDashboardScreen extends StatefulWidget {
  const ChwDashboardScreen({super.key});

  @override
  State<ChwDashboardScreen> createState() => _ChwDashboardScreenState();
}

class _ChwDashboardScreenState extends State<ChwDashboardScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watch<FirebaseAuthService>().currentUser;
    final displayName = user?.firstName ?? 'স্বাস্থ্যকর্মী';
    final areaName = user?.upazila ?? 'আমার এলাকা';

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
              'স্বাস্থ্যকর্মী ড্যাশবোর্ড',
              style: AppTextStyles.titleSm.copyWith(height: 1.2),
            ),
            Text(
              displayName,
              style: AppTextStyles.bodySm.copyWith(height: 1.2),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: AppColors.textPrimary),
            onPressed: () =>
                Navigator.pushNamed(context, '/notifications'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area coverage card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: Colors.white, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'আমার এলাকা',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                areaName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Key metrics
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'প্রধান মেট্রিক্স',
                style: AppTextStyles.titleMd,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.child_care_rounded,
                      label: 'সন্তান',
                      value: '156',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.warning_amber_rounded,
                      label: 'ঝুঁকিপূর্ণ',
                      value: '23',
                      color: AppColors.riskRed,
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
                    child: _MetricCard(
                      icon: Icons.qr_code_scanner_rounded,
                      label: 'স্ক্যান',
                      value: '98',
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.volunteer_activism_rounded,
                      label: 'স্বেচ্ছাসেবী',
                      value: '12',
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Risk distribution
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'ঝুঁকি বিতরণ',
                style: AppTextStyles.titleMd,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _RiskBar(label: 'স্বাভাবিক', value: 133, percentage: 0.85),
                  const SizedBox(height: 10),
                  _RiskBar(label: 'মধ্যম ঝুঁকি', value: 15, percentage: 0.10),
                  const SizedBox(height: 10),
                  _RiskBar(label: 'উচ্চ ঝুঁকি', value: 8, percentage: 0.05),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recent scans
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'সম্প্রতি স্ক্যান করা',
                style: AppTextStyles.titleMd,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _ScanItem(
                    childName: 'রহিম আহমেদ',
                    motherName: 'ফাতিমা বেগম',
                    status: 'স্বাভাবিক',
                    statusColor: Colors.green,
                    time: '২ ঘণ্টা আগে',
                  ),
                  const SizedBox(height: 10),
                  _ScanItem(
                    childName: 'নিরা দেবী',
                    motherName: 'সুলতানা বেগম',
                    status: 'মধ্যম ঝুঁকি',
                    statusColor: Colors.orange,
                    time: '৫ ঘণ্টা আগে',
                  ),
                  const SizedBox(height: 10),
                  _ScanItem(
                    childName: 'সারা খানম',
                    motherName: 'আয়েশা খাতুন',
                    status: 'উচ্চ ঝুঁকি',
                    statusColor: AppColors.riskRed,
                    time: '১ দিন আগে',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/community_heatmap'),
                      icon: const Icon(Icons.map_rounded),
                      label: const Text('এলাকার হিটম্যাপ দেখুন'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('রিপোর্ট রপ্তানি শীঘ্রই আসছে!'),
                          backgroundColor: AppColors.primary,
                        ),
                      ),
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('রিপোর্ট রপ্তানি করুন'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.titleSm.copyWith(color: color),
          ),
          const SizedBox(height: 4),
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

class _RiskBar extends StatelessWidget {
  final String label;
  final int value;
  final double percentage;

  const _RiskBar({
    required this.label,
    required this.value,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: AppTextStyles.bodySm,
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              backgroundColor: AppColors.borderLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage > 0.5
                    ? AppColors.riskRed
                    : percentage > 0.2
                        ? Colors.orange
                        : Colors.green,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _ScanItem extends StatelessWidget {
  final String childName;
  final String motherName;
  final String status;
  final Color statusColor;
  final String time;

  const _ScanItem({
    required this.childName,
    required this.motherName,
    required this.status,
    required this.statusColor,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.check_circle_outline,
                color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  childName,
                  style: AppTextStyles.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  motherName,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status,
                  style: AppTextStyles.bodySm.copyWith(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
