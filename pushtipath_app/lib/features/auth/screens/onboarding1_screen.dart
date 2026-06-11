import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class Onboarding1Screen extends StatelessWidget {
  const Onboarding1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _OnboardingPage(
      heroGradient: const LinearGradient(
        colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF00C060)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      heroIcon: Icons.child_care_rounded,
      heroAccentColor: Colors.white,
      pageIndex: 0,
      title: l.onboardingTitle1,
      subtitle: l.onboardingDesc1,
      ctaLabel: l.continueButton,
      onContinue: () =>
          Navigator.pushReplacementNamed(context, '/onboarding2'),
      onSkip: () => Navigator.pushReplacementNamed(context, '/login'),
    );
  }
}

class Onboarding2Screen extends StatelessWidget {
  const Onboarding2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _OnboardingPage(
      heroGradient: const LinearGradient(
        colors: [Color(0xFF0D7377), Color(0xFF14A085), Color(0xFF21C87A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      heroIcon: Icons.medical_services_rounded,
      heroAccentColor: const Color(0xFF0D7377),
      pageIndex: 1,
      title: l.onboardingTitle2,
      subtitle: l.onboardingDesc2,
      ctaLabel: l.continueButton,
      onContinue: () =>
          Navigator.pushReplacementNamed(context, '/onboarding3'),
      onSkip: () => Navigator.pushReplacementNamed(context, '/login'),
    );
  }
}

class Onboarding3Screen extends StatelessWidget {
  const Onboarding3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _OnboardingPage(
      heroGradient: const LinearGradient(
        colors: [Color(0xFF1A3C5E), Color(0xFF006B35), AppColors.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      heroIcon: Icons.groups_rounded,
      heroAccentColor: const Color(0xFF1A3C5E),
      pageIndex: 2,
      title: l.onboardingTitle3,
      subtitle: l.onboardingDesc3,
      ctaLabel: l.getStarted,
      onContinue: () => Navigator.pushReplacementNamed(context, '/login'),
      onSkip: null,
    );
  }
}

// ─── Shared template ─────────────────────────────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  final LinearGradient heroGradient;
  final IconData heroIcon;
  final Color heroAccentColor;
  final int pageIndex; // 0-based, total 3 pages
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onContinue;
  final VoidCallback? onSkip;

  const _OnboardingPage({
    required this.heroGradient,
    required this.heroIcon,
    required this.heroAccentColor,
    required this.pageIndex,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onContinue,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top 55% — hero panel
          Expanded(
            flex: 55,
            child: _HeroPanel(
              gradient: heroGradient,
              icon: heroIcon,
              accentColor: heroAccentColor,
              showSkip: onSkip != null,
              onSkip: onSkip,
            ),
          ),
          // Bottom 45% — content card
          Expanded(
            flex: 45,
            child: _ContentCard(
              pageIndex: pageIndex,
              title: title,
              subtitle: subtitle,
              ctaLabel: ctaLabel,
              onContinue: onContinue,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  final LinearGradient gradient;
  final IconData icon;
  final Color accentColor;
  final bool showSkip;
  final VoidCallback? onSkip;

  const _HeroPanel({
    required this.gradient,
    required this.icon,
    required this.accentColor,
    required this.showSkip,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(gradient: gradient),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Decorative background circles
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              top: 60,
              left: 20,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),

            // Skip button top-right
            if (showSkip && onSkip != null)
              Positioned(
                top: 8,
                right: 16,
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white.withValues(alpha: 0.85),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
              ),

            // Centered icon in glowing circle
            Center(
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 32,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: Icon(icon, size: 60, color: accentColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final int pageIndex;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onContinue;

  const _ContentCard({
    required this.pageIndex,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Page dot indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final isActive = i == pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: isActive
                          ? AppColors.primary
                          : AppColors.borderLight,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                title,
                style: AppTextStyles.displayLg.copyWith(
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // Subtitle
              Text(
                subtitle,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.55,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              const Spacer(),

              // CTA button
              PushtiButton(
                label: '$ctaLabel  →',
                onPressed: onContinue,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
