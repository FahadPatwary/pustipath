import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/badge_model.dart';
import 'package:pushtipath_app/services/academy_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

class BadgeGalleryScreen extends StatefulWidget {
  const BadgeGalleryScreen({super.key});

  @override
  State<BadgeGalleryScreen> createState() => _BadgeGalleryScreenState();
}

class _BadgeGalleryScreenState extends State<BadgeGalleryScreen> {
  bool _initialized = false;
  bool _showEarned = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final userId = context.read<FirebaseAuthService>().currentUser?.id;
      final academy = context.read<AcademyService>();
      academy.fetchBadges();
      if (userId != null) academy.fetchProgress(userId);
    }
  }

  static const List<Color> _palette = [
    Color(0xFF22C55E),
    Colors.orange,
    Colors.blue,
    Colors.purple,
    Colors.red,
    Colors.teal,
  ];

  Color _colorFor(int index) => _palette[index % _palette.length];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final academy = context.watch<AcademyService>();
    final totalXp = academy.totalXp;
    final badges = academy.badges;

    final earnedBadges = badges.where((b) => totalXp >= b.xpBonus).toList();
    final lockedBadges = badges.where((b) => totalXp < b.xpBonus).toList();
    final displayed = _showEarned ? earnedBadges : lockedBadges;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        title: Text(
          l.myBadges,
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: academy.isLoading && badges.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF22C55E)),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header with XP + redeem
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF22C55E).withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          l.collectAllBadges,
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '$totalXp XP',
                                style: GoogleFonts.hindSiliguri(
                                  color: Colors.amber.shade700,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/voucher_redemption'),
                          icon: const Icon(Icons.card_giftcard, color: Colors.white),
                          label: Text(
                            l.redeemVoucher,
                            style: GoogleFonts.hindSiliguri(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF22C55E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tabs
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _tab(
                          'অর্জিত (${earnedBadges.length})',
                          _showEarned,
                          () => setState(() => _showEarned = true),
                        ),
                        _tab(
                          'অপ্রাপ্ত (${lockedBadges.length})',
                          !_showEarned,
                          () => setState(() => _showEarned = false),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Badges grid
                  if (displayed.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        children: [
                          Icon(Icons.emoji_events,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            _showEarned
                                ? 'এখনও কোনো ব্যাজ অর্জন হয়নি'
                                : 'সব ব্যাজ অর্জিত! অভিনন্দন!',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.8,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayed.length,
                        itemBuilder: (context, index) {
                          return _badgeCard(
                            displayed[index],
                            !_showEarned,
                            _colorFor(index),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _tab(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive
                    ? const Color(0xFF22C55E)
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.hindSiliguri(
                color: isActive
                    ? const Color(0xFF22C55E)
                    : Colors.grey.shade500,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _badgeCard(BadgeModel badge, bool isLocked, Color color) {
    final name = badge.displayName('bn').isNotEmpty
        ? badge.displayName('bn')
        : badge.displayName('en');
    final xpNeeded = badge.xpBonus;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLocked ? Colors.grey.shade100 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLocked ? Colors.grey.shade300 : Colors.grey.shade200,
        ),
        boxShadow: isLocked
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: isLocked
                      ? Colors.grey.shade300
                      : color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isLocked
                        ? Colors.transparent
                        : color.withValues(alpha: 0.3),
                    width: 4,
                  ),
                ),
                child: Icon(
                  Icons.military_tech,
                  size: 40,
                  color: isLocked ? Colors.grey.shade500 : color,
                ),
              ),
              if (isLocked)
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Colors.black38,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock, color: Colors.white, size: 14),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name.isNotEmpty ? name : 'Badge',
            style: GoogleFonts.hindSiliguri(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isLocked ? Colors.grey.shade500 : Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isLocked
                  ? Colors.grey.shade300
                  : color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isLocked ? '$xpNeeded XP প্রয়োজন' : '$xpNeeded XP',
              style: GoogleFonts.hindSiliguri(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isLocked ? Colors.grey.shade600 : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
