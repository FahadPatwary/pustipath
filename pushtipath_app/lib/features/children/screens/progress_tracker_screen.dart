import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/services/scan_service.dart';

class ProgressTrackerScreen extends StatefulWidget {
  const ProgressTrackerScreen({super.key});

  @override
  State<ProgressTrackerScreen> createState() => _ProgressTrackerScreenState();
}

class _ProgressTrackerScreenState extends State<ProgressTrackerScreen> {
  Child? _child;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _child = args?['child'] as Child?;
      if (_child != null) {
        context.read<ScanService>().fetchScanHistory(_child!.id);
      }
    }
  }

  Color _riskColor(RiskClass rc) => switch (rc) {
        RiskClass.green => const Color(0xFF16A34A),
        RiskClass.yellow => Colors.orange,
        RiskClass.red => Colors.red,
      };

  String _riskLabel(RiskClass rc) => switch (rc) {
        RiskClass.green => 'Normal',
        RiskClass.yellow => 'Moderate',
        RiskClass.red => 'Severe',
      };

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scanService = context.watch<ScanService>();
    final results = scanService.results;
    final latestMetric = scanService.latestMetric;
    final isLoading = scanService.isLoading;
    final childName = _child?.name ?? 'Child';

    // Take last 7 scans for chart
    final chartData = results.take(7).toList().reversed.toList();

    // Latest risk
    final latestResult = results.isNotEmpty ? results.first : null;
    final latestRisk = latestResult?.predictedClass ?? RiskClass.green;
    final latestColor = _riskColor(latestRisk);

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        title: Text(
          l.healthProgress,
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00A651)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00A651)),
            onPressed: () {
              if (_child != null) {
                context.read<ScanService>().fetchScanHistory(_child!.id);
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF16A34A)))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 8),
                    child: Center(
                      child: Text(
                        childName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'প্রতিদিনের পুষ্টির সাথে বেড়ে উঠছে আপনার স্বপ্ন',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Current status banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            latestColor,
                            latestColor.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              latestRisk == RiskClass.green
                                  ? Icons.check_circle
                                  : latestRisk == RiskClass.yellow
                                      ? Icons.warning_amber_rounded
                                      : Icons.dangerous,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current Status',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _riskLabel(latestRisk),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (latestResult != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Last scan: ${_formatDate(latestResult.createdAt)}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Metrics row
                  if (latestMetric != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _metricCard(
                              Icons.fitness_center,
                              l.weightChange,
                              '${latestMetric.weightKg.toStringAsFixed(1)} kg',
                              'Latest',
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _metricCard(
                              Icons.height,
                              l.heightGrowth,
                              latestMetric.heightCm != null
                                  ? '${latestMetric.heightCm!.toStringAsFixed(1)} cm'
                                  : '—',
                              'Latest',
                              Colors.blue,
                            ),
                          ),
                          if (latestMetric.muacCm != null) ...[
                            const SizedBox(width: 16),
                            Expanded(
                              child: _metricCard(
                                Icons.accessibility_new,
                                'MUAC',
                                '${latestMetric.muacCm!.toStringAsFixed(1)} cm',
                                latestMetric.muacCm! >= 12.5
                                    ? 'Normal'
                                    : latestMetric.muacCm! >= 11.5
                                        ? 'Moderate'
                                        : 'Severe',
                                latestMetric.muacCm! >= 12.5
                                    ? Colors.green
                                    : latestMetric.muacCm! >= 11.5
                                        ? Colors.orange
                                        : Colors.red,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Scan history chart
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF00A651).withValues(alpha: 0.1),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Scan History',
                            style: GoogleFonts.hindSiliguri(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (chartData.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  'No scans yet',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            SizedBox(
                              height: 120,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: chartData
                                    .asMap()
                                    .entries
                                    .map((e) {
                                      final r = e.value;
                                      final isLatest =
                                          e.key == chartData.length - 1;
                                      final color = _riskColor(r.predictedClass);
                                      return _chartBar(
                                        r.malnutritionRiskScore,
                                        isLatest,
                                        color,
                                      );
                                    })
                                    .toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: chartData
                                  .map(
                                    (r) => Text(
                                      _formatDate(r.createdAt),
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Scan history list
                  if (results.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Recent Scans',
                        style: GoogleFonts.hindSiliguri(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...results.take(5).map(
                          (r) => Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: _scanRow(r),
                          ),
                        ),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _metricCard(
    IconData icon,
    String title,
    String value,
    String subtitle,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF00A651).withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF00A651), size: 20),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartBar(double score, bool isLatest, Color color) {
    final height = (score * 100).clamp(8.0, 120.0);
    return Container(
      width: 24,
      height: height,
      decoration: BoxDecoration(
        color: isLatest ? color : color.withValues(alpha: 0.35),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }

  Widget _scanRow(AiAssessmentResult r) {
    final color = _riskColor(r.predictedClass);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _riskLabel(r.predictedClass),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
          ),
          Text(
            '${(r.malnutritionRiskScore * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatDate(r.createdAt),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
