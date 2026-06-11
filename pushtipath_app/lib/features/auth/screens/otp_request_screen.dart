import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/services/phone_auth_service.dart';

/// Phone-number entry that requests an SMS OTP. Reused for two flows via the
/// `mode` route argument: `'login'` (OTP sign-in) and `'reset'` (forgot
/// password). On success it pushes `/otp_verify` with the same mode + phone.
class OtpRequestScreen extends StatefulWidget {
  const OtpRequestScreen({super.key});

  @override
  State<OtpRequestScreen> createState() => _OtpRequestScreenState();
}

class _OtpRequestScreenState extends State<OtpRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _mode = 'login';
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['mode'] is String) {
      _mode = args['mode'] as String;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool get _isReset => _mode == 'reset';

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    final phoneAuth = context.read<PhoneAuthService>();
    final fullPhone = '+880${_phoneController.text.trim()}';

    await phoneAuth.sendOtp(
      fullPhone: fullPhone,
      onCodeSent: () {
        if (!mounted) return;
        Navigator.pushNamed(
          context,
          '/otp_verify',
          arguments: {'mode': _mode, 'phone': fullPhone},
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
        title: Text(
          _isReset ? 'পাসওয়ার্ড রিসেট' : 'OTP দিয়ে লগইন',
          style: AppTextStyles.titleSm,
        ),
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
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isReset ? Icons.lock_reset : Icons.sms_outlined,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _isReset
                      ? 'আপনার নম্বরে একটি যাচাই কোড পাঠানো হবে'
                      : 'পাসওয়ার্ড ছাড়াই OTP দিয়ে লগইন করুন',
                  style: AppTextStyles.titleMd,
                ),
                const SizedBox(height: 8),
                Text(
                  'আপনার নিবন্ধিত ফোন নম্বরটি দিন। আমরা একটি ৬-সংখ্যার কোড পাঠাব।',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),
                Text(
                  'ফোন নম্বর',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _PhoneField(controller: _phoneController),
                const SizedBox(height: 28),
                PushtiButton(
                  label: 'কোড পাঠান  →',
                  loading: loading,
                  onPressed: _sendOtp,
                ),
              ],
            ),
          ),
        ),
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
        fillColor: AppColors.surfaceCard,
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
              Container(width: 1, height: 20, color: AppColors.borderLight),
              const SizedBox(width: 4),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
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
        if (v == null || v.isEmpty) return 'ফোন নম্বর দিন';
        if (v.length != 10) return '+880 এর পরে ১০ সংখ্যা দিন';
        return null;
      },
    );
  }
}
