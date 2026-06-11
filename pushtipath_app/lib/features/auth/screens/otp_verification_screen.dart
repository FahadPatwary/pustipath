import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/phone_auth_service.dart';

/// Shared 6-digit OTP entry. Route arguments: `{mode: 'login'|'reset', phone}`.
///  • `login`  → exchanges the verified phone for the real account and routes
///               to the role's home screen.
///  • `reset`  → confirms ownership, then navigates to `/reset_password`.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  String _mode = 'login';
  String _phone = '';
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _mode = (args['mode'] as String?) ?? 'login';
      _phone = (args['phone'] as String?) ?? '';
    }
    if (_phone.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  bool get _isReset => _mode == 'reset';

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final phoneAuth = context.read<PhoneAuthService>();
    final code = _codeController.text.trim();

    if (_isReset) {
      final ok = await phoneAuth.verifyOtpForReset(code);
      if (!mounted) return;
      if (ok) {
        Navigator.pushReplacementNamed(context, '/reset_password');
      } else {
        _showError(phoneAuth.errorMessage ?? 'যাচাই ব্যর্থ হয়েছে।');
      }
    } else {
      final authService = context.read<FirebaseAuthService>();
      final ok = await phoneAuth.loginWithOtp(code, authService);
      if (!mounted) return;
      if (ok) {
        final role = authService.currentUser!.role;
        final home = switch (role) {
          UserRole.chw => '/home_chw',
          UserRole.volunteer => '/home_volunteer',
          UserRole.guardian => '/home_mother',
        };
        Navigator.pushNamedAndRemoveUntil(context, home, (r) => false);
      } else {
        _showError(phoneAuth.errorMessage ?? 'লগইন ব্যর্থ হয়েছে।');
      }
    }
  }

  Future<void> _resend() async {
    final phoneAuth = context.read<PhoneAuthService>();
    await phoneAuth.sendOtp(
      fullPhone: _phone,
      isResend: true,
      onCodeSent: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('নতুন কোড পাঠানো হয়েছে।')),
        );
      },
      onFailed: (msg) {
        if (!mounted) return;
        _showError(msg);
      },
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.riskRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<PhoneAuthService>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('কোড যাচাই করুন', style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.primary50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mark_email_read_outlined,
                      color: AppColors.primary, size: 32),
                ),
                const SizedBox(height: 20),
                Text('৬-সংখ্যার কোড দিন', style: AppTextStyles.titleMd),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.textSecondary),
                    children: [
                      const TextSpan(text: 'কোড পাঠানো হয়েছে '),
                      TextSpan(
                        text: _phone,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' নম্বরে।'),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _CodeField(controller: _codeController),
                const SizedBox(height: 28),
                PushtiButton(
                  label: _isReset ? 'যাচাই করুন  →' : 'লগইন করুন  →',
                  loading: loading,
                  onPressed: _verify,
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: loading ? null : _resend,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                    child: Text(
                      'কোড পাননি? আবার পাঠান',
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeField extends StatelessWidget {
  final TextEditingController controller;
  const _CodeField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      maxLength: 6,
      textAlign: TextAlign.center,
      style: AppTextStyles.displayLg.copyWith(
        color: AppColors.textPrimary,
        letterSpacing: 16,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        counterText: '',
        filled: true,
        fillColor: AppColors.surfaceCard,
        hintText: '••••••',
        hintStyle: AppTextStyles.displayLg.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 16,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.riskRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.riskRed, width: 2),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'কোড দিন';
        if (v.length != 6) return '৬-সংখ্যার কোড দিন';
        return null;
      },
    );
  }
}
