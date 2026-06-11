import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/step_indicator.dart';

class ArmCaptureScreen extends StatefulWidget {
  const ArmCaptureScreen({super.key});

  @override
  State<ArmCaptureScreen> createState() => _ArmCaptureScreenState();
}

class _ArmCaptureScreenState extends State<ArmCaptureScreen> {
  Map<String, dynamic> _args = {};
  bool _argsLoaded = false;
  bool _captured = false;
  bool _analyzing = false;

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

  void _capture() {
    setState(() {
      _captured = true;
      _analyzing = true;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        '/ai_processing',
        arguments: Map<String, dynamic>.from(_args),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final childName = _args['child_name'] as String?;

    return Scaffold(
      backgroundColor: AppColors.cameraBg,
      body: Column(
        children: [
          // Dark camera area
          Expanded(
            flex: 60,
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  // AppBar + StepIndicator
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_rounded,
                                    color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const Expanded(child: SizedBox.shrink()),
                              if (childName != null)
                                Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.amber.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    childName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          child: Theme(
                            data: ThemeData.dark(),
                            child: StepIndicator(
                              steps: const ['মাপ', 'মুখ', 'বাহু', 'ফলাফল'],
                              currentStep: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Camera placeholder
                  Container(
                    color: const Color(0xFF111111),
                    width: double.infinity,
                    height: double.infinity,
                    child: const Center(
                      child: Icon(Icons.camera_alt_rounded,
                          size: 60, color: Colors.white12),
                    ),
                  ),

                  // Horizontal arm guide rectangle
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 260,
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _analyzing ? Colors.white : AppColors.amber,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: _analyzing
                          ? Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'বিশ্লেষণ করছে...',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // White bottom card
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Text(
                    _analyzing
                        ? 'AI বিশ্লেষণ চলছে...'
                        : _captured
                            ? 'ছবি তোলা হয়েছে!'
                            : 'বাহুর ছবি তুলুন',
                    style: AppTextStyles.titleSm,
                  ),
                  const SizedBox(height: 8),

                  if (!_captured) ...[
                    // MUAC color band guide
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MuacBand(
                              color: AppColors.riskRed,
                              label: '< 11.5',
                              desc: 'SAM'),
                          _MuacBand(
                              color: AppColors.riskYellow,
                              label: '11.5–12.5',
                              desc: 'MAM'),
                          _MuacBand(
                              color: AppColors.riskGreen,
                              label: '≥ 12.5',
                              desc: 'স্বাভাবিক'),
                        ],
                      ),
                    ),
                    Text(
                      'শিশুর বাম বাহুর মাঝখানে টেপ রেখে ছবি তুলুন।',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ] else
                    Text(
                      _analyzing
                          ? 'ফলাফলের দিকে যাচ্ছে...'
                          : 'প্রক্রিয়া করা হচ্ছে...',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textSecondary),
                    ),

                  const SizedBox(height: 24),

                  // Capture button
                  GestureDetector(
                    onTap: (_captured || _analyzing) ? null : _capture,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.amber, width: 4),
                        color: _analyzing
                            ? AppColors.borderLight
                            : _captured
                                ? AppColors.amber
                                : Colors.white,
                      ),
                      child: Icon(
                        _analyzing
                            ? Icons.hourglass_empty_rounded
                            : _captured
                                ? Icons.check_rounded
                                : Icons.camera_rounded,
                        color: _analyzing
                            ? AppColors.textMuted
                            : _captured
                                ? Colors.white
                                : AppColors.amber,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MuacBand extends StatelessWidget {
  final Color color;
  final String label;
  final String desc;

  const _MuacBand(
      {required this.color, required this.label, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: AppTextStyles.bodySm.copyWith(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        Text(desc, style: AppTextStyles.bodySm),
      ],
    );
  }
}
