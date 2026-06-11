import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/educational_video.dart';

class LessonLandingScreen extends StatefulWidget {
  const LessonLandingScreen({super.key});

  @override
  State<LessonLandingScreen> createState() => _LessonLandingScreenState();
}

class _LessonLandingScreenState extends State<LessonLandingScreen> {
  EducationalVideo? _video;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _video = args['video'] as EducationalVideo?;
      } else if (args is EducationalVideo) {
        _video = args;
      }
    }
  }

  void _openPlayer() {
    Navigator.pushNamed(
      context,
      '/video_player',
      arguments: _video != null ? {'video': _video} : null,
    );
  }

  String _categoryLabel(VideoCategory cat) => switch (cat) {
        VideoCategory.breastfeeding => 'বুকের দুধ',
        VideoCategory.complementaryFeeding => 'পরিপূরক খাদ্য',
        VideoCategory.hygiene => 'পরিচ্ছন্নতা',
        VideoCategory.maternalNutrition => 'মাতৃ পুষ্টি',
        VideoCategory.vaccination => 'টিকা',
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final title = _video?.titleBn ?? l.importanceOfBreastfeeding;
    final description = _video?.descriptionBn ?? l.breastfeedingDescription;
    final thumbnail = _video?.thumbnailUrl;
    final xp = _video?.xpPoints ?? 10;
    final duration = _video?.durationDisplay ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      body: Column(
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  color: Colors.black87,
                  image: thumbnail != null
                      ? DecorationImage(
                          image: NetworkImage(thumbnail),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: thumbnail == null
                    ? const Center(
                        child: Icon(
                          Icons.play_circle_outline,
                          color: Colors.white24,
                          size: 80,
                        ),
                      )
                    : null,
              ),
              Container(
                width: double.infinity,
                height: 250,
                color: Colors.black.withValues(alpha: 0.35),
              ),
              Positioned(
                top: 40,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              if (duration.isNotEmpty)
                Positioned(
                  top: 48,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      duration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: Center(
                  child: GestureDetector(
                    onTap: _openPlayer,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00A651),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 10),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (_video != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00A651).withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _categoryLabel(_video!.category),
                            style: const TextStyle(
                              color: Color(0xFF00A651),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '+$xp XP',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'এই পাঠ থেকে যা শিখবেন',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.2,
                    children: const [
                      _BenefitCard(
                        icon: Icons.eco,
                        title: 'পুষ্টি',
                        desc: 'সব ভিটামিন',
                      ),
                      _BenefitCard(
                        icon: Icons.shield,
                        title: 'প্রতিরোধ',
                        desc: 'রোগ প্রতিরোধ',
                      ),
                      _BenefitCard(
                        icon: Icons.family_restroom,
                        title: 'বন্ধন',
                        desc: 'আত্মিক সম্পর্ক',
                      ),
                      _BenefitCard(
                        icon: Icons.psychology,
                        title: 'বুদ্ধি',
                        desc: 'মস্তিষ্কের বিকাশ',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: ElevatedButton.icon(
              onPressed: _openPlayer,
              icon: const Icon(Icons.play_circle, color: Colors.white),
              label: Text(
                l.watchVideo,
                style: GoogleFonts.hindSiliguri(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A651),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _BenefitCard({
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00A651).withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00A651).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF00A651)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  desc,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
