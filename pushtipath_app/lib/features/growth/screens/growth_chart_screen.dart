import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/models/child.dart';
import 'package:pushtipath_app/services/child_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/models/anthropometric_metric.dart';

enum _ChartType { weight, height, muac }

class GrowthChartScreen extends StatefulWidget {
  const GrowthChartScreen({super.key});

  @override
  State<GrowthChartScreen> createState() => _GrowthChartScreenState();
}

class _GrowthChartScreenState extends State<GrowthChartScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  _ChartType _type = _ChartType.weight;
  Child? _child;
  String? _metricsLoadedFor;
  bool _childrenRequested = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(() {
      setState(() {
        _type = _ChartType.values[_tabs.index];
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Child && _child == null) {
      _child = args;
    }
    // Ensure the child list is loaded so the selector has options even when
    // this screen is opened without a specific child argument.
    if (!_childrenRequested) {
      _childrenRequested = true;
      final svc = context.read<ChildService>();
      final userId = context.read<FirebaseAuthService>().currentUser?.id;
      if (svc.children.isEmpty && userId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) svc.fetchChildren(userId);
        });
      }
    }
  }

  /// Loads metrics for [childId] once (avoids refetching on every rebuild).
  void _ensureMetrics(String childId) {
    if (_metricsLoadedFor == childId) return;
    _metricsLoadedFor = childId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ChildService>().fetchMetrics(childId);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChildService>(
      builder: (context, svc, _) {
        final children = svc.children;
        // Selected child: explicit selection (arg/dropdown) if still valid,
        // otherwise default to the first available child.
        final Child? child = (_child != null &&
                (children.isEmpty || children.any((c) => c.id == _child!.id)))
            ? _child
            : (children.isNotEmpty ? children.first : null);

        if (child == null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              title: const Text('বৃদ্ধি চার্ট'),
            ),
            body: Center(
              child: svc.isLoading
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.child_care,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text('কোনো শিশুর তথ্য নেই',
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 16)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/add_child'),
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('শিশু যোগ করুন',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
            ),
          );
        }

        _ensureMetrics(child.id);
        final metrics = svc.metricsFor(child.id);

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            title: const Text('বৃদ্ধি চার্ট'),
            bottom: TabBar(
              controller: _tabs,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: const [
                Tab(text: 'ওজন'),
                Tab(text: 'উচ্চতা'),
                Tab(text: 'MUAC'),
              ],
            ),
          ),
          body: Column(
            children: [
              _ChildSelector(
                children: children,
                selected: child,
                onSelect: (c) {
                  setState(() => _child = c);
                  _ensureMetrics(c.id);
                },
              ),
              if (svc.isLoading && metrics.isEmpty)
                const Expanded(
                    child: Center(child: CircularProgressIndicator()))
              else ...[
                _StatusBanner(metrics: metrics, type: _type, child: child),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _GrowthChart(
                      metrics: metrics,
                      type: _type,
                      child: child,
                    ),
                  ),
                ),
                _MetricsTable(metrics: metrics, type: _type),
              ],
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'growth_chart_fab',
            backgroundColor: AppColors.primary,
            onPressed: () => _showAddMeasurementSheet(context, child),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('পরিমাপ যোগ করুন',
                style: TextStyle(color: Colors.white)),
          ),
        );
      },
    );
  }

  void _showAddMeasurementSheet(BuildContext context, Child child) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _AddMeasurementForm(child: child),
    );
  }
}

/// Horizontal child picker shown above the chart. Lets the user switch between
/// any of their registered children.
class _ChildSelector extends StatelessWidget {
  final List<Child> children;
  final Child selected;
  final ValueChanged<Child> onSelect;

