import 'package:flutter/material.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String selectedRole = 'guardian';
  int selectedChildCount = 1;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: Colors.green.shade100,
              child: IconButton(
                icon: const Icon(Icons.volume_up, color: Color(0xFF2D6A4F)),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.comingSoon))),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.profileSetup, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              Text(l.continueButton, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 40),
              Text(l.profile.toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              _buildRoleCard('guardian', l.female, l.recommendation, Icons.favorite, Colors.green),
              const SizedBox(height: 16),
              _buildRoleCard('worker', l.healthScreening, l.followUp, Icons.work_outline, Colors.blue),
              const SizedBox(height: 48),
              Text(l.firstName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: l.firstName,
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true, fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200, width: 2)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00A651), width: 2)),
                ),
              ),
              const SizedBox(height: 24),
              Opacity(
                opacity: selectedRole == 'worker' ? 0.3 : 1.0,
                child: AbsorbPointer(
                  absorbing: selectedRole == 'worker',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.childAge, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(5, (index) {
                          int count = index + 1;
                          bool isSelected = selectedChildCount == count;
                          return GestureDetector(
                            onTap: () => setState(() => selectedChildCount = count),
                            child: Container(
                              width: 50, height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.green.shade50 : Colors.white,
                                border: Border.all(color: isSelected ? const Color(0xFF00A651) : Colors.grey.shade200, width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isSelected ? const Color(0xFF00A651) : Colors.grey.shade600)),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
      bottomSheet: Container(
        color: const Color(0xFFFCFBF7),
        padding: const EdgeInsets.all(24.0),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/add_child'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l.continueButton, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(String roleValue, String title, String subtitle, IconData icon, Color color) {
    bool isSelected = selectedRole == roleValue;
    return GestureDetector(
      onTap: () => setState(() => selectedRole = roleValue),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF00A651) : Colors.grey.shade100, width: 2),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF00A651).withOpacity(0.1), blurRadius: 10)] : [],
        ),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: color, size: 32)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            ])),
            if (isSelected)
              Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Color(0xFF00A651), shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 16)),
          ],
        ),
      ),
    );
  }
}
