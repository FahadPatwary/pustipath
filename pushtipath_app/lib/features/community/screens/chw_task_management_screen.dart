import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/task_service.dart';

/// CHW-facing screen to ASSIGN tasks to volunteers and MONITOR their progress.
/// Lists tasks the CHW created (with the assigned volunteer's name, status and
/// due date) and lets the CHW create a new task that notifies the volunteer.
class ChwTaskManagementScreen extends StatefulWidget {
  const ChwTaskManagementScreen({super.key});

  @override
  State<ChwTaskManagementScreen> createState() =>
      _ChwTaskManagementScreenState();
}

class _ChwTaskManagementScreenState extends State<ChwTaskManagementScreen> {
  final TaskService _taskService = TaskService();
  User? _user;
  bool _loading = true;
  bool _loaded = false;

  List<Map<String, dynamic>> _tasks = [];
  List<Map<String, dynamic>> _volunteers = [];
  Map<String, String> _volunteerNames = {};

  // Filter: 0 = all, 1 = pending/ongoing, 2 = completed
  int _filter = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _user = context.read<FirebaseAuthService>().currentUser;
    _load();
  }

  Future<void> _load() async {
    final user = _user;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }
    final results = await Future.wait([
      _taskService.fetchTasksByRole(user),
      _taskService.fetchVolunteers(),
    ]);
    if (!mounted) return;
    final tasks = results[0];
    final vols = results[1];
    setState(() {
      _tasks = tasks;
      _volunteers = vols;
      _volunteerNames = {
        for (final v in vols) v['id'] as String: v['name'] as String,
      };
      _loading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    return _tasks.where((t) {
      final status = (t['status'] as String?) ?? 'pending';
      if (_filter == 1) return status != 'completed';
      if (_filter == 2) return status == 'completed';
      return true;
    }).toList();
  }

  String _volunteerLabel(Map<String, dynamic> task) {
    final ids = (task['assignedVolunteers'] as List?)?.cast<String>() ?? [];
    if (ids.isEmpty) return 'কোনো স্বেচ্ছাসেবী নয়';
    final names = ids.map((id) => _volunteerNames[id] ?? 'স্বেচ্ছাসেবী').toList();
    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((t) => (t['status'] ?? 'pending') != 'completed').length;
    final completed = _tasks.where((t) => t['status'] == 'completed').length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
        title: Text('ভলান্টিয়ার কাজ ব্যবস্থাপনা', style: AppTextStyles.titleSm),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: _volunteers.isEmpty && !_loading
            ? () => _showError('কোনো সক্রিয় স্বেচ্ছাসেবী পাওয়া যায়নি।')
            : _openAssignDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('কাজ বরাদ্দ করুন',
            style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  // Monitoring summary
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          label: 'মোট কাজ',
                          count: _tasks.length,
                          color: AppColors.primary,
                          icon: Icons.assignment_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          label: 'চলমান',
                          count: pending,
                          color: Colors.orange.shade800,
                          icon: Icons.hourglass_top_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          label: 'সম্পন্ন',
                          count: completed,
                          color: Colors.green.shade700,
                          icon: Icons.check_circle_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Filter chips
                  Row(
                    children: [
                      _FilterChip('সব', 0, _filter, (i) => setState(() => _filter = i)),
                      const SizedBox(width: 8),
                      _FilterChip('চলমান', 1, _filter, (i) => setState(() => _filter = i)),
                      const SizedBox(width: 8),
                      _FilterChip('সম্পন্ন', 2, _filter, (i) => setState(() => _filter = i)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_filtered.isEmpty)
                    _emptyState()
                  else
                    ..._filtered.map(_taskCard),
                ],
              ),
            ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Icon(Icons.assignment_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'এখনও কোনো কাজ বরাদ্দ করা হয়নি।\n"কাজ বরাদ্দ করুন" বাটনে চাপ দিন।',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _taskCard(Map<String, dynamic> task) {
    final status = (task['status'] as String?) ?? 'pending';
    final title = (task['title'] as String?) ?? 'কাজ';
    final desc = (task['description'] as String?) ?? '';
    final due = (task['dueDate'] as Timestamp?)?.toDate();
    final (statusLabel, statusColor) = switch (status) {
      'completed' => ('সম্পন্ন', Colors.green.shade700),
      'in_progress' => ('চলমান', Colors.blue.shade700),
      _ => ('অপেক্ষমাণ', Colors.orange.shade800),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(title,
                    style: AppTextStyles.titleSm.copyWith(fontSize: 14)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(statusLabel,
                    style: AppTextStyles.labelSm.copyWith(
                        color: statusColor, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(desc,
                style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline,
                  size: 16, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(_volunteerLabel(task),
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis),
              ),
              if (due != null) ...[
                const Icon(Icons.event_outlined,
                    size: 16, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('${due.day}/${due.month}/${due.year}',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.riskRed),
    );
  }

  Future<void> _openAssignDialog() async {
    final user = _user;
    if (user == null) return;

    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? selectedVolunteerId =
        _volunteers.isNotEmpty ? _volunteers.first['id'] as String : null;
    DateTime dueDate = DateTime.now().add(const Duration(days: 3));

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        bool submitting = false;
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Future<void> submit() async {
              if (selectedVolunteerId == null) {
                _showError('একজন স্বেচ্ছাসেবী নির্বাচন করুন।');
                return;
              }
              if (titleCtrl.text.trim().isEmpty) {
                _showError('কাজের শিরোনাম দিন।');
                return;
              }
              setSheet(() => submitting = true);
              final id = await _taskService.createTask(
                user: user,
                title: titleCtrl.text.trim(),
                description: descCtrl.text.trim(),
                assignedVolunteers: [selectedVolunteerId!],
                dueDate: dueDate,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx, id != null);
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('নতুন কাজ বরাদ্দ করুন', style: AppTextStyles.titleMd),
                  const SizedBox(height: 16),
                  _label('স্বেচ্ছাসেবী'),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedVolunteerId,
                        hint: const Text('স্বেচ্ছাসেবী নির্বাচন করুন'),
                        items: _volunteers
                            .map((v) => DropdownMenuItem(
                                  value: v['id'] as String,
                                  child: Text(v['name'] as String,
                                      overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) => setSheet(() => selectedVolunteerId = v),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _label('শিরোনাম'),
                  const SizedBox(height: 6),
                  _input(titleCtrl, 'যেমন: রহিমের বাড়িতে RUTF পৌঁছে দিন'),
                  const SizedBox(height: 14),
                  _label('বিস্তারিত'),
                  const SizedBox(height: 6),
                  _input(descCtrl, 'অবস্থান, নির্দেশনা ইত্যাদি', maxLines: 3),
                  const SizedBox(height: 14),
                  _label('সময়সীমা'),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setSheet(() => dueDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${dueDate.day}/${dueDate.month}/${dueDate.year}',
                              style: AppTextStyles.bodyMd),
                          const Icon(Icons.calendar_today,
                              size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submitting ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('বরাদ্দ করুন ও বিজ্ঞপ্তি পাঠান'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('কাজ বরাদ্দ হয়েছে এবং স্বেচ্ছাসেবীকে জানানো হয়েছে।'),
          backgroundColor: AppColors.primary,
        ),
      );
      setState(() => _loading = true);
      await _load();
    } else if (created == false && mounted) {
      _showError('কাজ বরাদ্দ ব্যর্থ হয়েছে। আবার চেষ্টা করুন।');
    }
  }

  Widget _label(String text) => Text(text,
      style: AppTextStyles.labelMd.copyWith(
          color: AppColors.textPrimary, fontWeight: FontWeight.w600));

  Widget _input(TextEditingController c, String hint, {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: AppTextStyles.bodyMd,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.bg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text('$count',
              style: AppTextStyles.titleMd.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int index;
  final int active;
  final ValueChanged<int> onTap;
  const _FilterChip(this.label, this.index, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    final isActive = index == active;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isActive ? AppColors.primary : AppColors.borderLight),
        ),
        child: Text(label,
            style: AppTextStyles.labelMd.copyWith(
                color: isActive ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}
