import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  // Edit-mode controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _upazilaCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _districtCtrl.dispose();
    _upazilaCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  void _openEditSheet(User user) {
    _nameCtrl.text = user.fullName == user.phoneNumber ? '' : user.fullName;
    _emailCtrl.text = user.email ?? '';
    _districtCtrl.text = user.district ?? '';
    _upazilaCtrl.text = user.upazila ?? '';
    _villageCtrl.text = user.village ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EditSheet(
        formKey: _formKey,
        nameCtrl: _nameCtrl,
        emailCtrl: _emailCtrl,
        districtCtrl: _districtCtrl,
        upazilaCtrl: _upazilaCtrl,
        villageCtrl: _villageCtrl,
        saving: _saving,
        onSave: () => _saveProfile(ctx),
      ),
    );
  }

  Future<void> _saveProfile(BuildContext sheetCtx) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final auth = context.read<FirebaseAuthService>();
    final ok = await auth.updateProfile(
      fullName: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : null,
      email: _emailCtrl.text.trim().isNotEmpty ? _emailCtrl.text.trim() : null,
      district: _districtCtrl.text.trim().isNotEmpty
          ? _districtCtrl.text.trim()
          : null,
      upazila: _upazilaCtrl.text.trim().isNotEmpty
          ? _upazilaCtrl.text.trim()
          : null,
      village: _villageCtrl.text.trim().isNotEmpty
          ? _villageCtrl.text.trim()
          : null,
    );

    setState(() => _saving = false);
    if (mounted) {
      Navigator.pop(sheetCtx);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'প্রোফাইল আপডেট হয়েছে' : 'আপডেট ব্যর্থ হয়েছে'),
          backgroundColor: ok ? const Color(0xFF16A34A) : Colors.red,
        ),
      );
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'লগআউট করবেন?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('আপনি কি নিশ্চিতভাবে লগআউট করতে চান?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<FirebaseAuthService>().logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (_) => false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text(
              'লগআউট',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<FirebaseAuthService>().currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: user == null
          ? _buildUnauthenticated()
          : CustomScrollView(
              slivers: [
                _buildSliverAppBar(user),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInfoSection(
                          'ব্যক্তিগত তথ্য',
                          Icons.person_outline,
                          [
                            _InfoRow(
                              icon: Icons.badge_outlined,
                              label: 'পূর্ণ নাম',
                              value: user.fullName == user.phoneNumber
                                  ? '—'
                                  : user.fullName,
                            ),
                            _InfoRow(
                              icon: Icons.phone_outlined,
                              label: 'ফোন নম্বর',
                              value: user.phoneNumber,
                            ),
                            _InfoRow(
                              icon: Icons.email_outlined,
                              label: 'ইমেইল',
                              value: user.email?.isNotEmpty == true
                                  ? user.email!
                                  : '—',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildInfoSection(
                          'অবস্থান',
                          Icons.location_on_outlined,
                          [
                            _InfoRow(
                              icon: Icons.location_city_outlined,
                              label: 'জেলা',
                              value: user.district?.isNotEmpty == true
                                  ? user.district!
                                  : '—',
                            ),
                            _InfoRow(
                              icon: Icons.map_outlined,
                              label: 'উপজেলা',
                              value: user.upazila?.isNotEmpty == true
                                  ? user.upazila!
                                  : '—',
                            ),
                            _InfoRow(
                              icon: Icons.home_outlined,
                              label: 'গ্রাম',
                              value: user.village?.isNotEmpty == true
                                  ? user.village!
                                  : '—',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildInfoSection(
                          'অ্যাকাউন্ট',
                          Icons.manage_accounts_outlined,
                          [
                            _InfoRow(
                              icon: Icons.work_outline,
                              label: 'ভূমিকা',
                              value: _roleBn(user.role),
                            ),
                            if (user.role == UserRole.guardian &&
                                user.numberOfChildren != null)
                              _InfoRow(
                                icon: Icons.child_care,
                                label: 'শিশু সংখ্যা',
                                value: '${user.numberOfChildren} জন',
                              ),
                            _InfoRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'যোগদানের তারিখ',
                              value: _formatDate(user.createdAt),
                            ),
                            if (user.lastLoginAt != null)
                              _InfoRow(
                                icon: Icons.access_time_outlined,
                                label: 'সর্বশেষ লগইন',
                                value: _formatDate(user.lastLoginAt!),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Logout button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _confirmLogout,
                            icon: const Icon(Icons.logout, color: Colors.orange),
                            label: const Text(
                              'লগআউট',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.orange),
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  SliverAppBar _buildSliverAppBar(User user) {
    final initials = _initials(user);
    final roleColor = _roleColor(user.role);

    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: roleColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: Colors.white),
          tooltip: 'সম্পাদনা করুন',
          onPressed: () => _openEditSheet(user),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [roleColor, roleColor.withValues(alpha: 0.75)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                // Avatar
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: roleColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.fullName == user.phoneNumber
                      ? 'ব্যবহারকারী'
                      : user.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _roleBn(user.role),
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
        ),
        titlePadding: EdgeInsets.zero,
      ),
      title: Text(
        user.fullName == user.phoneNumber ? 'প্রোফাইল' : user.fullName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildInfoSection(
    String title,
    IconData icon,
    List<Widget> rows,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: const Color(0xFF16A34A)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF16A34A),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ...rows,
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildUnauthenticated() {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('প্রোফাইল'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('আপনি লগইন করেননি'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/login'),
              child: const Text('লগইন করুন'),
            ),
          ],
        ),
      ),
    );
  }

  // ── helpers ──────────────────────────────────────────────────────

  String _initials(User user) {
    if (user.firstName != null && user.firstName!.isNotEmpty) {
      final first = user.firstName![0].toUpperCase();
      final last = (user.lastName?.isNotEmpty == true)
          ? user.lastName![0].toUpperCase()
          : '';
      return '$first$last';
    }
    return user.phoneNumber.length >= 2
        ? user.phoneNumber.substring(user.phoneNumber.length - 2)
        : '??';
  }

  String _roleBn(UserRole role) => switch (role) {
        UserRole.guardian => 'মা / অভিভাবক',
        UserRole.chw => 'কমিউনিটি স্বাস্থ্যকর্মী',
        UserRole.volunteer => 'স্বেচ্ছাসেবক',
      };

  Color _roleColor(UserRole role) => switch (role) {
        UserRole.guardian => const Color(0xFF16A34A),
        UserRole.chw => const Color(0xFF2563EB),
        UserRole.volunteer => const Color(0xFF7C3AED),
      };

  String _formatDate(DateTime dt) {
    const months = [
      'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
    ];
    return '${dt.day} ${months[dt.month - 1]}, ${dt.year}';
  }
}

// ── Info row widget ───────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade500),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Edit bottom sheet ─────────────────────────────────────────────

class _EditSheet extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController districtCtrl;
  final TextEditingController upazilaCtrl;
  final TextEditingController villageCtrl;
  final bool saving;
  final VoidCallback onSave;

  const _EditSheet({
    required this.formKey,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.districtCtrl,
    required this.upazilaCtrl,
    required this.villageCtrl,
    required this.saving,
    required this.onSave,
  });

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: widget.formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'প্রোফাইল সম্পাদনা',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              _field('পূর্ণ নাম', Icons.person_outline, widget.nameCtrl),
              const SizedBox(height: 14),
              _field(
                'ইমেইল',
                Icons.email_outlined,
                widget.emailCtrl,
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _field(
                'জেলা',
                Icons.location_city_outlined,
                widget.districtCtrl,
              ),
              const SizedBox(height: 14),
              _field('উপজেলা', Icons.map_outlined, widget.upazilaCtrl),
              const SizedBox(height: 14),
              _field('গ্রাম', Icons.home_outlined, widget.villageCtrl),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.saving ? null : widget.onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: widget.saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'সংরক্ষণ করুন',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    IconData icon,
    TextEditingController ctrl, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF16A34A), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF16A34A), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
    );
  }
}
