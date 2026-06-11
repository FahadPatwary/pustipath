import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';
import 'package:pushtipath_app/services/scan_service.dart';

class ChwVerificationScreen extends StatefulWidget {
  const ChwVerificationScreen({super.key});

  @override
  State<ChwVerificationScreen> createState() => _ChwVerificationScreenState();
}

class _ChwVerificationScreenState extends State<ChwVerificationScreen> {
  @override
  void initState() {
    super.initState();
    // In a real app, we'd fetch all red cases across all children
    // For this demo, we assume the service can fetch global alerts
  }

  @override
  Widget build(BuildContext context) {
    final scanService = context.watch<ScanService>();
    // Mocking global red cases for the portal
    final alerts = scanService.results.where((r) => r.predictedClass == RiskClass.red).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('চিকিৎসা যাচাইকরণ পোর্টাল'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      body: alerts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade200),
                  const SizedBox(height: 16),
                  const Text('কোনো জরুরি কেস নেই', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert = alerts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.red,
                      child: Icon(Icons.warning, color: Colors.white),
                    ),
                    title: Text('জরুরি সতর্কতা: ${alert.predictedClass.name.toUpperCase()}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('স্কোর: ${(alert.malnutritionRiskScore * 100).toStringAsFixed(1)}%'),
                        Text('তারিখ: ${alert.createdAt.day}/${alert.createdAt.month}/${alert.createdAt.year}'),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _showVerifyDialog(context, alert),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: const Text('যাচাই করুন', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showVerifyDialog(BuildContext context, AiAssessmentResult alert) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ক্লিনিকাল যাচাইকরণ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('আপনি কি এই AI ফলাফলটি সঠিক বলে মনে করেন?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'আপনার মন্তব্য (ঐচ্ছিক)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ScanService>().applyChwOverride(
                    childId: alert.childId,
                    assessmentId: alert.id,
                    overrideStatus: alert.predictedClass,
                    reason: reasonCtrl.text,
                  );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('সফলভাবে যাচাই করা হয়েছে')),
              );
            },
            child: const Text('নিশ্চিত করুন'),
          ),
        ],
      ),
    );
  }
}
