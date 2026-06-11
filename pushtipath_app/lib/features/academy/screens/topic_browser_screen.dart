import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class TopicBrowserScreen extends StatelessWidget {
  const TopicBrowserScreen({super.key});

  static const _topics = [
    _Topic(
      titleBn: 'বুকের দুধ',
      titleEn: 'Breastfeeding',
      lessonCount: 6,
      icon: Icons.child_care_rounded,
      color: Color(0xFF0277BD),
    ),
    _Topic(
      titleBn: 'স্বাস্থ্যকর খাবার',
      titleEn: 'Healthy Food',
      lessonCount: 8,
      icon: Icons.eco_rounded,
      color: Color(0xFF2E7D32),
    ),
    _Topic(
      titleBn: 'মায়ের পুষ্টি',
      titleEn: "Mother's Nutrition",
      lessonCount: 5,
      icon: Icons.pregnant_woman_rounded,
      color: Color(0xFF6A1B9A),
    ),
    _Topic(
      titleBn: 'শিশুর বিকাশ',
      titleEn: 'Child Development',
      lessonCount: 7,
      icon: Icons.boy_rounded,
      color: Color(0xFFE65100),
    ),
    _Topic(
      titleBn: 'টিকাদান',
      titleEn: 'Immunization',
      lessonCount: 4,
      icon: Icons.vaccines_rounded,
      color: Color(0xFF00838F),
    ),
    _Topic(
      titleBn: 'পরিষ্কার-পরিচ্ছন্নতা',
      titleEn: 'Hygiene',
      lessonCount: 5,
      icon: Icons.clean_hands_rounded,
      color: Color(0xFF558B2F),
    ),
    _Topic(
      titleBn: 'রোগ প্রতিরোধ',
      titleEn: 'Disease Prevention',
      lessonCount: 6,
      icon: Icons.health_and_safety_rounded,
      color: Color(0xFFC62828),
    ),
    _Topic(
      titleBn: 'মানসিক স্বাস্থ্য',
      titleEn: 'Mental Health',
      lessonCount: 4,
      icon: Icons.psychology_rounded,
      color: Color(0xFF4527A0),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Text(
                l.chooseCategory,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 72,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _TopicCard(topic: _topics[i]),
                childCount: _topics.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Topic {
  final String titleBn;
  final String titleEn;
  final int lessonCount;
  final IconData icon;
  final Color color;

  const _Topic({
    required this.titleBn,
    required this.titleEn,
    required this.lessonCount,
    required this.icon,
    required this.color,
  });
}

class _TopicCard extends StatelessWidget {
  final _Topic topic;
  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/lesson_landing'),
      child: Container(
        padding: const EdgeInsets.all(16),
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
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: topic.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(topic.icon, color: topic.color, size: 28),
            ),
            const Spacer(),
            Text(
              topic.titleBn,
              style: AppTextStyles.titleSm,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              topic.titleEn,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: topic.color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${topic.lessonCount} পাঠ',
                    style: AppTextStyles.bodySm.copyWith(
                      color: topic.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 12, color: AppColors.textMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
