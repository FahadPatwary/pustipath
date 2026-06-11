import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

class LoginScreenSimple extends StatefulWidget {
  const LoginScreenSimple({super.key});

  @override
  State<LoginScreenSimple> createState() => _LoginScreenSimpleState();
}

class _LoginScreenSimpleState extends State<LoginScreenSimple> {
  bool _isSignIn = true;

  // Sign-in fields
  final _signInFormKey = GlobalKey<FormState>();
  final _signInPhoneController = TextEditingController();
  final _signInPasswordController = TextEditingController();
  bool _signInObscure = true;

  // Sign-up fields
  final _signUpFormKey = GlobalKey<FormState>();
  final _signUpPhoneController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signUpConfirmController = TextEditingController();
  bool _signUpObscure = true;
  bool _signUpConfirmObscure = true;

  @override
  void dispose() {
    _signInPhoneController.dispose();
    _signInPasswordController.dispose();
    _signUpPhoneController.dispose();
    _signUpPasswordController.dispose();
    _signUpConfirmController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_signInFormKey.currentState!.validate()) return;
    final auth = context.read<FirebaseAuthService>();
    final fullPhone = '+880${_signInPhoneController.text.trim()}';
    final ok = await auth.login(fullPhone, _signInPasswordController.text.trim());
    if (!mounted) return;
    if (ok) {
      final route = switch (auth.currentUser!.role) {
        UserRole.chw => '/home_chw',
        UserRole.volunteer => '/home_volunteer',
        UserRole.guardian => '/home_mother',
      };
      Navigator.pushReplacementNamed(context, route);
    } else {
      _showError(auth.errorMessage ?? 'লগইন ব্যর্থ হয়েছে, আবার চেষ্টা করুন।');
    }
  }

  Future<void> _handleSignUp() async {
    if (!_signUpFormKey.currentState!.validate()) return;
    final fullPhone = '+880${_signUpPhoneController.text.trim()}';
    final password = _signUpPasswordController.text.trim();
    final auth = context.read<FirebaseAuthService>();
    final exists = await auth.isPhoneRegistered(fullPhone);
    if (!mounted) return;
    if (exists) {
      _showError('এই নম্বরে ইতিমধ্যে অ্যাকাউন্ট আছে। সাইন ইন করুন।');
      setState(() => _isSignIn = true);
      _signInPhoneController.text = _signUpPhoneController.text.trim();
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      '/registration_simple',
      arguments: {'phoneNumber': fullPhone, 'password': password},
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
    final l = AppLocalizations.of(context)!;
    final loading = context.watch<FirebaseAuthService>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // Logo + header
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.child_care_rounded,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(l.pushtipath,
                  style: AppTextStyles.displayLg
                      .copyWith(color: AppColors.primary)),
              const SizedBox(height: 6),
              Text(
                'শিশুর সুস্বাস্থ্যের পথে আপনাকে স্বাগতম',
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Segmented control
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _SegmentBtn(
                      label: 'সাইন ইন',
                      active: _isSignIn,
                      onTap: () => setState(() => _isSignIn = true),
                    ),
                    _SegmentBtn(
                      label: 'নতুন অ্যাকাউন্ট',
                      active: !_isSignIn,
                      onTap: () => setState(() => _isSignIn = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Form card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: _isSignIn
                      ? _SignInForm(
                          key: const ValueKey('signin'),
                          formKey: _signInFormKey,
                          phoneController: _signInPhoneController,
                          passwordController: _signInPasswordController,
                          obscure: _signInObscure,
                          onToggleObscure: () =>
                              setState(() => _signInObscure = !_signInObscure),
                          loading: loading,
                          onSubmit: _handleSignIn,
                          l: l,
                        )
                      : _SignUpForm(
                          key: const ValueKey('signup'),
                          formKey: _signUpFormKey,
                          phoneController: _signUpPhoneController,
                          passwordController: _signUpPasswordController,
                          confirmController: _signUpConfirmController,
                          obscure: _signUpObscure,
                          confirmObscure: _signUpConfirmObscure,
                          onToggleObscure: () =>
                              setState(() => _signUpObscure = !_signUpObscure),
                          onToggleConfirmObscure: () => setState(
                              () => _signUpConfirmObscure = !_signUpConfirmObscure),
                          loading: loading,
                          onSubmit: _handleSignUp,
                          l: l,
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Segmented button tab ─────────────────────────────────────────────────────

class _SegmentBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Sign-in form ─────────────────────────────────────────────────────────────

class _SignInForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final bool loading;
  final VoidCallback onSubmit;
  final AppLocalizations l;

  const _SignInForm({
    super.key,
    required this.formKey,
    required this.phoneController,
    required this.passwordController,
    required this.obscure,
    required this.onToggleObscure,
    required this.loading,
    required this.onSubmit,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(l.phoneNumber),
          const SizedBox(height: 8),
          _PhoneField(controller: phoneController),
          const SizedBox(height: 20),
          _FieldLabel(l.password),
          const SizedBox(height: 8),
          _PasswordField(
            controller: passwordController,
            hint: 'পাসওয়ার্ড দিন',
            obscure: obscure,
            onToggle: onToggleObscure,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(
                context,
                '/otp_request',
                arguments: {'mode': 'reset'},
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 4),
              ),
              child: Text(
                'পাসওয়ার্ড ভুলে গেছেন?',
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 8),
          PushtiButton(
            label: 'সাইন ইন  →',
            loading: loading,
            onPressed: onSubmit,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.borderLight)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'অথবা',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.textMuted),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.borderLight)),
            ],
          ),
          const SizedBox(height: 16),
          PushtiButton(
            label: 'OTP দিয়ে লগইন করুন',
            variant: PushtiButtonVariant.outlined,
            onPressed: () => Navigator.pushNamed(
              context,
              '/otp_request',
              arguments: {'mode': 'login'},
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sign-up form ─────────────────────────────────────────────────────────────

class _SignUpForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final bool obscure;
  final bool confirmObscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onToggleConfirmObscure;
  final bool loading;
  final VoidCallback onSubmit;
  final AppLocalizations l;

  const _SignUpForm({
    super.key,
    required this.formKey,
    required this.phoneController,
    required this.passwordController,
    required this.confirmController,
    required this.obscure,
    required this.confirmObscure,
    required this.onToggleObscure,
    required this.onToggleConfirmObscure,
    required this.loading,
    required this.onSubmit,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(l.phoneNumber),
          const SizedBox(height: 8),
          _PhoneField(controller: phoneController),
          const SizedBox(height: 20),
          _FieldLabel('পাসওয়ার্ড তৈরি করুন'),
          const SizedBox(height: 8),
          _PasswordField(
            controller: passwordController,
            hint: 'কমপক্ষে ৬ অক্ষর',
            obscure: obscure,
            onToggle: onToggleObscure,
          ),
          const SizedBox(height: 20),
          _FieldLabel('পাসওয়ার্ড নিশ্চিত করুন'),
          const SizedBox(height: 8),
          _PasswordField(
            controller: confirmController,
            hint: 'আবার পাসওয়ার্ড দিন',
            obscure: confirmObscure,
            onToggle: onToggleConfirmObscure,
            extraValidator: (v) => v != passwordController.text
                ? 'পাসওয়ার্ড মিলছে না'
                : null,
          ),
          const SizedBox(height: 8),
          Text(
            'পরবর্তী ধাপে প্রোফাইল সেটআপ করবেন।',
            style: AppTextStyles.bodySm
                .copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          PushtiButton(
            label: 'প্রোফাইল সেটআপে যান  →',
            loading: loading,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

// ─── Shared field widgets ─────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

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

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  const _PhoneField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      maxLength: 10,
      style: AppTextStyles.bodyMd.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        counterText: '',
        filled: true,
        fillColor: AppColors.bg,
        hintText: '1XXXXXXXXX',
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🇧🇩', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                '+880',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                  width: 1, height: 20, color: AppColors.borderLight),
              const SizedBox(width: 4),
            ],
          ),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.riskRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.riskRed, width: 2),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'ফোন নম্বর দিন';
        if (v.length != 10) return '+880 এর পরে ১০ সংখ্যা দিন';
        return null;
      },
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
        fillColor: AppColors.bg,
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
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.riskRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.riskRed, width: 2),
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
