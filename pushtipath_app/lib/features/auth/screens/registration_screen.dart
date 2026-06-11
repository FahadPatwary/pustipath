import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/core/widgets/step_indicator.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/location_repository.dart';

class RegistrationScreenSimple extends StatefulWidget {
  const RegistrationScreenSimple({super.key});

  @override
  State<RegistrationScreenSimple> createState() =>
      _RegistrationScreenSimpleState();
}

class _RegistrationScreenSimpleState extends State<RegistrationScreenSimple> {
  int _step = 0; // 0, 1, 2

  // Step 1 form
  final _step1Key = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  String _selectedRole = 'mother';

  // Step 2 form
  final _step2Key = GlobalKey<FormState>();
  final _villageController = TextEditingController();
  final _postCodeController = TextEditingController();

  // Cascading location selection (Division → District → Upazila → Union),
  // sourced from the bundled Bangladesh geography JSON. All four are required
  // and determine the user's area/zone (matched against web-created areas).
  final _locationRepo = LocationRepository.instance;
  bool _locationsLoaded = false;
  LocationItem? _division;
  LocationItem? _district;
  LocationItem? _upazila;
  LocationItem? _union;

  // Step 3 form
  final _step3Key = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _nidController = TextEditingController();
  String? _selectedBloodGroup;
  DateTime? _dateOfBirth;

  // Passed args
  String? _phoneNumber;
  String? _password;
  bool _argsLoaded = false;

