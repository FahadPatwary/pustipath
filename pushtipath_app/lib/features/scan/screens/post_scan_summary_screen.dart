import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/core/widgets/risk_badge.dart';
import 'package:pushtipath_app/core/widgets/step_indicator.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';
import 'package:pushtipath_app/models/notification_model.dart';
import 'package:pushtipath_app/services/child_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/notification_service.dart';
import 'package:pushtipath_app/services/scan_service.dart';

class PostScanSummaryScreen extends StatefulWidget {
  const PostScanSummaryScreen({super.key});

  @override
  State<PostScanSummaryScreen> createState() => _PostScanSummaryScreenState();
}

class _PostScanSummaryScreenState extends State<PostScanSummaryScreen> {
  Map<String, dynamic> _args = {};
  bool _loaded = false;
  bool _saved = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _args = (ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?) ??
          {};
      _autoSave();
    }
  }

  Future<void> _autoSave() async {
    final childId = _args['child_id'] as String?;
    if (childId == null) return;

    final result = _args['result'] as String? ?? 'normal';
    final confidence = (_args['confidence'] as double?) ?? 0.80;
    final predictedClass = switch (result) {
      'moderate' => RiskClass.yellow,
      'severe' => RiskClass.red,
      _ => RiskClass.green,
    };

    setState(() => _saving = true);
    final scanService = context.read<ScanService>();
    final weightKg = (_args['weight_kg'] as double?) ?? 10.0;
    final heightCm = _args['height_cm'] as double?;
    final muacCm = _args['muac_cm'] as double?;
    final facePath = _args['face_image_path'] as String?;
    final modelVersion = _args['model_version'] as String? ?? '2.0';
    final inferenceMs = _args['inference_time_ms'] as int?;
    final faceScore = _args['face_score'] as double?;
    final tabularScore = _args['tabular_score'] as double?;

    final saved = await scanService.saveScanResult(
      childId: childId,
      facePhotoUrl: facePath ?? 'none',
      riskScore: confidence,
      predictedClass: predictedClass,
      featureImportance: {
        if (tabularScore != null) 'tabular_score': tabularScore,
        if (faceScore != null) 'face_score': faceScore,
        'fused_score': confidence,
      },
      weightKg: weightKg,
      heightCm: heightCm,
      muacCm: muacCm,
      modelVersion: modelVersion,
      inferenceTimeMs: inferenceMs,
    );

    if (saved != null) {
      final riskStatus = switch (result) {
        'moderate' => 'yellow',
        'severe' => 'red',
        _ => 'green',
      };
      if (mounted) {
        context.read<ChildService>().updateRiskStatus(childId, riskStatus);

        // Generate an in-app + device notification for the scan result.
        final childName = _args['child_name'] as String? ?? 'শিশু';
        final userId = context.read<FirebaseAuthService>().currentUser?.id;
        if (userId != null) {
          final (type, title, body) = switch (result) {
            'severe' => (
                NotificationType.alert,
                'জরুরি: $childName-এর জন্য সতর্কতা',
                'স্ক্যানে তীব্র অপুষ্টির ঝুঁকি পাওয়া গেছে। অনুগ্রহ করে দ্রুত স্বাস্থ্যকর্মীর সাথে যোগাযোগ করুন।'
              ),
            'moderate' => (
                NotificationType.alert,
                '$childName-এর পুষ্টি পর্যবেক্ষণ',
                'স্ক্যানে মাঝারি ঝুঁকি পাওয়া গেছে। পুষ্টিকর খাবার ও ফলোআপ নিশ্চিত করুন।'
              ),
            _ => (
                NotificationType.info,
                '$childName-এর স্ক্যান সম্পন্ন',
                'ফলাফল স্বাভাবিক। নিয়মিত পর্যবেক্ষণ চালিয়ে যান।'
              ),
          };
          await context.read<NotificationService>().createNotification(
                userId: userId,
                type: type,
                titleBn: title,
                bodyBn: body,
              );
        }
      }
    }

    if (mounted) setState(() => _saving = false);
    _saved = saved != null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    final childName = _args['child_name'] as String? ?? 'অজানা শিশু';
    final result = _args['result'] as String? ?? 'normal';
    final confidence = (_args['confidence'] as double?) ?? 0.80;
    final weightKg = _args['weight_kg'] as double?;
    final heightCm = _args['height_cm'] as double?;
    final muacCm = _args['muac_cm'] as double?;

    final riskColor = AppColors.riskForeground(result == 'moderate'
        ? 'yellow'
        : result == 'severe'
            ? 'red'
            : 'green');
    final riskBg = AppColors.riskBackground(result == 'moderate'
        ? 'yellow'
        : result == 'severe'
            ? 'red'
            : 'green');
    final riskStatus =
        result == 'moderate' ? 'yellow' : result == 'severe' ? 'red' : 'green';

    final (resultIcon, resultTitle, advice, actions) = switch (result) {
      'moderate' => (
          Icons.warning_amber_rounded,
          l.moderate,
          'শিশুর মাঝারি অপুষ্টির লক্ষণ দেখা যাচ্ছে। স্বাস্থ্যকর্মীর সাথে যোগাযোগ করুন ও সুষম পুষ্টি নিশ্চিত করুন।',
          [
            'প্রতিদিন ক্যালরি সমৃদ্ধ খাবার দিন।',
            '২ সপ্তাহের মধ্যে স্বাস্থ্যকেন্দ্র পরিদর্শন করুন।',
            'প্রতি ২ সপ্তাহে ওজন পরিমাপ করুন।',
          ]
        ),
      'severe' => (
          Icons.dangerous_rounded,
          l.severe,
          'শিশুর তীব্র অপুষ্টির লক্ষণ দেখা যাচ্ছে। অবিলম্বে চিকিৎসকের পরামর্শ নিন।',
          [
            'এখনই নিকটতম হাসপাতালে যান।',
            'আজই স্বাস্থ্যকর্মীর সাথে যোগাযোগ করুন।',
            'থেরাপিউটিক ফিডিং প্রোটোকল অনুসরণ করুন।',
          ]
        ),
      _ => (
          Icons.check_circle_rounded,
          l.normal,
          'আপনার শিশু সুষ্ঠুভাবে বেড়ে উঠছে! পুষ্টির ভালো অভ্যাস চালিয়ে যান।',
          [
            'সুষম খাবার অব্যাহত রাখুন।',
            '২ বছরের কম হলে বুকের দুধ খাওয়ান।',
            '৩ মাস পরে পরবর্তী স্ক্যান করুন।',
          ]
        ),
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
        title: Text('স্ক্যান রিপোর্ট', style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step indicator (completed)
            StepIndicator(
              steps: const ['মাপ', 'মুখ', 'বাহু', 'ফলাফল'],
              currentStep: 3,
            ),
            const SizedBox(height: 20),

            // Result hero card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: riskBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: riskColor.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: riskColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(resultIcon, size: 36, color: riskColor),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(childName,
                            style: AppTextStyles.titleSm
                                .copyWith(color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        RiskBadge(status: riskStatus, large: true),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                                _saving
                                    ? Icons.cloud_upload_rounded
                                    : _saved
                                        ? Icons.cloud_done_rounded
                                        : Icons.cloud_off_rounded,
                                size: 14,
                                color: _saved
                                    ? AppColors.riskGreen
                                    : AppColors.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              _saving
                                  ? 'সংরক্ষণ করছে...'
                                  : _saved
                                      ? 'সংরক্ষিত হয়েছে'
                                      : 'সংরক্ষণ হয়নি',
                              style: AppTextStyles.bodySm.copyWith(
                                color: _saved
                                    ? AppColors.riskGreen
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(confidence * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: riskColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Measurements grid
            Text('পরিমাপ', style: AppTextStyles.titleSm),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
              children: [
                _MeasureTile(
                  label: 'ওজন',
                  value: weightKg != null
                      ? '${weightKg.toStringAsFixed(1)} kg'
                      : '—',
                  icon: Icons.monitor_weight_rounded,
                  color: const Color(0xFF1565C0),
                ),
                _MeasureTile(
                  label: 'উচ্চতা',
                  value: heightCm != null
                      ? '${heightCm.toStringAsFixed(1)} cm'
                      : '—',
                  icon: Icons.height_rounded,
                  color: const Color(0xFF388E3C),
                ),
                _MeasureTile(
                  label: 'MUAC',
                  value: muacCm != null
                      ? '${muacCm.toStringAsFixed(1)} cm'
                      : '—',
                  icon: Icons.accessibility_new_rounded,
                  color: riskColor,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Assessment box
            Container(
              padding: const EdgeInsets.all(16),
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
                      Icon(Icons.info_outline_rounded,
                          color: riskColor, size: 18),
                      const SizedBox(width: 8),
                      Text('মূল্যায়ন',
                          style: AppTextStyles.labelMd
                              .copyWith(color: riskColor)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    advice,
                    style: AppTextStyles.bodyMd.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action plan
            Text('পরামর্শ', style: AppTextStyles.titleSm),
            const SizedBox(height: 12),
            ...actions.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 5),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: riskColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(a,
                            style: AppTextStyles.bodyMd
                                .copyWith(height: 1.4)),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 24),

            // Action buttons
            if (result == 'severe') ...[
              PushtiButton(
                label: 'রেফারেল লেটার  →',
                variant: PushtiButtonVariant.outlined,
                onPressed: () => Navigator.pushNamed(context, '/referral_letter',
                    arguments: _args),
              ),
              const SizedBox(height: 12),
            ],
            PushtiButton(
              label: 'পূর্ণ রিপোর্ট দেখুন',
              onPressed: () => Navigator.pushNamed(
                context,
                result == 'severe'
                    ? '/result_severe'
                    : result == 'moderate'
                        ? '/result_moderate'
                        : '/result_normal',
                arguments: _args,
              ),
            ),
            const SizedBox(height: 12),
            PushtiButton(
              label: 'হোমে ফিরে যান',
              variant: PushtiButtonVariant.ghost,
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/home_mother', (r) => false),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _MeasureTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MeasureTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          Text(label, style: AppTextStyles.bodySm, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
