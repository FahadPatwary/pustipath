import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/educational_video.dart';
import 'package:pushtipath_app/models/user_gamification.dart';
import 'package:pushtipath_app/services/academy_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';

class AcademyHomeScreen extends StatefulWidget {
  const AcademyHomeScreen({super.key});

  @override
  State<AcademyHomeScreen> createState() => _AcademyHomeScreenState();
}

class _AcademyHomeScreenState extends State<AcademyHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    final academy = context.read<AcademyService>();
    academy.fetchVideos();
    academy.fetchBadges();
    if (userId != null) {
      academy.fetchProgress(userId);
      academy.fetchGamification(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watch<FirebaseAuthService>().currentUser;
    final academy = context.watch<AcademyService>();
    final gamification = academy.gamification;
    final videos = academy.videos;
    final todayVideo = videos.isNotEmpty ? videos.first : null;
    final permissionService =
        user != null ? RolePermissionService(user: user) : null;
    final canTeach = permissionService?.canTeachAcademy() ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: _buildAppBar(l, gamification, canTeach),
      body: academy.isLoading && videos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Only show progress card to learners
                  if (!canTeach) _buildProgressCard(l, gamification),

                  // Show teach mode to CHW
                  if (canTeach) _buildTeachingCard(context, l),

                  _buildTodayLesson(context, todayVideo, l),
                  if (videos.length > 1)
                    _buildAllLessons(context, videos.skip(1).toList(), l),
                  if (!canTeach) _buildModulesEntry(context, gamification),
                  if (!canTeach) _buildBadgesSection(gamification),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations l,
      UserGamification? gamification, bool canTeach) {
    final title = canTeach ? 'একাডেমি - শিক্ষণ' : l.superMomAcademy;
    return AppBar(
      title: Text(title, style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold)),
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textPrimary,
      elevation: 0.5,
      actions: [
        if (!canTeach)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.stars, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${gamification?.totalXp ?? 0}',
                  style:
                      const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTeachingCard(BuildContext context, AppLocalizations l) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_rounded,
                  color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'শিক্ষণ মোড',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'মায়েদের শিক্ষার অগ্রগতি দেখুন',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: () =>
                  ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('শিক্ষার অগ্রগতি ট্র্যাকিং শীঘ্রই আসছে!'),
                  backgroundColor: AppColors.primary,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white24,
                foregroundColor: Colors.white,
              ),
              child: const Text('মায়েদের প্রগতি দেখুন'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(AppLocalizations l, UserGamification? gamification) {
    final progress = gamification?.levelProgress ?? 0.0;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'লেভেল ${gamification?.level ?? 1}',
                    style: AppTextStyles.bodySm.copyWith(color: Colors.grey.shade600),
                  ),
                  Text(
                    gamification?.levelName ?? 'সুপার মম',
                    style: AppTextStyles.titleSm.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              if (gamification != null && gamification.currentStreak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${gamification.currentStreak} দিন',
                        style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade100,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${gamification?.totalXp ?? 0} XP', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              Text('পরবর্তী লেভেল: ${gamification?.xpForNextLevel ?? 100} XP', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodayLesson(BuildContext context, EducationalVideo? video, AppLocalizations l) {
    if (video == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('আজকের পাঠ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _lessonCard(context, video, l),
        ),
      ],
    );
  }

  Widget _buildAllLessons(BuildContext context, List<EducationalVideo> videos, AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text('সকল পাঠ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        ...videos.take(3).map((v) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: _videoRow(context, v),
        )),
      ],
    );
  }

  Widget _buildModulesEntry(BuildContext context, UserGamification? g) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/module_learning'),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.menu_book, color: Colors.white, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('শিক্ষামূলক মডিউল', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      g != null ? '${g.completedLessons.length} / 8 পাঠ সম্পন্ন' : '৮টি পাঠ সম্পন্ন করুন',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgesSection(UserGamification? g) {
    if (g == null || g.badgesEarned.isEmpty) return const SizedBox.shrink();
    final earned = kBadges.where((b) => g.badgesEarned.contains(b.id)).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text('আপনার ব্যাজ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: earned.length,
            itemBuilder: (context, i) => _BadgeTile(badge: earned[i]),
          ),
        ),
      ],
    );
  }

  Widget _lessonCard(BuildContext context, EducationalVideo video, AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: AppColors.primary50, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.play_circle_fill, color: AppColors.primary, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video.titleBn, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 2),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${video.xpPoints} XP', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/interactive_quiz', arguments: {'video_id': video.id, 'video': video}),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12)),
                      child: Text(l.getStarted),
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

  Widget _videoRow(BuildContext context, EducationalVideo video) {
    return ListTile(
      onTap: () => Navigator.pushNamed(context, '/interactive_quiz', arguments: {'video_id': video.id, 'video': video}),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.primary50, borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.play_arrow, color: AppColors.primary),
      ),
      title: Text(video.titleBn, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${video.xpPoints} XP • ${video.durationDisplay}'),
      trailing: const Icon(Icons.chevron_right),
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.borderLight)),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final GamificationBadge badge;
  const _BadgeTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: badge.color.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: badge.color, width: 2)),
            child: Icon(badge.icon, color: badge.color, size: 24),
          ),
          const SizedBox(height: 4),
          Text(badge.label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
