import 'package:flutter/material.dart';

class ReferralLetterScreen extends StatefulWidget {
  const ReferralLetterScreen({super.key});

  @override
  State<ReferralLetterScreen> createState() => _ReferralLetterScreenState();
}

class _ReferralLetterScreenState extends State<ReferralLetterScreen> {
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

  String _formatDate(DateTime dt) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${dt.day} ${months[dt.month - 1]}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final childName = _args['child_name'] as String? ?? 'Child';
    final result = _args['result'] as String? ?? 'severe';
    final confidence = (_args['confidence'] as double?) ?? 0.90;
    final today = _formatDate(DateTime.now());

    final (riskLabel, riskColor, riskBn) = switch (result) {
      'moderate' => (
          'Moderate Malnutrition Risk',
          Colors.orange,
          'মাঝারি অপুষ্টিগত ঝুঁকি পরিলক্ষিত হয়েছে।',
        ),
      _ => (
          'Severe Malnutrition Risk',
          Colors.red,
          'তীব্র অপুষ্টিগত ঝুঁকি (Severe Risk) পরিলক্ষিত হয়েছে।',
        ),
    };

    final adviceBn = switch (result) {
      'moderate' =>
        'শিশুটিকে দুই সপ্তাহের মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে পর্যবেক্ষণের জন্য নিয়ে যাওয়ার অনুরোধ করা হলো। নিয়মিত পুষ্টিকর খাবার এবং ওজন পর্যবেক্ষণ নিশ্চিত করুন।',
      _ =>
        'রোগীকে অনতিবিলম্বে উপজেলা স্বাস্থ্য কমপ্লেক্স বা নিকটস্থ হাসপাতালে প্রেরণ করার জন্য অনুরোধ করা হলো।',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        title: const Text(
          'রেফারেল লেটার',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.blue),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ডাউনলোড হচ্ছে...')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          'PushtiPath — AI Nutrition Assessment',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'রেফারেল রিপোর্ট',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Child details
                  _row('নাম:', childName),
                  const SizedBox(height: 8),
                  _row('তারিখ:', today),
                  const SizedBox(height: 8),
                  _row(
                    'AI আত্মবিশ্বাস:',
                    '${(confidence * 100).toStringAsFixed(1)}%',
                  ),

                  const Divider(height: 48),

                  // Risk status
                  Text(
                    'পুষ্টিগত অবস্থা',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: riskColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: riskColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      riskLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: riskColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    riskBn,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'পরামর্শ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    adviceBn,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 48),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'স্বাক্ষর\nPushtiPath AI System',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home_mother',
                  (route) => false,
                ),
                icon: const Icon(Icons.home, color: Colors.white),
                label: const Text(
                  'হোমে ফিরে যান',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}
