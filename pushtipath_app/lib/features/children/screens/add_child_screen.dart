import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/child_service.dart';

const _kGreen = Color(0xFF00A651);
const _kGreenDark = Color(0xFF0D7A3E);
const _kBg = Color(0xFFF6F8F5);

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  String _selectedGender = 'male';
  DateTime? _selectedDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // ── Age preview ────────────────────────────────────────────────────────────
  String? get _ageLabel {
    final dob = _selectedDate;
    if (dob == null) return null;
    final now = DateTime.now();
    int months = (now.year - dob.year) * 12 + (now.month - dob.month);
    if (now.day < dob.day) months -= 1;
    if (months < 0) return null;
    if (months < 12) return '$months মাস বয়স';
    final y = months ~/ 12;
    final m = months % 12;
    return m == 0 ? '$y বছর বয়স' : '$y বছর $m মাস বয়স';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ??
          DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
      helpText: 'জন্ম তারিখ নির্বাচন করুন',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _kGreen,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.hindSiliguri()),
        backgroundColor: error ? Colors.red.shade600 : _kGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      _snack('দয়া করে শিশুর নাম লিখুন', error: true);
      return;
    }
    if (_selectedDate == null) {
      _snack('দয়া করে জন্ম তারিখ নির্বাচন করুন', error: true);
      return;
    }

    final authService = context.read<FirebaseAuthService>();
    final childService = context.read<ChildService>();
    final userId = authService.currentUser?.id;
    if (userId == null) {
      _snack('সেশন শেষ হয়ে গেছে। আবার লগইন করুন।', error: true);
      return;
    }

    setState(() => _isSaving = true);

    final child = await childService.addChild(
      motherId: userId,
      name: _nameController.text.trim(),
      dateOfBirth: _selectedDate!,
      gender: _selectedGender,
      birthWeightKg: double.tryParse(_weightController.text.trim()),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (child == null) {
      _snack(childService.error ?? 'শিশু যোগ করা ব্যর্থ হয়েছে।', error: true);
      return;
    }

    _snack('${child.name} সফলভাবে যোগ হয়েছে! 🎉');
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
          context, '/home_mother', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _kBg,
      body: CustomScrollView(
        slivers: [
          // ── Gradient hero header ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_kGreenDark, _kGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.mic_none_rounded,
                                color: Colors.white),
                            tooltip: l.comingSoon,
                            onPressed: () => _snack(l.comingSoon),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.child_care_rounded,
                                  color: Colors.white, size: 30),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'নতুন শিশু যোগ করুন',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'শিশুর পুষ্টি পর্যবেক্ষণ শুরু করুন',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 13,
                                      color: Colors.white
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Form card ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
              child: Column(
                children: [
                  _sectionCard(
                    icon: Icons.badge_outlined,
                    title: 'শিশুর নাম',
                    child: TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: GoogleFonts.hindSiliguri(
                          fontSize: 18, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration(l.childName),
                    ),
                  ),
                  const SizedBox(height: 14),

                  _sectionCard(
                    icon: Icons.wc_rounded,
                    title: 'শিশুর লিঙ্গ',
                    child: Row(
                      children: [
                        Expanded(
                            child: _genderCard(
                                'male', 'ছেলে', Icons.boy_rounded, Colors.blue)),
                        const SizedBox(width: 14),
                        Expanded(
                            child: _genderCard('female', 'মেয়ে',
                                Icons.girl_rounded, Colors.pink)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  _sectionCard(
                    icon: Icons.cake_outlined,
                    title: l.dateOfBirth,
                    child: GestureDetector(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: _kBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_rounded,
                                color: _kGreen),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedDate == null
                                        ? 'তারিখ নির্বাচন করুন'
                                        : DateFormat('dd MMM yyyy')
                                            .format(_selectedDate!),
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: _selectedDate == null
                                          ? Colors.grey
                                          : Colors.black87,
                                    ),
                                  ),
                                  if (_ageLabel != null)
                                    Text(
                                      _ageLabel!,
                                      style: GoogleFonts.hindSiliguri(
                                        fontSize: 12,
                                        color: _kGreenDark,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.edit_calendar_outlined,
                                color: Colors.grey.shade400, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  _sectionCard(
                    icon: Icons.monitor_weight_outlined,
                    title: 'জন্ম ওজন (কেজি)',
                    trailing: 'ঐচ্ছিক',
                    child: TextField(
                      controller: _weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      style: GoogleFonts.hindSiliguri(
                          fontSize: 18, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration('যেমন: ৩.২'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        color: _kBg,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kGreen,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 2,
            ),
            icon: _isSaving
                ? const SizedBox.shrink()
                : const Icon(Icons.check_circle_outline, color: Colors.white),
            label: _isSaving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  )
                : Text(
                    'সংরক্ষণ করুন',
                    style: GoogleFonts.hindSiliguri(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
          ),
        ),
      ),
    );
  }

  // ── Reusable pieces ────────────────────────────────────────────────────────
  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.hindSiliguri(color: Colors.grey.shade400),
        filled: true,
        fillColor: _kBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _kGreen, width: 2),
        ),
      );

  Widget _sectionCard({
    required IconData icon,
    required String title,
    String? trailing,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: _kGreen),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              if (trailing != null) ...[
                const Spacer(),
                Text(
                  trailing,
                  style: GoogleFonts.hindSiliguri(
                      fontSize: 11, color: Colors.grey.shade400),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _genderCard(String value, String label, IconData icon, Color color) {
    final isSelected = _selectedGender == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.08) : _kBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isSelected ? 0.18 : 0.10),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 34, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: GoogleFonts.hindSiliguri(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
