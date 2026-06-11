import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/risk_badge.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class ActionPlanHubScreen extends StatefulWidget {
  const ActionPlanHubScreen({super.key});

  @override
  State<ActionPlanHubScreen> createState() => _ActionPlanHubScreenState();
}

class _ActionPlanHubScreenState extends State<ActionPlanHubScreen> {
  Map<String, dynamic> _args = {};
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _args = (ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?) ??
          {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final result = _args['result'] as String? ?? 'normal';
    final childName = _args['child_name'] as String?;

    final riskStatus = result == 'severe'
        ? 'red'
        : result == 'moderate'
            ? 'yellow'
            : 'green';
    final headerColor = AppColors.riskForeground(riskStatus);
    final headerBg = AppColors.riskBackground(riskStatus);

    final (statusText, statusIcon) = switch (result) {
      'severe' => ('তীব্র অপুষ্টি', Icons.dangerous_rounded),
      'moderate' => ('মাঝারি ঝুঁকি', Icons.warning_amber_rounded),
      _ => ('স্বাভাবিক', Icons.check_circle_rounded),
    };

    final steps = switch (result) {
      'severe' => [
          _Step(
            number: 1,
            title: 'এখনই হাসপাতালে যান',
            icon: Icons.local_hospital_rounded,
            color: AppColors.riskRed,
            bullets: [
              'নিকটতম উপজেলা স্বাস্থ্য কমপ্লেক্সে যান',
              'থেরাপিউটিক ফিডিং প্রোগ্রামে ভর্তি করুন',
              'প্রতিদিন পুষ্টিকর রিডি-টু-ইউজ ফুড দিন',
            ],
            actionText: 'জরুরি সাহায্য',
            route: '/emergency_help',
          ),
          _Step(
            number: 2,
            title: 'রেফারেল লেটার নিন',
            icon: Icons.assignment_rounded,
            color: AppColors.riskRed,
            bullets: [
              'হাসপাতালে রেফারেল লেটার নিন',
              'ডাক্তারের পরামর্শ অনুযায়ী চলুন',
            ],
            actionText: 'রেফারেল লেটার',
            route: '/referral_letter',
            routeArgs: _args,
          ),
          _Step(
            number: 3,
            title: 'স্বাস্থ্যকর্মীর সাথে যোগাযোগ',
            icon: Icons.health_and_safety_rounded,
            color: AppColors.amber,
            bullets: [
              'নিকটতম স্বাস্থ্যকর্মীর সাথে যোগাযোগ করুন',
              'জাতীয় হেল্পলাইন ১৬৪৩০-এ কল করুন',
            ],
            actionText: 'সাহায্য চান',
            route: '/help_request_map',
          ),
        ],
      'moderate' => [
          _Step(
            number: 1,
            title: 'স্বাস্থ্যকর্মীর পরিদর্শন',
            icon: Icons.person_pin_rounded,
            color: AppColors.amber,
            bullets: [
              'দুই সপ্তাহের মধ্যে স্বাস্থ্যকর্মীর পরিদর্শন নিশ্চিত করুন',
              'ওজন ও উচ্চতা নিয়মিত পরীক্ষা করুন',
            ],
            actionText: 'সাহায্য চান',
            route: '/help_request_map',
          ),
          _Step(
            number: 2,
            title: l.localRecipes,
            icon: Icons.restaurant_rounded,
            color: AppColors.riskGreen,
            bullets: [
              'ক্যালোরি-সমৃদ্ধ স্থানীয় রান্নার রেসিপি দেখুন',
              'প্রতিদিন ৩-৫ বার খাওয়ানো নিশ্চিত করুন',
            ],
            actionText: l.localRecipes,
            route: '/local_recipes',
          ),
          _Step(
            number: 3,
            title: 'পুষ্টি শিক্ষা',
            icon: Icons.school_rounded,
            color: AppColors.primary,
            bullets: [
              'পুষ্টি বিষয়ক শিক্ষামূলক ভিডিও দেখুন',
              'কুইজে অংশ নিন এবং XP অর্জন করুন',
            ],
            actionText: 'অ্যাকাডেমি',
            route: '/academy_home',
          ),
        ],
      _ => [
          _Step(
            number: 1,
            title: 'সুষম পুষ্টি বজায় রাখুন',
            icon: Icons.restaurant_rounded,
            color: AppColors.riskGreen,
            bullets: [
              'বিভিন্ন ধরনের শাকসবজি ও ফলমূল দিন',
              'প্রতিদিন পরিমিত পরিমাণে খাবার দিন',
            ],
            actionText: l.localRecipes,
            route: '/local_recipes',
          ),
          _Step(
            number: 2,
            title: 'শিক্ষামূলক পাঠ',
            icon: Icons.school_rounded,
            color: AppColors.primary,
            bullets: [
              'শিশুর পুষ্টি সম্পর্কে আরও জানুন',
              'সুপার মম অ্যাকাডেমিতে যোগ দিন',
            ],
            actionText: 'অ্যাকাডেমি',
            route: '/academy_home',
          ),
          _Step(
            number: 3,
            title: l.reminders,
            icon: Icons.calendar_month_rounded,
            color: const Color(0xFF7B1FA2),
            bullets: [
              '৩ মাস পর পুনরায় স্ক্যান করুন',
              'নিয়মিত ওজন পরীক্ষা করুন',
            ],
            actionText: 'পরবর্তী স্ক্যান',
            route: '/scan_entry',
          ),
        ],
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.quickActions, style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Risk status banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: headerBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: headerColor.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: headerColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(statusIcon, color: headerColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (childName != null) ...[
                          Text(childName,
                              style: AppTextStyles.titleSm
                                  .copyWith(color: AppColors.textPrimary)),
                          const SizedBox(height: 4),
                        ],
                        RiskBadge(status: riskStatus, large: childName == null),
                        const SizedBox(height: 4),
                        Text(
                          'নিচের পদক্ষেপগুলি অনুসরণ করুন',
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Step count header
            Row(
              children: [
                Text('পরামর্শ পদক্ষেপ', style: AppTextStyles.titleSm),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: headerColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${steps.length}টি পদক্ষেপ',
                    style: AppTextStyles.bodySm.copyWith(
                        color: headerColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Numbered expansion steps
            ...steps.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _StepTile(step: s),
                )),

            const SizedBox(height: 8),

            // AI chatbot shortcut footer
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/ai_chatbot'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.smart_toy_rounded,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'আরও সাহায্য দরকার?',
                            style: AppTextStyles.labelMd
                                .copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'AI পুষ্টি সহকারীর সাথে কথা বলুন',
                            style: AppTextStyles.bodySm.copyWith(
                                color: Colors.white.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Step {
  final int number;
  final String title;
  final IconData icon;
  final Color color;
  final List<String> bullets;
  final String actionText;
  final String route;
  final Map<String, dynamic>? routeArgs;

  const _Step({
    required this.number,
    required this.title,
    required this.icon,
    required this.color,
    required this.bullets,
    required this.actionText,
    required this.route,
    this.routeArgs,
  });
}

class _StepTile extends StatelessWidget {
  final _Step step;
  const _StepTile({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: step.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${step.number}',
                style: AppTextStyles.labelMd.copyWith(
                    color: step.color, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          title: Row(
            children: [
              Icon(step.icon, color: step.color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(step.title,
                    style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...step.bullets.map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                                color: step.color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(b,
                                style: AppTextStyles.bodyMd
                                    .copyWith(color: AppColors.textSecondary,
                                        height: 1.4)),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      step.route,
                      arguments: step.routeArgs,
                    ),
                    icon: Icon(Icons.arrow_forward_rounded,
                        color: step.color, size: 16),
                    label: Text(
                      step.actionText,
                      style: AppTextStyles.bodyMd.copyWith(
                          color: step.color, fontWeight: FontWeight.w600),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      backgroundColor: step.color.withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
