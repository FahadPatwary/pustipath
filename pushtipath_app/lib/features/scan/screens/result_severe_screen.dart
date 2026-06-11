import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class ResultSevereRiskScreen extends StatefulWidget {
  const ResultSevereRiskScreen({super.key});

  @override
  State<ResultSevereRiskScreen> createState() => _ResultSevereRiskScreenState();
}

class _ResultSevereRiskScreenState extends State<ResultSevereRiskScreen> {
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
    final childName = _args['child_name'] as String?;
    final confidence = (_args['confidence'] as double?) ?? 0.90;
    final muacCm = _args['muac_cm'] as double?;
    final weightKg = _args['weight_kg'] as double?;
    final heightCm = _args['height_cm'] as double?;
    final waz = _args['waz'] as double?;
    final stuntingProb = _args['stunting_prob'] as double?;
    final underweightProb = _args['underweight_prob'] as double?;
    final wastingProb = _args['wasting_prob'] as double?;
    final stuntingFlagged = _args['stunting_flagged'] as bool? ?? false;
    final underweightFlagged = _args['underweight_flagged'] as bool? ?? false;
    final wastingFlagged = _args['wasting_flagged'] as bool? ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.results, style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero card ─────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.riskRedBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.riskRed.withValues(alpha: 0.3),
                    width: 1.5),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.riskRed.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.dangerous_rounded,
                        color: AppColors.riskRed, size: 36),
                  ),
                  const SizedBox(height: 12),
                  Text(l.severe,
                      style: AppTextStyles.displayLg
                          .copyWith(color: AppColors.riskRed)),
                  if (childName != null) ...[
                    const SizedBox(height: 6),
                    Text(childName,
                        style: AppTextStyles.titleSm
                            .copyWith(color: AppColors.textPrimary)),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.riskRed.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'ঝুঁকি স্কোর: ${(confidence * 100).toStringAsFixed(1)}%',
                      style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.riskRed,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── Emergency alert ───────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.riskRedBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.riskRed.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.riskRed.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emergency_rounded,
                        color: AppColors.riskRed, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.emergencySupport,
                      style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.riskRed,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Measurements ──────────────────────────────────────────────
            _sectionHeader('পরিমাপ'),
            const SizedBox(height: 10),
            _measurementsGrid(
                muacCm: muacCm,
                weightKg: weightKg,
                heightCm: heightCm,
                waz: waz),

            if (muacCm != null) ...[
              const SizedBox(height: 20),
              _muacBar(muacCm),
            ],

            if (waz != null && waz < -3.0) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.riskRedBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.riskRed.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.monitor_weight_outlined,
                        color: AppColors.riskRed, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'WAZ ${waz.toStringAsFixed(2)} — গুরুতর কম ওজন (< −৩ SD)',
                        style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.riskRed,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (stuntingFlagged || underweightFlagged || wastingFlagged) ...[
              const SizedBox(height: 20),
              _sectionHeader('চিহ্নিত সমস্যা'),
              const SizedBox(height: 10),
              _flaggedConditions(
                  stunting: stuntingFlagged,
                  underweight: underweightFlagged,
                  wasting: wastingFlagged),
            ],

            if (stuntingProb != null ||
                underweightProb != null ||
                wastingProb != null) ...[
              const SizedBox(height: 20),
              _sectionHeader('AI ঝুঁকি বিশ্লেষণ'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    _probRow('স্টান্টিং', stuntingProb ?? 0, 0.46),
                    const SizedBox(height: 10),
                    _probRow('কম ওজন', underweightProb ?? 0, 0.47),
                    const SizedBox(height: 10),
                    _probRow('ওয়াস্টিং', wastingProb ?? 0, 0.37),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 28),

            // ── Actions ───────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/post_scan_summary',
                  arguments: Map<String, dynamic>.from(_args)
                    ..['result'] = 'severe',
                ),
                icon: const Icon(Icons.article_rounded,
                    color: Colors.white, size: 18),
                label: Text(l.results,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.riskRed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(
                        context, '/referral_letter',
                        arguments: _args),
                    icon: const Icon(Icons.assignment_rounded,
                        color: AppColors.riskRed, size: 16),
                    label: Text(l.referralLetter,
                        style:
                            const TextStyle(color: AppColors.riskRed)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                          color: AppColors.riskRed.withValues(alpha: 0.5)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/emergency_help'),
                    icon: const Icon(Icons.local_hospital_rounded,
                        color: AppColors.riskRed, size: 16),
                    label: Text(l.emergencyHelp,
                        style:
                            const TextStyle(color: AppColors.riskRed)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                          color: AppColors.riskRed.withValues(alpha: 0.5)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 0),
        child: Text(text, style: AppTextStyles.titleSm),
      );

  Widget _measurementsGrid({
    required double? muacCm,
    required double? weightKg,
    required double? heightCm,
    required double? waz,
  }) {
    final items = <_MeasItem>[
      if (muacCm != null)
        _MeasItem('MUAC', '${muacCm.toStringAsFixed(1)} cm',
            Icons.accessibility_new_rounded, AppColors.riskRed),
      if (weightKg != null)
        _MeasItem('ওজন', '${weightKg.toStringAsFixed(1)} kg',
            Icons.monitor_weight_outlined, AppColors.primary),
      if (heightCm != null)
        _MeasItem('উচ্চতা', '${heightCm.toStringAsFixed(1)} cm',
            Icons.height_rounded, const Color(0xFF7B1FA2)),
      if (waz != null)
        _MeasItem('WAZ', waz.toStringAsFixed(2), Icons.show_chart_rounded,
            AppColors.riskRed),
    ];

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Text('কোনো পরিমাপ নেই',
            style: AppTextStyles.bodyMd
                .copyWith(color: AppColors.textMuted)),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.4,
      children: items
          .map((m) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Icon(m.icon, color: m.color, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(m.label,
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.textMuted)),
                          Text(m.value,
                              style: AppTextStyles.bodyMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: m.color)),
                        ],
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _muacBar(double muacCm) {
    final (label, color) = muacCm < 11.5
        ? ('SAM — তীব্র অপুষ্টি', AppColors.riskRed)
        : muacCm < 12.5
            ? ('MAM — মাঝারি অপুষ্টি', AppColors.amber)
            : ('স্বাভাবিক', AppColors.riskGreen);
    final fill = ((muacCm - 9.0) / 7.0).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.accessibility_new_rounded,
                size: 16, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text('MUAC: ${muacCm.toStringAsFixed(1)} cm',
                style: AppTextStyles.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(label,
                  style: AppTextStyles.bodySm.copyWith(
                      color: color, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fill,
              minHeight: 10,
              backgroundColor: AppColors.gray100,
              color: color,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('৯ cm',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.textMuted)),
                Text('< ১১.৫ SAM',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.riskRed)),
                Text('১১.৫–১২.৫ MAM',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.amber)),
                Text('১৬ cm',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _flaggedConditions({
    required bool stunting,
    required bool underweight,
    required bool wasting,
  }) {
    final flags = <String>[];
    if (stunting) flags.add('স্টান্টিং');
    if (underweight) flags.add('কম ওজন');
    if (wasting) flags.add('ওয়াস্টিং (তীব্র অপুষ্টি)');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: flags
          .map((f) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.riskRed.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.riskRed.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.flag_rounded,
                        size: 14, color: AppColors.riskRed),
                    const SizedBox(width: 4),
                    Text(f,
                        style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.riskRed,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _probRow(String label, double prob, double threshold) {
    final flagged = prob >= threshold;
    final color = flagged ? AppColors.riskRed : AppColors.textMuted;
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label,
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textSecondary)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: prob.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.gray100,
              color: flagged ? AppColors.riskRed : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(prob * 100).toStringAsFixed(0)}%',
            style: AppTextStyles.bodySm.copyWith(
                fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _MeasItem {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MeasItem(this.label, this.value, this.icon, this.color);
}
