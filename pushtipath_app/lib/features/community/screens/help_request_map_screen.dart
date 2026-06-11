import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/help_request.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/community_service.dart';

class HelpRequestMapScreen extends StatefulWidget {
  const HelpRequestMapScreen({super.key});

  @override
  State<HelpRequestMapScreen> createState() => _HelpRequestMapScreenState();
}

class _HelpRequestMapScreenState extends State<HelpRequestMapScreen> {
  bool _submitting = false;
  HelpRequestType _selectedType = HelpRequestType.generalHelp;
  UrgencyLevel _selectedUrgency = UrgencyLevel.medium;
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRequests());
  }

  void _loadRequests() {
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    if (userId != null) {
      context.read<CommunityService>().fetchHelpRequests(userId);
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Labels & colors ────────────────────────────────────────────────────────

  Color _statusColor(HelpRequestStatus s) => switch (s) {
        HelpRequestStatus.pending => Colors.orange,
        HelpRequestStatus.assigned => Colors.blue,
        HelpRequestStatus.inProgress => const Color(0xFF16A34A),
        HelpRequestStatus.resolved => Colors.grey,
        HelpRequestStatus.cancelled => Colors.red,
      };

  String _statusLabel(HelpRequestStatus s) => switch (s) {
        HelpRequestStatus.pending => 'অপেক্ষমাণ',
        HelpRequestStatus.assigned => 'নির্ধারিত',
        HelpRequestStatus.inProgress => 'চলমান',
        HelpRequestStatus.resolved => 'সমাধান',
        HelpRequestStatus.cancelled => 'বাতিল',
      };

  String _typeLabel(HelpRequestType t) => switch (t) {
        HelpRequestType.medicalEmergency => 'চিকিৎসা জরুরি',
        HelpRequestType.foodSupport => 'খাদ্য সহায়তা',
        HelpRequestType.counseling => 'পরামর্শ',
        HelpRequestType.generalHelp => 'সাধারণ সাহায্য',
      };

  IconData _typeIcon(HelpRequestType t) => switch (t) {
        HelpRequestType.medicalEmergency => Icons.local_hospital,
        HelpRequestType.foodSupport => Icons.restaurant,
        HelpRequestType.counseling => Icons.psychology,
        HelpRequestType.generalHelp => Icons.help,
      };

  Color _urgencyColor(UrgencyLevel u) => switch (u) {
        UrgencyLevel.low => Colors.green,
        UrgencyLevel.medium => Colors.orange,
        UrgencyLevel.high => Colors.red.shade700,
        UrgencyLevel.emergency => Colors.red,
      };

  String _urgencyLabel(UrgencyLevel u) => switch (u) {
        UrgencyLevel.low => 'কম',
        UrgencyLevel.medium => 'মাঝারি',
        UrgencyLevel.high => 'বেশি',
        UrgencyLevel.emergency => 'জরুরি',
      };

  // ── Submit request ─────────────────────────────────────────────────────────

  Future<void> _submitRequest() async {
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    if (userId == null) return;
    setState(() => _submitting = true);
    final result = await context.read<CommunityService>().submitHelpRequest(
          userId: userId,
          type: _selectedType,
          urgency: _selectedUrgency,
          description:
              _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.pop(context);
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('সাহায্যের অনুরোধ পাঠানো হয়েছে'),
        backgroundColor: Color(0xFF16A34A),
      ));
      Navigator.pushNamed(context, '/request_tracking');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('অনুরোধ পাঠাতে ব্যর্থ হয়েছে'),
        backgroundColor: Colors.red,
      ));
    }
  }

  // ── Help request bottom sheet ──────────────────────────────────────────────

  void _showRequestSheet() {
    _descCtrl.clear();
    _selectedType = HelpRequestType.generalHelp;
    _selectedUrgency = UrgencyLevel.medium;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'সাহায্যের অনুরোধ পাঠান',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                'আপনার প্রয়োজন জানান, আমরা সাহায্য করব',
                style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 20),

              // Type selector
              Text('সাহায্যের ধরন',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700)),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 3,
                physics: const NeverScrollableScrollPhysics(),
                children: HelpRequestType.values.map((t) {
                  final sel = _selectedType == t;
                  return GestureDetector(
                    onTap: () => setSheet(() => _selectedType = t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFFEC5B13)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel
                              ? const Color(0xFFEC5B13)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_typeIcon(t),
                              size: 16,
                              color: sel
                                  ? Colors.white
                                  : Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            _typeLabel(t),
                            style: TextStyle(
                              color: sel
                                  ? Colors.white
                                  : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Urgency
              Text('জরুরি মাত্রা',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700)),
              const SizedBox(height: 10),
              Row(
                children: UrgencyLevel.values.map((u) {
                  final sel = _selectedUrgency == u;
                  final c = _urgencyColor(u);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          setSheet(() => _selectedUrgency = u),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color:
                              sel ? c.withValues(alpha: 0.15) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color:
                                  sel ? c : Colors.transparent,
                              width: 2),
                        ),
                        child: Text(
                          _urgencyLabel(u),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: sel ? c : Colors.grey.shade500,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Description
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'বিস্তারিত বলুন (ঐচ্ছিক)...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEC5B13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'অনুরোধ পাঠান',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final community = context.watch<CommunityService>();
    final user = context.watch<FirebaseAuthService>().currentUser;
    final firstName = (user?.fullName ?? 'আপনার').split(' ').first;
    final requests = community.helpRequests;
    final activeRequests = requests
        .where((r) =>
            r.status == HelpRequestStatus.pending ||
            r.status == HelpRequestStatus.assigned ||
            r.status == HelpRequestStatus.inProgress)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text(
          'সম্প্রদায় সহায়তা',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFFEC5B13),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFFEC5B13),
        onRefresh: () async => _loadRequests(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── CHW Card ──────────────────────────────────────────────────
              _ChwContactCard(firstName: firstName),

              // ── Quick actions ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'আপনি কী করতে চান?',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickCard(
                            icon: Icons.sos_rounded,
                            label: 'সাহায্য চাই',
                            sublabel: 'CHW কে অনুরোধ',
                            color: const Color(0xFFEC5B13),
                            onTap: _showRequestSheet,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickCard(
                            icon: Icons.emergency,
                            label: 'জরুরি সাহায্য',
                            sublabel: 'তাৎক্ষণিক সহায়তা',
                            color: Colors.red,
                            onTap: () => Navigator.pushNamed(
                                context, '/emergency_help'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickCard(
                            icon: Icons.chat_bubble_rounded,
                            label: 'চ্যাট করুন',
                            sublabel: 'বার্তা পাঠান',
                            color: const Color(0xFF00A651),
                            onTap: () =>
                                Navigator.pushNamed(context, '/chat_list'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickCard(
                            icon: Icons.group_rounded,
                            label: 'পরিবার শেয়ার',
                            sublabel: 'পরিবারের সাথে',
                            color: const Color(0xFF8B5CF6),
                            onTap: () =>
                                Navigator.pushNamed(context, '/family_sharing'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Active requests ───────────────────────────────────────────
              if (activeRequests.isNotEmpty) ...[
                _sectionHeader('সক্রিয় অনুরোধ', Icons.pending_actions),
                ...activeRequests.map((r) => _ActiveRequestCard(
                      request: r,
                      statusColor: _statusColor(r.status),
                      statusLabel: _statusLabel(r.status),
                      typeLabel: _typeLabel(r.requestType),
                      typeIcon: _typeIcon(r.requestType),
                      onTrack: () =>
                          Navigator.pushNamed(context, '/request_tracking'),
                    )),
                const SizedBox(height: 8),
              ],

              // ── Health tips carousel ──────────────────────────────────────
              _sectionHeader('স্বাস্থ্য পরামর্শ', Icons.tips_and_updates),
              const _HealthTipsCarousel(),

              // ── Request history ───────────────────────────────────────────
              if (requests.isNotEmpty) ...[
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'পূর্ববর্তী অনুরোধ',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(
                            context, '/request_tracking'),
                        child: const Text(
                          'সব দেখুন',
                          style: TextStyle(
                              color: Color(0xFFEC5B13),
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                ...requests.take(3).map((r) => _HistoryRow(
                      typeLabel: _typeLabel(r.requestType),
                      statusLabel: _statusLabel(r.status),
                      statusColor: _statusColor(r.status),
                      date: _dateStr(r.createdAt),
                    )),
              ],

              // ── Emergency banner ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.call, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'জাতীয় জরুরি সেবা',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15),
                            ),
                            Text(
                              l.call999ForHelp,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            '999',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'স্বাস্থ্য বাতায়ন: 16743',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'help_request_fab',
        onPressed: _showRequestSheet,
        backgroundColor: const Color(0xFFEC5B13),
        elevation: 6,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text(
          'সাহায্য চাই',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFEC5B13)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
        ],
      ),
    );
  }

  String _dateStr(DateTime d) {
    const months = [
      'জান', 'ফেব', 'মার', 'এপ্র', 'মে', 'জুন',
      'জুল', 'আগ', 'সেপ', 'অক্ট', 'নভ', 'ডিস',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}

// ── CHW Contact Card ──────────────────────────────────────────────────────────

class _ChwContactCard extends StatelessWidget {
  const _ChwContactCard({required this.firstName});
  final String firstName;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEC5B13), Color(0xFFEF7C3B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEC5B13).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'স্বাগতম, $firstName আপা!',
            style: const TextStyle(
                color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          const Text(
            'আপনার স্বাস্থ্যসেবা টিম',
            style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.medical_services,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHW ফাতেমা',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                      Row(
                        children: [
                          Icon(Icons.circle,
                              color: Color(0xFF4ADE80), size: 8),
                          SizedBox(width: 4),
                          Text(
                            'অনলাইন • কমিউনিটি স্বাস্থ্যকর্মী',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _iconBtn(
                      Icons.call,
                      () => Navigator.pushNamed(
                        context,
                        '/chat',
                        arguments: {
                          'name': 'CHW ফাতেমা',
                          'role': 'কমিউনিটি স্বাস্থ্যকর্মী',
                          'avatar': Icons.medical_services,
                          'isOnline': true,
                          'color': const Color(0xFF00A651),
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    _iconBtn(
                      Icons.chat,
                      () => Navigator.pushNamed(
                        context,
                        '/chat',
                        arguments: {
                          'name': 'CHW ফাতেমা',
                          'role': 'কমিউনিটি স্বাস্থ্যকর্মী',
                          'avatar': Icons.medical_services,
                          'isOnline': true,
                          'color': const Color(0xFF00A651),
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(icon, color: const Color(0xFFEC5B13), size: 18),
      ),
    );
  }
}

// ── Quick action card ─────────────────────────────────────────────────────────

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.black87),
                  ),
                  Text(
                    sublabel,
                    style: TextStyle(
                        fontSize: 10, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Active request card ───────────────────────────────────────────────────────

class _ActiveRequestCard extends StatelessWidget {
  const _ActiveRequestCard({
    required this.request,
    required this.statusColor,
    required this.statusLabel,
    required this.typeLabel,
    required this.typeIcon,
    required this.onTrack,
  });

  final HelpRequest request;
  final Color statusColor;
  final String statusLabel;
  final String typeLabel;
  final IconData typeIcon;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(typeIcon, color: statusColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  typeLabel,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        statusLabel,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTrack,
            child: Text(
              'ট্র্যাক করুন',
              style: TextStyle(
                  color: statusColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Health Tips Carousel ──────────────────────────────────────────────────────

class _HealthTipsCarousel extends StatelessWidget {
  const _HealthTipsCarousel();

  static const _tips = [
    _Tip(
      icon: Icons.pregnant_woman,
      color: Color(0xFF8B5CF6),
      title: 'গর্ভাবস্থায় পুষ্টি',
      body: 'প্রতিদিন আয়রন ও ফলিক অ্যাসিড ট্যাবলেট খান। '
          'সবুজ শাকসবজি ও ফল বেশি খান।',
    ),
    _Tip(
      icon: Icons.child_care,
      color: Color(0xFF3B82F6),
      title: 'শিশুর যত্ন',
      body: 'জন্মের পর ৬ মাস শুধু মায়ের বুকের দুধ খাওয়ান। '
          'টিকা কার্ড সময়মতো পূরণ করুন।',
    ),
    _Tip(
      icon: Icons.wash,
      color: Color(0xFF00A651),
      title: 'পরিষ্কার-পরিচ্ছন্নতা',
      body: 'খাওয়ার আগে ও পরে, টয়লেট ব্যবহারের পরে সাবান দিয়ে হাত ধুন।',
    ),
    _Tip(
      icon: Icons.vaccines,
      color: Color(0xFFF97316),
      title: 'টিকা সময়সূচি',
      body: 'শিশুর ৬ সপ্তাহ, ১০ সপ্তাহ ও ১৪ সপ্তাহে টিকা নিন। '
          'EPI কেন্দ্রে যান।',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tips.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final tip = _tips[i];
          return Container(
            width: 240,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: tip.color.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                  color: tip.color.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tip.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tip.icon, color: tip.color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: tip.color,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        tip.body,
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                            height: 1.4),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Tip {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  const _Tip({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });
}

// ── History row ───────────────────────────────────────────────────────────────

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.typeLabel,
    required this.statusLabel,
    required this.statusColor,
    required this.date,
  });

  final String typeLabel;
  final String statusLabel;
  final Color statusColor;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
                color: statusColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              typeLabel,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black87),
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            date,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}
