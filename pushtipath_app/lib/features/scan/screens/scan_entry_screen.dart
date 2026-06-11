import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/pushti_button.dart';
import 'package:pushtipath_app/core/widgets/step_indicator.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/child_service.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';

class ScanEntryScreen extends StatefulWidget {
  const ScanEntryScreen({super.key});

  @override
  State<ScanEntryScreen> createState() => _ScanEntryScreenState();
}

class _ScanEntryScreenState extends State<ScanEntryScreen> {
  String? _childId;
  String? _childName;
  bool _argsLoaded = false;
  Child? _selectedChild;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _childId = args?['child_id'] as String?;
      _childName = args?['child_name'] as String?;
      if (_childId == null) _loadFirstChild();
    }
  }

  void _loadFirstChild() {
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    if (userId == null) return;
    final childService = context.read<ChildService>();
    if (childService.children.isEmpty) {
      childService.fetchChildren(userId).then((_) {
        if (mounted && childService.children.isNotEmpty) {
          setState(() => _selectedChild = childService.children.first);
        }
      });
    } else {
      setState(() => _selectedChild = childService.children.first);
    }
  }

  void _startScan() {
    final user = context.read<FirebaseAuthService>().currentUser;
    final child = _selectedChild;

    if (user == null || child == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('শিশু বেছে নিন'),
          backgroundColor: AppColors.riskRed,
        ),
      );
      return;
    }

    // Check permission using role-based service
    final permissionService = RolePermissionService(user: user);
    if (!permissionService.canScanChild(child.motherId, childId: child.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(permissionService.getAccessDeniedMessage('স্ক্যান')),
          backgroundColor: AppColors.riskRed,
        ),
      );
      return;
    }

    final childId = _childId ?? _selectedChild?.id;
    final childName = _childName ?? _selectedChild?.name;
    Navigator.pushNamed(
      context,
      '/anthropometric_input',
      arguments: {
        if (childId != null) 'child_id': childId,
        if (childName != null) 'child_name': childName,
        if (_selectedChild != null) 'child': _selectedChild,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final children = context.watch<ChildService>().children;
    final activeChild = _selectedChild ??
        (_childId != null
            ? children.where((c) => c.id == _childId).firstOrNull
            : null);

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
        title: Text(l.scanChild, style: AppTextStyles.titleSm),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: StepIndicator(
              steps: const ['মাপ', 'মুখ', 'বাহু', 'ফলাফল'],
              currentStep: 0,
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selected child card
                  if (activeChild != null || _childName != null)
                    _SelectedChildCard(
                      child: activeChild,
                      name: _childName ?? activeChild?.name,
                      age: activeChild?.ageDisplay,
                      onChangeTap: children.length > 1
                          ? () => _showChildPicker(context, children)
                          : null,
                    ),
                  if (activeChild == null && _childName == null &&
                      children.isNotEmpty)
                    _ChildDropdown(
                      children: children,
                      selected: _selectedChild,
                      onChanged: (c) => setState(() => _selectedChild = c),
                    ),
                  const SizedBox(height: 24),

                  Text('স্ক্যান প্রক্রিয়া', style: AppTextStyles.titleSm),
                  const SizedBox(height: 16),

                  // Instruction steps
                  _InstructionCard(
                    step: 1,
                    icon: Icons.scale_rounded,
                    title: 'মাপজোক',
                    desc: 'শিশুর ওজন, উচ্চতা ও বাহুর মাপ দিন',
                  ),
                  const SizedBox(height: 12),
                  _InstructionCard(
                    step: 2,
                    icon: Icons.face_rounded,
                    title: 'মুখের ছবি',
                    desc: 'ভালো আলোতে শিশুর মুখের সামনের ছবি তুলুন',
                  ),
                  const SizedBox(height: 12),
                  _InstructionCard(
                    step: 3,
                    icon: Icons.accessibility_new_rounded,
                    title: 'বাহুর ছবি',
                    desc: 'শিশুর বাম বাহুর ছবি তুলুন MUAC যাচাইয়ের জন্য',
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Start scan button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: PushtiButton(
              label: 'স্ক্যান শুরু করুন  →',
              onPressed: _startScan,
              icon: Icons.camera_alt_rounded,
            ),
          ),
        ],
      ),
    );
  }

  void _showChildPicker(BuildContext context, List<Child> children) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('শিশু বেছে নিন', style: AppTextStyles.titleSm),
            const SizedBox(height: 16),
            ...children.map((c) => ListTile(
                  leading: const Icon(Icons.child_care_rounded,
                      color: AppColors.primary),
                  title: Text(c.name,
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textPrimary)),
                  subtitle:
                      Text(c.ageDisplay, style: AppTextStyles.bodySm),
                  onTap: () {
                    setState(() => _selectedChild = c);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Child display card ───────────────────────────────────────────────────────

class _SelectedChildCard extends StatelessWidget {
  final Child? child;
  final String? name;
  final String? age;
  final VoidCallback? onChangeTap;

  const _SelectedChildCard({
    this.child,
    this.name,
    this.age,
    this.onChangeTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFemale = child?.gender == 'female';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isFemale
                  ? const Color(0xFFFCE4EC)
                  : const Color(0xFFE3F2FD),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFemale ? Icons.girl_rounded : Icons.boy_rounded,
              size: 24,
              color: isFemale ? const Color(0xFFC2185B) : const Color(0xFF1565C0),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name ?? 'অজানা শিশু',
                  style:
                      AppTextStyles.labelMd.copyWith(color: AppColors.textPrimary),
                ),
                if (age != null)
                  Text(age!, style: AppTextStyles.bodySm),
              ],
            ),
          ),
          if (onChangeTap != null)
            TextButton(
              onPressed: onChangeTap,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              child: Text('পরিবর্তন',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.primary)),
            ),
        ],
      ),
    );
  }
}

// ─── Child dropdown (when multiple) ──────────────────────────────────────────

class _ChildDropdown extends StatelessWidget {
  final List<Child> children;
  final Child? selected;
  final ValueChanged<Child?> onChanged;

  const _ChildDropdown({
    required this.children,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('শিশু বেছে নিন',
            style:
                AppTextStyles.labelMd.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        DropdownButtonFormField<Child>(
          initialValue: selected,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceCard,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          items: children
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(
                      '${c.name} (${c.ageDisplay})',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textPrimary),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ─── Instruction card ─────────────────────────────────────────────────────────

class _InstructionCard extends StatelessWidget {
  final int step;
  final IconData icon;
  final String title;
  final String desc;

  const _InstructionCard({
    required this.step,
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$step',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMd),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
