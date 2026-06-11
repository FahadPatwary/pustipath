import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/core/widgets/step_indicator.dart';

class AnthropometricInputScreen extends StatefulWidget {
  const AnthropometricInputScreen({super.key});

  @override
  State<AnthropometricInputScreen> createState() =>
      _AnthropometricInputScreenState();
}

class _AnthropometricInputScreenState
    extends State<AnthropometricInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _muacCtrl = TextEditingController();

  Map<String, dynamic> _args = {};
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      _args = (ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?) ??
          {};
    }
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _muacCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    final nextArgs = Map<String, dynamic>.from(_args)
      ..['weight_kg'] = double.parse(_weightCtrl.text.trim())
      ..['height_cm'] = _heightCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_heightCtrl.text.trim())
      ..['muac_cm'] = _muacCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_muacCtrl.text.trim());
    Navigator.pushNamed(context, '/face_capture', arguments: nextArgs);
  }

  @override
  Widget build(BuildContext context) {
    final childName = _args['child_name'] as String?;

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
        title: Text('মাপজোক', style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: StepIndicator(
              steps: const ['মাপ', 'মুখ', 'বাহু', 'ফলাফল'],
              currentStep: 0,
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Child banner
                  if (childName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.child_care_rounded,
                              color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'স্ক্যান: $childName',
                            style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (childName != null) const SizedBox(height: 20),

                  // Weight
                  _MeasurementCard(
                    icon: Icons.monitor_weight_rounded,
                    title: 'ওজন (Weight)',
                    required: true,
                    hint: 'যেমন: 9.5',
                    unit: 'kg',
                    reference: '৩–৬০ কেজি পর্যন্ত',
                    controller: _weightCtrl,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'ওজন দিন';
                      final val = double.tryParse(v.trim());
                      if (val == null || val <= 0 || val > 60) {
                        return 'সঠিক ওজন দিন (০–৬০ কেজি)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Height
                  _MeasurementCard(
                    icon: Icons.height_rounded,
                    title: 'উচ্চতা / দৈর্ঘ্য (Height)',
                    required: false,
                    hint: 'যেমন: 75.0 (ঐচ্ছিক)',
                    unit: 'cm',
                    reference: '৪০–১৩০ সেমি পর্যন্ত',
                    controller: _heightCtrl,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final val = double.tryParse(v.trim());
                      if (val == null || val <= 0 || val > 130) {
                        return 'সঠিক উচ্চতা দিন (০–১৩০ সেমি)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // MUAC
                  _MeasurementCard(
                    icon: Icons.accessibility_new_rounded,
                    title: 'MUAC — বাহুর পরিধি',
                    required: false,
                    hint: 'যেমন: 13.5 (ঐচ্ছিক)',
                    unit: 'cm',
                    reference: 'বাম বাহুর মাঝে পরিমাপ করুন',
                    controller: _muacCtrl,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final val = double.tryParse(v.trim());
                      if (val == null || val <= 0 || val > 35) {
                        return 'সঠিক MUAC দিন (০–৩৫ সেমি)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // MUAC reference card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MUAC রেফারেন্স (৬–৫৯ মাস বয়স)',
                          style: AppTextStyles.labelMd,
                        ),
                        const SizedBox(height: 10),
                        _MuacRefRow('≥ ১২.৫ সেমি', 'স্বাভাবিক',
                            AppColors.riskGreen),
                        const SizedBox(height: 6),
                        _MuacRefRow('১১.৫ – ১২.৪ সেমি', 'মাঝারি ঝুঁকি',
                            AppColors.riskYellow),
                        const SizedBox(height: 6),
                        _MuacRefRow(
                            '< ১১.৫ সেমি', 'তীব্র ঝুঁকি', AppColors.riskRed),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: PushtiButton(
              label: 'ছবি তোলায় যান  →',
              onPressed: _next,
              icon: Icons.camera_alt_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Measurement input card ───────────────────────────────────────────────────

class _MeasurementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool required;
  final String hint;
  final String unit;
  final String reference;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const _MeasurementCard({
    required this.icon,
    required this.title,
    required this.required,
    required this.hint,
    required this.unit,
    required this.reference,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Text(title, style: AppTextStyles.labelMd),
                    if (required)
                      const Text(' *',
                          style: TextStyle(
                              color: AppColors.riskRed,
                              fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            validator: validator,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.bg,
              hintText: hint,
              hintStyle:
                  AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
              suffixText: unit,
              suffixStyle: AppTextStyles.labelMd
                  .copyWith(color: AppColors.textSecondary),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.riskRed),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.riskRed, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(reference,
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _MuacRefRow extends StatelessWidget {
  final String range;
  final String label;
  final Color color;

  const _MuacRefRow(this.range, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(range,
            style: AppTextStyles.bodySm.copyWith(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        const SizedBox(width: 6),
        Text('→', style: AppTextStyles.bodySm),
        const SizedBox(width: 6),
        Text(label,
            style: AppTextStyles.bodySm.copyWith(
                color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
