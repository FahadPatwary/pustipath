import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/services/language_service.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  bool _isBangla = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final svc = context.read<LanguageService>();
      svc.loadSavedLanguage();
      setState(() => _isBangla = svc.isBangla);
    });
  }

  void _select(bool bangla) {
    setState(() => _isBangla = bangla);
    final svc = context.read<LanguageService>();
    bangla ? svc.setBangla() : svc.setEnglish();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),

              // Header
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.primary50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.language,
                      color: AppColors.primary, size: 32),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'ভাষা বেছে নিন',
                  style: AppTextStyles.displayLg,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Select your preferred language',
                  style: AppTextStyles.bodySm,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 40),

              // Bengali option
              _LanguageCard(
                emoji: '🇧🇩',
                name: l.bangla,
                native: 'বাংলা',
                subtitle: 'বাংলাদেশের ভাষা',
                selected: _isBangla,
                onTap: () => _select(true),
              ),
              const SizedBox(height: 16),

              // English option
              _LanguageCard(
                emoji: '🇬🇧',
                name: 'English',
                native: 'English',
                subtitle: 'International language',
                selected: !_isBangla,
                onTap: () => _select(false),
              ),

              const SizedBox(height: 32),

              // Audio accessibility toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.hearing,
                          color: Colors.orange.shade700, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.audioDescription,
                              style: AppTextStyles.labelMd
                                  .copyWith(color: AppColors.textPrimary)),
                          Text('Audio guide for accessibility',
                              style: AppTextStyles.bodySm),
                        ],
                      ),
                    ),
                    Switch(
                      value: true,
                      onChanged: (_) {},
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              PushtiButton(
                label: 'চালিয়ে যান  →',
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/onboarding1'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final String emoji;
  final String name;
  final String native;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.emoji,
    required this.name,
    required this.native,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.06)
              : AppColors.surfaceCard,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderLight,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    native,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(subtitle, style: AppTextStyles.bodySm),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    selected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.borderLight,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
