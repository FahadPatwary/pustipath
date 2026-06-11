import 'package:flutter/material.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class ResultNormalScreen extends StatefulWidget {
  const ResultNormalScreen({super.key});

  @override
  State<ResultNormalScreen> createState() => _ResultNormalScreenState();
}

class _ResultNormalScreenState extends State<ResultNormalScreen> {
  Map<String, dynamic> _args = {};
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _args = (ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?) ??
          {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final childName = _args['child_name'] as String?;
    final confidence = (_args['confidence'] as double?) ?? 0.85;
    final muacCm = _args['muac_cm'] as double?;
    final weightKg = _args['weight_kg'] as double?;
    final heightCm = _args['height_cm'] as double?;
    final waz = _args['waz'] as double?;
    final stuntingProb = _args['stunting_prob'] as double?;
    final underweightProb = _args['underweight_prob'] as double?;
    final wastingProb = _args['wasting_prob'] as double?;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Icon(Icons.check_circle,
                  color: Color(0xFF16A34A), size: 100),
              const SizedBox(height: 16),
              Text(
                l.normal,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF16A34A),
                ),
              ),
              if (childName != null) ...[
                const SizedBox(height: 6),
                Text(
                  childName,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87),
                ),
              ],
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Risk Score: ${(confidence * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Color(0xFF16A34A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Measurements summary ──────────────────────────────────
              _sectionTitle('Measurements Taken'),
              const SizedBox(height: 10),
              _measurementsGrid(
                  muacCm: muacCm,
                  weightKg: weightKg,
                  heightCm: heightCm,
                  waz: waz),

              // ── MUAC indicator ────────────────────────────────────────
              if (muacCm != null) ...[
                const SizedBox(height: 20),
                _muacBar(muacCm),
              ],

              // ── ONNX indicator breakdown ──────────────────────────────
              if (stuntingProb != null ||
                  underweightProb != null ||
                  wastingProb != null) ...[
                const SizedBox(height: 20),
                _sectionTitle('AI Risk Breakdown'),
                const SizedBox(height: 10),
                _probRow('Stunting', stuntingProb ?? 0,
                    const Color(0xFF16A34A), 0.46),
                const SizedBox(height: 8),
                _probRow('Underweight', underweightProb ?? 0,
                    const Color(0xFF16A34A), 0.47),
                const SizedBox(height: 8),
                _probRow(
                    'Wasting', wastingProb ?? 0, const Color(0xFF16A34A), 0.37),
              ],

              const SizedBox(height: 28),

              // ── Actions ───────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        '/post_scan_summary',
                        arguments: Map<String, dynamic>.from(_args)
                          ..['result'] = 'normal',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(l.results,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                          context, '/home_mother', (r) => false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFF16A34A)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(l.dashboard,
                          style: const TextStyle(color: Color(0xFF16A34A))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Shared widget helpers ──────────────────────────────────────────────
  Widget _sectionTitle(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(text,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
      );

  Widget _measurementsGrid({
    required double? muacCm,
    required double? weightKg,
    required double? heightCm,
    required double? waz,
  }) {
    final items = <_MeasItem>[
      if (muacCm != null)
        _MeasItem('MUAC', '${muacCm.toStringAsFixed(1)} cm',
            Icons.accessibility_new, const Color(0xFF16A34A)),
      if (weightKg != null)
        _MeasItem('Weight', '${weightKg.toStringAsFixed(1)} kg',
            Icons.monitor_weight_outlined, Colors.blue),
      if (heightCm != null)
        _MeasItem('Height', '${heightCm.toStringAsFixed(1)} cm', Icons.height,
            Colors.purple),
      if (waz != null)
        _MeasItem('WAZ', waz.toStringAsFixed(2), Icons.show_chart,
            waz < -2 ? Colors.red : const Color(0xFF16A34A)),
    ];

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('No measurements recorded',
            style: TextStyle(color: Colors.black54)),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.4,
      children: items
          .map((m) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(m.icon, color: m.color, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(m.label,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey.shade600)),
                          Text(m.value,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: m.color)),
                        ],
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _muacBar(double muacCm) {
    final (label, color) = muacCm < 11.5
        ? ('SAM — Severe Acute Malnutrition', Colors.red)
        : muacCm < 12.5
            ? ('MAM — Moderate Acute Malnutrition', Colors.orange)
            : ('Normal', const Color(0xFF16A34A));
    final fill = ((muacCm - 9.0) / 7.0).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.accessibility_new, size: 16, color: Colors.black54),
          const SizedBox(width: 6),
          Text('MUAC: ${muacCm.toStringAsFixed(1)} cm  ·  $label',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fill,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            color: color,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('9 cm', style: TextStyle(fontSize: 10, color: Colors.grey)),
              Text('< 11.5 SAM', style: TextStyle(fontSize: 10, color: Colors.red)),
              Text('11.5–12.5 MAM',
                  style: TextStyle(fontSize: 10, color: Colors.orange)),
              Text('16 cm',
                  style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _probRow(String label, double prob, Color color, double threshold) {
    final flagged = prob >= threshold;
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label,
              style: const TextStyle(fontSize: 13, color: Colors.black87)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: prob.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              color: flagged ? Colors.red : color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(prob * 100).toStringAsFixed(0)}%',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: flagged ? Colors.red : Colors.black54)),
      ],
    );
  }
}

class _MeasItem {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MeasItem(this.label, this.value, this.icon, this.color);
}