  const _ChildSelector({
    required this.children,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primaryDark,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          const Icon(Icons.child_care, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Child>(
                  isExpanded: true,
                  value: children.any((c) => c.id == selected.id)
                      ? children.firstWhere((c) => c.id == selected.id)
                      : selected,
                  icon: const Icon(Icons.arrow_drop_down,
                      color: AppColors.primary),
                  items: (children.isEmpty ? [selected] : children)
                      .map((c) => DropdownMenuItem<Child>(
                            value: c,
                            child: Text(
                              '${c.name}  •  ${c.ageDisplay}',
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (c) {
                    if (c != null) onSelect(c);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMeasurementForm extends StatefulWidget {
  final Child child;
  const _AddMeasurementForm({required this.child});

  @override
  State<_AddMeasurementForm> createState() => _AddMeasurementFormState();
}

class _AddMeasurementFormState extends State<_AddMeasurementForm> {
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _muacCtrl = TextEditingController();

  String? _weightError;
  String? _heightError;
  String? _muacError;
  bool _saving = false;

  static const _weightMin = 1.5;
  static const _weightMax = 30.0;
  static const _heightMin = 40.0;
  static const _heightMax = 130.0;
  static const _muacMin = 9.0;
  static const _muacMax = 22.0;

  String? _validateWeight(String val) {
    final v = double.tryParse(val);
    if (v == null) return 'সংখ্যা লিখুন';
    if (v < _weightMin || v > _weightMax) {
      return 'ওজন $_weightMin–$_weightMax কেজির মধ্যে হতে হবে';
    }
    return null;
  }

  String? _validateHeight(String val) {
    if (val.isEmpty) return null;
    final v = double.tryParse(val);
    if (v == null) return 'সংখ্যা লিখুন';
    if (v < _heightMin || v > _heightMax) {
      return 'উচ্চতা $_heightMin–$_heightMax সেমির মধ্যে হতে হবে';
    }
    return null;
  }

  String? _validateMuac(String val) {
    if (val.isEmpty) return null;
    final v = double.tryParse(val);
    if (v == null) return 'সংখ্যা লিখুন';
    if (v < _muacMin || v > _muacMax) {
      return 'MUAC $_muacMin–$_muacMax সেমির মধ্যে হতে হবে';
    }
    return null;
  }

  bool get _isValid =>
      _weightError == null &&
      _heightError == null &&
      _muacError == null &&
      _weightCtrl.text.isNotEmpty;

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _muacCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.straighten, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('নতুন পরিমাপ',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text('WHO নির্দেশিকা অনুযায়ী বৈধ মান লিখুন',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 16),
          _ValidatedField(
            controller: _weightCtrl,
            label: 'ওজন (কেজি) *',
            hint: '${_weightMin}–$_weightMax',
            errorText: _weightError,
            onChanged: (v) => setState(() => _weightError = _validateWeight(v)),
          ),
          const SizedBox(height: 12),
          _ValidatedField(
            controller: _heightCtrl,
            label: 'উচ্চতা (সেমি)',
            hint: '${_heightMin}–$_heightMax',
            errorText: _heightError,
            onChanged: (v) => setState(() => _heightError = _validateHeight(v)),
          ),
          const SizedBox(height: 12),
          _ValidatedField(
            controller: _muacCtrl,
            label: 'MUAC বাহু পরিধি (সেমি)',
            hint: '${_muacMin}–$_muacMax • স্বাভাবিক ≥১২.৫',
            errorText: _muacError,
            onChanged: (v) => setState(() => _muacError = _validateMuac(v)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isValid ? AppColors.primary : AppColors.borderLight,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isValid && !_saving
                  ? () async {
                      setState(() => _saving = true);
                      final svc = context.read<ChildService>();
                      final navigator = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await svc.addMetric(
                        childId: widget.child.id,
                        weightKg: double.parse(_weightCtrl.text),
                        heightCm: double.tryParse(_heightCtrl.text),
                        muacCm: double.tryParse(_muacCtrl.text),
                        measuredAt: DateTime.now(),
                      );
                      if (!mounted) return;
                      navigator.pop();
                      messenger.showSnackBar(SnackBar(
                        content: Text(ok
                            ? 'পরিমাপ সংরক্ষিত হয়েছে'
                            : 'পরিমাপ যোগ করা হয়েছে (অফলাইন)'),
                        backgroundColor:
                            ok ? AppColors.primary : AppColors.amber,
                        duration: const Duration(seconds: 2),
                      ));
                    }
                  : null,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text('সংরক্ষণ করুন',
                      style: TextStyle(
                          color: _isValid ? Colors.white : AppColors.textMuted,
                          fontSize: 16)),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ValidatedField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? errorText;
  final ValueChanged<String> onChanged;

  const _ValidatedField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.riskRed),
        ),
        errorText: errorText,
        errorStyle: const TextStyle(color: AppColors.riskRed, fontSize: 11),
        suffixIcon: hasError
            ? const Icon(Icons.error_outline, color: AppColors.riskRed, size: 18)
            : null,
      ),
    );
  }
}

// ── WHO reference z-score lines ───────────────────────────────────────────────
// Values represent [median, -2SD, -3SD, +2SD]

const _whoWeightBoys = <int, List<double>>{
  0: [3.3, 2.5, 2.1, 4.3],
  3: [6.0, 4.6, 4.0, 7.6],
  6: [7.9, 6.4, 5.7, 9.8],
  9: [9.2, 7.5, 6.7, 11.3],
  12: [10.2, 8.4, 7.5, 12.5],
  18: [11.5, 9.6, 8.6, 14.0],
  24: [12.4, 10.4, 9.3, 15.3],
};

const _whoWeightGirls = <int, List<double>>{
  0: [3.2, 2.4, 2.0, 4.2],
  3: [5.4, 4.1, 3.6, 7.0],
  6: [7.3, 5.7, 5.1, 9.2],
  9: [8.2, 6.5, 5.8, 10.5],
  12: [8.9, 7.0, 6.3, 11.5],
  18: [10.2, 8.1, 7.2, 13.0],
  24: [11.5, 9.2, 8.2, 14.8],
};

const _whoHeightBoys = <int, List<double>>{
  0: [49.9, 46.1, 44.2, 53.7],
  3: [61.4, 57.3, 55.3, 65.5],
  6: [67.6, 63.3, 61.2, 71.9],
  9: [72.0, 67.5, 65.2, 76.5],
  12: [75.7, 71.0, 68.6, 80.5],
  18: [82.3, 76.9, 74.2, 87.7],
  24: [87.1, 81.7, 79.1, 92.5],
};

const _whoHeightGirls = <int, List<double>>{
  0: [49.1, 45.4, 43.6, 52.9],
  3: [59.8, 55.6, 53.5, 64.0],
  6: [65.7, 61.2, 58.9, 70.3],
  9: [70.1, 65.3, 62.9, 74.8],
  12: [74.0, 68.9, 66.4, 79.2],
  18: [80.7, 74.9, 72.0, 86.5],
  24: [85.7, 80.0, 77.1, 91.3],
};

class _GrowthChart extends StatelessWidget {
  final List<AnthropometricMetric> metrics;
  final _ChartType type;
  final Child child;

  const _GrowthChart(
      {required this.metrics, required this.type, required this.child});

  List<FlSpot> _spots() {
    final sorted = [...metrics]
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    return sorted.map((m) {
      final ageMonths =
          m.measuredAt.difference(child.dateOfBirth).inDays / 30.44;
      double? val;
      if (type == _ChartType.weight) val = m.weightKg;
      if (type == _ChartType.height) val = m.heightCm;
      if (type == _ChartType.muac) val = m.muacCm;
      return val != null ? FlSpot(ageMonths.clamp(0, 24), val) : null;
    }).whereType<FlSpot>().toList();
  }

  List<LineChartBarData> _whoLines() {
    if (type == _ChartType.muac) return [];

    final isBoy = child.gender?.toLowerCase() == 'male';
    Map<int, List<double>> data;

    if (type == _ChartType.weight) {
      data = isBoy ? _whoWeightBoys : _whoWeightGirls;
    } else {
      data = isBoy ? _whoHeightBoys : _whoHeightGirls;
    }

    final median = <FlSpot>[];
    final minus2 = <FlSpot>[];
    final minus3 = <FlSpot>[];
    final plus2 = <FlSpot>[];

    data.forEach((age, vals) {
      median.add(FlSpot(age.toDouble(), vals[0]));
      minus2.add(FlSpot(age.toDouble(), vals[1]));
      minus3.add(FlSpot(age.toDouble(), vals[2]));
      plus2.add(FlSpot(age.toDouble(), vals[3]));
    });

    LineChartBarData line(List<FlSpot> s, Color c, bool dash) =>
        LineChartBarData(
          spots: s,
          color: c.withValues(alpha: 0.4),
          barWidth: 1.2,
          isCurved: true,
          dotData: const FlDotData(show: false),
          dashArray: dash ? [4, 4] : null,
        );

    return [
      line(plus2, Colors.green, true),
      line(median, Colors.green, false),
      line(minus2, Colors.orange, true),
      line(minus3, Colors.red, true),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final spots = _spots();
    if (spots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('এখনো কোনো তথ্য নেই',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
            const SizedBox(height: 8),
            Text('নিচের বোতাম থেকে পরিমাপ যোগ করুন',
                style: TextStyle(color: Colors.grey.shade400)),
          ],
        ),
      );
    }

    final allLines = [
      LineChartBarData(
        spots: spots,
        color: AppColors.primary,
        barWidth: 3,
        isCurved: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (s, p, bar, i) => FlDotCirclePainter(
            radius: 4,
            color: AppColors.primary,
            strokeColor: Colors.white,
            strokeWidth: 2,
          ),
        ),
        belowBarData: BarAreaData(
          show: true,
          color: AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      ..._whoLines(),
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 24, 16),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: Colors.grey.shade200, strokeWidth: 1),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade300),
                left: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                axisNameWidget: Text(_yLabel(),
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  getTitlesWidget: (v, m) => Text(v.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 10)),
                ),
              ),
              bottomTitles: AxisTitles(
                axisNameWidget: const Text('বয়স (মাস)',
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, m) => Text(v.toInt().toString(),
                      style: const TextStyle(fontSize: 10)),
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: allLines,
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) => touchedSpots
                    .map((s) => LineTooltipItem(
                          '${s.y.toStringAsFixed(2)} ${_unit()}\nবয়স: ${s.x.toStringAsFixed(1)} মাস',
                          const TextStyle(color: Colors.white, fontSize: 12),
                        ))
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _yLabel() {
    switch (type) {
      case _ChartType.weight:
        return 'ওজন (কেজি)';
      case _ChartType.height:
        return 'উচ্চতা (সেমি)';
      case _ChartType.muac:
        return 'MUAC (সেমি)';
    }
  }

  String _unit() {
    switch (type) {
      case _ChartType.weight:
        return 'কেজি';
      case _ChartType.height:
        return 'সেমি';
      case _ChartType.muac:
        return 'সেমি';
    }
  }
}

class _StatusBanner extends StatelessWidget {
  final List<AnthropometricMetric> metrics;
  final _ChartType type;
  final Child child;

  const _StatusBanner(
      {required this.metrics, required this.type, required this.child});

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    final sorted = [...metrics]
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    final last = sorted.first;
    final previous = sorted.length > 1 ? sorted[1] : null;

    String status = 'স্বাভাবিক';
    Color color = AppColors.primary;
    IconData icon = Icons.check_circle;

    double? currentVal;
    double? prevVal;

    if (type == _ChartType.weight) {
      currentVal = last.weightKg;
      prevVal = previous?.weightKg;
      // Simple logic: if weight < -2SD of median at that age
      final isBoy = child.gender?.toLowerCase() == 'male';
      final data = isBoy ? _whoWeightBoys : _whoWeightGirls;
      final age = (last.measuredAt.difference(child.dateOfBirth).inDays / 30.44).round().clamp(0, 24);
      final ref = data[age] ?? data.values.last;
      if (currentVal < ref[2]) {
        status = 'তীব্র ওজন স্বল্পতা (Severe)';
        color = Colors.red;
        icon = Icons.warning_rounded;
      } else if (currentVal < ref[1]) {
        status = 'ওজন স্বল্পতা (Underweight)';
        color = Colors.orange;
        icon = Icons.warning_amber_rounded;
      }
    } else if (type == _ChartType.height && last.heightCm != null) {
      currentVal = last.heightCm;
      prevVal = previous?.heightCm;
      final isBoy = child.gender?.toLowerCase() == 'male';
      final data = isBoy ? _whoHeightBoys : _whoHeightGirls;
      final age = (last.measuredAt.difference(child.dateOfBirth).inDays / 30.44).round().clamp(0, 24);
      final ref = data[age] ?? data.values.last;
      if (currentVal! < ref[2]) {
        status = 'তীব্র খর্বকায় (Severe Stunting)';
        color = Colors.red;
        icon = Icons.warning_rounded;
      } else if (currentVal < ref[1]) {
        status = 'খর্বকায় (Stunted)';
        color = Colors.orange;
        icon = Icons.warning_amber_rounded;
      }
    } else if (type == _ChartType.muac && last.muacCm != null) {
      currentVal = last.muacCm;
      prevVal = previous?.muacCm;
      if (currentVal! < 11.5) {
        status = 'তীব্র অপুষ্টি (SAM) — জরুরি সেবা নিন';
        color = Colors.red;
        icon = Icons.warning_rounded;
      } else if (currentVal < 12.5) {
        status = 'মাঝারি অপুষ্টি (MAM) — পুষ্টিকর খাবার বাড়ান';
        color = Colors.orange;
        icon = Icons.warning_amber_rounded;
      }
    }

    final diff = (currentVal != null && prevVal != null) ? currentVal - prevVal : null;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('বর্তমান অবস্থা',
                        style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                    Text(status,
                        style: TextStyle(
                            color: color,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${currentVal?.toStringAsFixed(1)} ${_unit(type)}',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  if (diff != null && diff != 0)
                    Row(
                      children: [
                        Icon(
                          diff > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 12,
                          color: diff > 0 ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${diff.abs().toStringAsFixed(1)} ${_unit(type)}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: diff > 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _unit(_ChartType type) {
    switch (type) {
      case _ChartType.weight:
        return 'কেজি';
      case _ChartType.height:
        return 'সেমি';
      case _ChartType.muac:
        return 'সেমি';
    }
  }
}

class _MetricsTable extends StatelessWidget {
  final List<AnthropometricMetric> metrics;
  final _ChartType type;

  const _MetricsTable({required this.metrics, required this.type});

  @override
  Widget build(BuildContext context) {
    final sorted = [...metrics]
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    final recent = sorted.take(5).toList();

    if (recent.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('সাম্প্রতিক পরিমাপ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          ...recent.map((m) => _Row(metric: m, type: type)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final AnthropometricMetric metric;
  final _ChartType type;

  const _Row({required this.metric, required this.type});

  @override
  Widget build(BuildContext context) {
    String val = '—';
    if (type == _ChartType.weight) {
      val = '${metric.weightKg.toStringAsFixed(1)} কেজি';
    } else if (type == _ChartType.height && metric.heightCm != null) {
      val = '${metric.heightCm!.toStringAsFixed(1)} সেমি';
    } else if (type == _ChartType.muac && metric.muacCm != null) {
      val = '${metric.muacCm!.toStringAsFixed(1)} সেমি';
    }

    final date = metric.measuredAt;
    final dateStr = DateFormat('dd MMM yyyy', 'bn').format(date);

    return ListTile(
      dense: true,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.calendar_today,
            size: 16, color: AppColors.primary),
      ),
      title: Text(dateStr, style: const TextStyle(fontSize: 14)),
      trailing: Text(val,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primaryDark)),
    );
  }
}
