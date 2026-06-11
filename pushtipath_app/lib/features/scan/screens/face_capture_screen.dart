import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/step_indicator.dart';

class FaceCaptureScreen extends StatefulWidget {
  const FaceCaptureScreen({super.key});

  @override
  State<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends State<FaceCaptureScreen> {
  Map<String, dynamic> _args = {};
  bool _argsLoaded = false;
  bool _captured = false;
  String? _imagePath;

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

  /// Capture a real face photo and run the multimodal AI (face + tabular).
  Future<void> _capture() async {
    try {
      final picker = ImagePicker();
      final shot = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 90,
        maxWidth: 1024,
      );
      if (shot == null) return; // user cancelled
      setState(() {
        _imagePath = shot.path;
        _captured = true;
      });
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        '/ai_processing',
        arguments: Map<String, dynamic>.from(_args)
          ..['face_image_path'] = shot.path,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ক্যামেরা খুলতে ব্যর্থ: $e')),
        );
      }
    }
  }

  /// Proceed without a face photo (tabular-only screening fallback).
  void _skip() {
    Navigator.pushReplacementNamed(
      context,
      '/ai_processing',
      arguments: Map<String, dynamic>.from(_args),
    );
  }

  @override
  Widget build(BuildContext context) {
    final childName = _args['child_name'] as String?;

    return Scaffold(
      backgroundColor: AppColors.cameraBg,
      body: Column(
        children: [
          // Dark camera area (top ~60%)
          Expanded(
            flex: 60,
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  // Step indicator on top
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        // AppBar row
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_rounded,
                                    color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const Expanded(
                                child: SizedBox.shrink(),
                              ),
                              if (childName != null)
                                Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.35),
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
                              steps: const ['মাপ', 'মুখ', 'ফলাফল'],
                              currentStep: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Camera placeholder / captured preview
                  Container(
                    color: const Color(0xFF111111),
                    width: double.infinity,
                    height: double.infinity,
                    child: _imagePath != null
                        ? Image.file(File(_imagePath!),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity)
                        : const Center(
                            child: Icon(Icons.camera_alt_rounded,
                                size: 60, color: Colors.white12),
                          ),
                  ),

                  // Oval face guide
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 200,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: _captured
                              ? Colors.white
                              : AppColors.primary,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: _captured
                          ? const Center(
                              child: Icon(Icons.check_circle_rounded,
                                  color: Colors.white, size: 56))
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
                    _captured ? 'ছবি তোলা হয়েছে!' : 'মুখের ছবি তুলুন',
                    style: AppTextStyles.titleSm,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _captured
                        ? 'ফলাফল বিশ্লেষণ করা হচ্ছে...'
                        : 'ভালো আলোতে শিশুর মুখ ফ্রেমের মাঝে রাখুন।\nসরাসরি সামনের দিক থেকে ছবি তুলুন।',
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Capture button
                  GestureDetector(
                    onTap: _captured ? null : _capture,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 4),
                        color: _captured
                            ? AppColors.primary
                            : Colors.white,
                      ),
                      child: Icon(
                        _captured ? Icons.check_rounded : Icons.camera_rounded,
                        color: _captured ? Colors.white : AppColors.primary,
                        size: 32,
                      ),
                    ),
                  ),
                  if (!_captured) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _skip,
                      child: Text(
                        'ছবি ছাড়া এগিয়ে যান',
                        style: AppTextStyles.bodyMd
                            .copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
