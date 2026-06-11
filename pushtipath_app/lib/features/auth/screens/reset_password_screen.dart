import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/services/phone_auth_service.dart';

/// Final step of the phone-verified password reset. The user is already
/// phone-verified (signed in via OTP); this collects and applies the new
/// password through the `resetPasswordWithOtp` Cloud Function.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _confirmObscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final phoneAuth = context.read<PhoneAuthService>();
    final ok = await phoneAuth.resetPassword(_passwordController.text.trim());
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('পাসওয়ার্ড পরিবর্তন হয়েছে। নতুন পাসওয়ার্ড দিয়ে লগইন করুন।'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(phoneAuth.errorMessage ?? 'পাসওয়ার্ড পরিবর্তন ব্যর্থ হয়েছে।'),
          backgroundColor: AppColors.riskRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<PhoneAuthService>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('নতুন পাসওয়ার্ড', style: AppTextStyles.titleSm),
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
                  child: const Icon(Icons.password_rounded,
                      color: AppColors.primary, size: 32),
                ),
                const SizedBox(height: 20),
                Text('নতুন পাসওয়ার্ড সেট করুন', style: AppTextStyles.titleMd),
                const SizedBox(height: 8),
                Text(
                  'আপনার ফোন নম্বর যাচাই হয়েছে। এখন একটি নতুন পাসওয়ার্ড দিন।',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),
                _Label('নতুন পাসওয়ার্ড'),
                const SizedBox(height: 8),
                _PasswordField(
                  controller: _passwordController,
                  hint: 'কমপক্ষে ৬ অক্ষর',
                  obscure: _obscure,
                  onToggle: () => setState(() => _obscure = !_obscure),
                ),
                const SizedBox(height: 20),
                _Label('পাসওয়ার্ড নিশ্চিত করুন'),
                const SizedBox(height: 8),
                _PasswordField(
                  controller: _confirmController,
                  hint: 'আবার পাসওয়ার্ড দিন',
                  obscure: _confirmObscure,
                  onToggle: () =>
                      setState(() => _confirmObscure = !_confirmObscure),
                  extraValidator: (v) => v != _passwordController.text
                      ? 'পাসওয়ার্ড মিলছে না'
                      : null,
                ),
                const SizedBox(height: 28),
                PushtiButton(
                  label: 'পাসওয়ার্ড পরিবর্তন করুন  →',
                  loading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelMd.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?)? extraValidator;

  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.obscure,
    required this.onToggle,
    this.extraValidator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: AppTextStyles.bodyMd.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surfaceCard,
        hintText: hint,
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.textMuted,
            size: 20,
          ),
          onPressed: onToggle,
        ),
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
        if (v == null || v.isEmpty) return 'পাসওয়ার্ড দিন';
        if (v.length < 6) return 'কমপক্ষে ৬ অক্ষর হতে হবে';
        return extraValidator?.call(v);
      },
    );
  }
}