  static const _roles = ['mother', 'chw', 'volunteer'];
  static const _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  @override
  void initState() {
    super.initState();
    _locationRepo.ensureLoaded().then((_) {
      if (mounted) setState(() => _locationsLoaded = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _phoneNumber = args['phoneNumber'] as String?;
      _password = args['password'] as String?;
    }
    if (_phoneNumber == null || _password == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
      });
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _villageController.dispose();
    _postCodeController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _nidController.dispose();
    super.dispose();
  }

  void _next() {
    final valid = switch (_step) {
      0 => _step1Key.currentState!.validate(),
      1 => (_step2Key.currentState?.validate() ?? true) && _validateLocation(),
      _ => _step3Key.currentState?.validate() ?? true,
    };
    if (!valid) return;
    if (_step < 2) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  /// All four administrative levels are mandatory.
  bool _validateLocation() {
    if (_division == null ||
        _district == null ||
        _upazila == null ||
        _union == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('বিভাগ, জেলা, উপজেলা ও ইউনিয়ন — চারটিই নির্বাচন করুন।'),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _submit() async {
    final auth = context.read<FirebaseAuthService>();
    String? trim(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();

    final ok = await auth.register(
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneNumber!,
      password: _password!,
      role: _selectedRole,
      email: trim(_emailController),
      district: _district?.name,
      upazila: _upazila?.name,
      village: trim(_villageController),
      unionName: _union?.name,
      division: _division?.name,
      postCode: trim(_postCodeController),
      divisionId: _division?.id,
      districtId: _district?.id,
      upazilaId: _upazila?.id,
      unionId: _union?.id,
      divisionBn: _division?.bnName,
      districtBn: _district?.bnName,
      upazilaBn: _upazila?.bnName,
      unionBn: _union?.bnName,
      emergencyContactName: trim(_emergencyNameController),
      emergencyContactPhone: trim(_emergencyPhoneController),
      dateOfBirth: _dateOfBirth,
      bloodGroup: _selectedBloodGroup,
      nidNumber: trim(_nidController),
    );

    if (!mounted) return;

    if (ok) {
      final route = switch (_selectedRole) {
        'chw' => '/home_chw',
        'volunteer' => '/home_volunteer',
        'mother' => '/add_child',
        _ => '/home_mother',
      };
      Navigator.pushReplacementNamed(context, route);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              auth.errorMessage ?? 'নিবন্ধন ব্যর্থ হয়েছে, আবার চেষ্টা করুন।'),
          backgroundColor: AppColors.riskRed,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final loading = context.watch<FirebaseAuthService>().isLoading;

    final stepLabels = ['পরিচয়', 'ঠিকানা', 'অতিরিক্ত'];
    final stepTitles = [
      'আপনার পরিচয়',
      'আপনার ঠিকানা',
      'অতিরিক্ত তথ্য',
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: _back,
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
              ),
        title: Text(l.profileSetup, style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: StepIndicator(steps: stepLabels, currentStep: _step),
          ),
          const SizedBox(height: 16),

          // Phone banner
          if (_phoneNumber != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.phone_android,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      _phoneNumber!,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_phoneNumber != null) const SizedBox(height: 16),

          // Step content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: _buildStepContent(
                  key: ValueKey(_step),
                  step: _step,
                  title: stepTitles[_step],
                  l: l),
            ),
          ),

          // Bottom navigation
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            color: AppColors.bg,
            child: Row(
              children: [
                if (_step > 0) ...[
                  Expanded(
                    child: PushtiButton(
                      label: '← পিছনে',
                      variant: PushtiButtonVariant.outlined,
                      onPressed: _back,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: PushtiButton(
                    label: _step < 2 ? 'পরবর্তী  →' : 'সম্পন্ন করুন  →',
                    loading: loading,
                    onPressed: _next,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent({
    required Key key,
    required int step,
    required String title,
    required AppLocalizations l,
  }) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleMd),
          const SizedBox(height: 20),
          if (step == 0) _buildStep1(l),
          if (step == 1) _buildStep2(l),
          if (step == 2) _buildStep3(l),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Step 1: Identity ────────────────────────────────────────────────────────

  Widget _buildStep1(AppLocalizations l) {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('পুরো নাম *'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _fullNameController,
            hint: 'আপনার পুরো নাম লিখুন',
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'নাম দিন' : null,
          ),
          const SizedBox(height: 24),
          _FieldLabel('ভূমিকা *'),
          const SizedBox(height: 12),
          _RoleSelector(
            selected: _selectedRole,
            roles: _roles,
            onChanged: (r) => setState(() => _selectedRole = r),
          ),
        ],
      ),
    );
  }

  // ── Step 2: Location ────────────────────────────────────────────────────────

  Widget _buildStep2(AppLocalizations l) {
    if (!_locationsLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('বিভাগ *'),
          const SizedBox(height: 8),
          _LocationDropdown(
            hint: 'বিভাগ নির্বাচন করুন',
            value: _division,
            items: _locationRepo.divisions,
            onChanged: (v) => setState(() {
              _division = v;
              _district = null;
              _upazila = null;
              _union = null;
            }),
          ),
          const SizedBox(height: 16),
          _FieldLabel('জেলা *'),
          const SizedBox(height: 8),
          _LocationDropdown(
            hint: 'জেলা নির্বাচন করুন',
            value: _district,
            items: _division == null
                ? const []
                : _locationRepo.districtsOf(_division!.id),
            onChanged: (v) => setState(() {
              _district = v;
              _upazila = null;
              _union = null;
            }),
          ),
          const SizedBox(height: 16),
          _FieldLabel('উপজেলা *'),
          const SizedBox(height: 8),
          _LocationDropdown(
            hint: 'উপজেলা নির্বাচন করুন',
            value: _upazila,
            items: _district == null
                ? const []
                : _locationRepo.upazilasOf(_district!.id),
            onChanged: (v) => setState(() {
              _upazila = v;
              _union = null;
            }),
          ),
          const SizedBox(height: 16),
          _FieldLabel('ইউনিয়ন *'),
          const SizedBox(height: 8),
          _LocationDropdown(
            hint: 'ইউনিয়ন নির্বাচন করুন',
            value: _union,
            items: _upazila == null
                ? const []
                : _locationRepo.unionsOf(_upazila!.id),
            onChanged: (v) => setState(() => _union = v),
          ),
          const SizedBox(height: 16),
          _FieldLabel('গ্রাম'),
          const SizedBox(height: 8),
          _StyledTextField(
              controller: _villageController, hint: 'আপনার গ্রামের নাম'),
          const SizedBox(height: 16),
          _FieldLabel('পোস্ট কোড'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _postCodeController,
            hint: '4 সংখ্যার পোস্ট কোড',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.isEmpty) return null;
              if (!RegExp(r'^\d{4}$').hasMatch(v)) {
                return 'পোস্ট কোড ৪ সংখ্যার হতে হবে';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ── Step 3: Additional ──────────────────────────────────────────────────────

  Widget _buildStep3(AppLocalizations l) {
    return Form(
      key: _step3Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel('ইমেইল (ঐচ্ছিক)'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _emailController,
            hint: 'example@email.com',
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.isEmpty) return null;
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                return 'সঠিক ইমেইল দিন';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Date of birth
          _FieldLabel('জন্ম তারিখ (ঐচ্ছিক)'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _dateOfBirth != null
                        ? '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'
                        : 'তারিখ বেছে নিন',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: _dateOfBirth != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  const Icon(Icons.calendar_today,
                      color: AppColors.primary, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Blood group
          _FieldLabel('রক্তের গ্রুপ (ঐচ্ছিক)'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedBloodGroup,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceCard,
              hintText: 'রক্তের গ্রুপ বেছে নিন',
              hintStyle:
                  AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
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
            ),
            items: _bloodGroups
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) => setState(() => _selectedBloodGroup = v),
          ),
          const SizedBox(height: 20),

          _FieldLabel('জাতীয় পরিচয় পত্র নম্বর (ঐচ্ছিক)'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _nidController,
            hint: '10 বা 17 সংখ্যার NID',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.isEmpty) return null;
              if (v.length != 10 && v.length != 17) {
                return 'NID ১০ বা ১৭ সংখ্যার হতে হবে';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          Text(
            'জরুরি যোগাযোগ',
            style: AppTextStyles.titleSm,
          ),
          const SizedBox(height: 16),
          _FieldLabel('নাম'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _emergencyNameController,
            hint: 'জরুরি যোগাযোগের নাম',
          ),
          const SizedBox(height: 16),
          _FieldLabel('ফোন নম্বর'),
          const SizedBox(height: 8),
          _StyledTextField(
            controller: _emergencyPhoneController,
            hint: '01XXXXXXXXX',
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.isEmpty) return null;
              if (v.length != 11 || !v.startsWith('01')) {
                return 'সঠিক বাংলাদেশী নম্বর দিন (01XXXXXXXXX)';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

// ─── Role selector ────────────────────────────────────────────────────────────

class _RoleSelector extends StatelessWidget {
  final String selected;
  final List<String> roles;
  final ValueChanged<String> onChanged;

  const _RoleSelector({
    required this.selected,
    required this.roles,
    required this.onChanged,
  });

  static const _roleData = {
    'mother': (label: 'মা / অভিভাবক', icon: Icons.favorite_rounded),
    'chw': (label: 'স্বাস্থ্যকর্মী', icon: Icons.medical_services_rounded),
    'volunteer': (label: 'স্বেচ্ছাসেবী', icon: Icons.volunteer_activism),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: roles.map((role) {
        final data = _roleData[role];
        if (data == null) return const SizedBox.shrink();
        final isSelected = selected == role;
        return GestureDetector(
          onTap: () => onChanged(role),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.06)
                  : AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.borderLight,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    data.icon,
                    size: 20,
                    color: isSelected ? Colors.white : AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  data.label,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const Spacer(),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.primary
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderLight,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check,
                          color: Colors.white, size: 13)
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Shared form widgets ──────────────────────────────────────────────────────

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

/// Cascading dropdown for a single administrative level. Shows the Bengali
/// label with the English name, and is disabled until its parent is chosen.
class _LocationDropdown extends StatelessWidget {
  final String hint;
  final LocationItem? value;
  final List<LocationItem> items;
  final ValueChanged<LocationItem?> onChanged;

  const _LocationDropdown({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = items.isNotEmpty;
    // Ensure the current value is still part of the items list.
    final current =
        (value != null && items.any((i) => i.id == value!.id)) ? value : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: enabled ? AppColors.surfaceCard : AppColors.surfaceCard.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<LocationItem>(
          isExpanded: true,
          value: current,
          hint: Text(hint,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted)),
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
          items: items
              .map((i) => DropdownMenuItem<LocationItem>(
                    value: i,
                    child: Text(
                      i.bnName.isNotEmpty ? '${i.bnName} (${i.name})' : i.name,
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ))
              .toList(),
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const _StyledTextField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: AppTextStyles.bodyMd.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surfaceCard,
        hintText: hint,
        hintStyle:
            AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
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
    );
  }
}
