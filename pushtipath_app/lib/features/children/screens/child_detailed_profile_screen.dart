import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/services/child_service.dart';

class ChildDetailedProfileScreen extends StatefulWidget {
  const ChildDetailedProfileScreen({super.key});

  @override
  State<ChildDetailedProfileScreen> createState() =>
      _ChildDetailedProfileScreenState();
}

class _ChildDetailedProfileScreenState
    extends State<ChildDetailedProfileScreen> {
  Child? _child;
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _child = args?['child'] as Child?;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final child = _child;

    if (child == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('Child not found.')),
      );
    }

    final (statusText, statusColor, statusBg) = switch (child.currentRiskStatus) {
      'yellow' => (l.moderate, Colors.orange, Colors.orange.shade50),
      'red' => (l.severe, Colors.red, Colors.red.shade50),
      _ => (l.normal, const Color(0xFF16A34A), const Color(0xFFDCFCE7)),
    };

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          child.name,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.black87),
            onPressed: () => _showEditDialog(context, child),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Profile card ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 90,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: child.gender == 'female'
                          ? Colors.pink.shade50
                          : Colors.blue.shade50,
                    ),
                    child: Icon(
                      child.gender == 'female' ? Icons.girl : Icons.boy,
                      size: 56,
                      color: child.gender == 'female'
                          ? Colors.pink
                          : Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Age: ${child.ageDisplay}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                        if (child.gender != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            child.gender == 'female' ? 'Girl' : 'Boy',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Metrics row ──────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _metricCard(
                    l.weight,
                    child.birthWeightKg != null
                        ? child.birthWeightKg!.toStringAsFixed(1)
                        : '—',
                    l.kg,
                    Icons.monitor_weight_outlined,
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _metricCard(
                    'Age',
                    child.ageInMonths.toString(),
                    'mo',
                    Icons.cake,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Health details ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Health Report',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _listRow(
                    'Risk Status',
                    child.currentRiskStatus?.toUpperCase() ?? 'Not assessed',
                    Icons.analytics,
                    Colors.blue,
                  ),
                  if (child.lastAssessmentDate != null) ...[
                    const Divider(height: 24),
                    _listRow(
                      'Last Assessment',
                      _formatDate(child.lastAssessmentDate!),
                      Icons.history,
                      Colors.grey,
                    ),
                  ],
                  const Divider(height: 24),
                  _listRow(
                    'Under Treatment',
                    child.isUnderTreatment ? 'Yes' : 'No',
                    Icons.local_hospital,
                    child.isUnderTreatment ? Colors.red : Colors.green,
                  ),
                  if (child.fatherName != null) ...[
                    const Divider(height: 24),
                    _listRow(
                      "Father's Name",
                      child.fatherName!,
                      Icons.person,
                      Colors.teal,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── Actions ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/scan_entry',
                  arguments: {'child_id': child.id, 'child_name': child.name},
                ),
                icon: const Icon(Icons.document_scanner, color: Colors.white),
                label: const Text(
                  'Start New Scan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/progress_tracker',
                  arguments: {'child': child},
                ),
                icon: const Icon(Icons.bar_chart, color: Color(0xFF16A34A)),
                label: const Text(
                  'View Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16A34A),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF16A34A), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 14,
                  color: color.withOpacity(0.8),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _listRow(
    String title,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _showEditDialog(BuildContext context, Child child) {
    final nameCtrl = TextEditingController(text: child.name);
    final weightCtrl =
        TextEditingController(text: child.birthWeightKg?.toString() ?? '');
    final fatherCtrl = TextEditingController(text: child.fatherName ?? '');
    String? selectedGender = child.gender;
    bool isUnderTreatment = child.isUnderTreatment;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Boy')),
                    DropdownMenuItem(value: 'female', child: Text('Girl')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedGender = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Birth Weight (kg)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fatherCtrl,
                  decoration: const InputDecoration(labelText: "Father's Name"),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Under Treatment'),
                  value: isUnderTreatment,
                  onChanged: (v) => setDialogState(() => isUnderTreatment = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedChild = Child(
                  id: child.id,
                  motherId: child.motherId,
                  name: nameCtrl.text,
                  dateOfBirth: child.dateOfBirth,
                  gender: selectedGender,
                  birthWeightKg: double.tryParse(weightCtrl.text),
                  fatherName: fatherCtrl.text,
                  isUnderTreatment: isUnderTreatment,
                  createdAt: child.createdAt,
                  updatedAt: DateTime.now(),
                  isActive: child.isActive,
                  // Maintain other fields
                  birthOrder: child.birthOrder,
                  isPremature: child.isPremature,
                  congenitalDiseases: child.congenitalDiseases,
                  allergies: child.allergies,
                  vaccinationStatus: child.vaccinationStatus,
                  currentRiskStatus: child.currentRiskStatus,
                  lastAssessmentDate: child.lastAssessmentDate,
                  fatherEducation: child.fatherEducation,
                  motherEducation: child.motherEducation,
                  monthlyIncomeBDT: child.monthlyIncomeBDT,
                );

                final success =
                    await context.read<ChildService>().updateChild(updatedChild);
                if (success) {
                  setState(() => _child = updatedChild);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
