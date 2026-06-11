import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyHelpScreen extends StatefulWidget {
  const EmergencyHelpScreen({super.key});

  @override
  State<EmergencyHelpScreen> createState() => _EmergencyHelpScreenState();
}

class _EmergencyHelpScreenState extends State<EmergencyHelpScreen> {
  List<Map<String, dynamic>> get emergencyContacts => [
    {
      'title': 'জাতীয় জরুরি সেবা',
      'number': '৯৯৯',
      'description': 'যেকোনো জরুরি অবস্থার জন্য',
      'icon': Icons.local_hospital,
      'color': Colors.red,
      'available': '২৪/৭',
    },
    {
      'title': 'শিশু হেল্পলাইন',
      'number': '১০৯৮',
      'description': 'শিশু সুরক্ষা ও সহায়তা',
      'icon': Icons.child_care,
      'color': Colors.blue,
      'available': '২৪/৭',
    },
    {
      'title': 'স্বাস্থ্য হেল্পলাইন',
      'number': '১৬২৬৩',
      'description': 'স্বাস্থ্য পরামর্শ ও তথ্য',
      'icon': Icons.medical_services,
      'color': Colors.green,
      'available': '২৪/৭',
    },
    {
      'title': 'পুষ্টি হটলাইন',
      'number': '০১৭০০০০০০০০',
      'description': 'পুষ্টি বিশেষজ্ঞের পরামর্শ',
      'icon': Icons.restaurant,
      'color': Colors.orange,
      'available': '৯ সকাল - ৫ বিকাল',
    },
  ];

  List<Map<String, dynamic>> get quickActions => [
    {
      'title': AppLocalizations.of(context)!.nearestHospital,
      'subtitle': 'আশেপাশের হাসপাতাল খুঁজুন',
      'icon': Icons.local_hospital,
      'color': Colors.red,
      'action': 'hospital',
    },
    {
      'title': 'স্বেচ্ছাসেবক খুঁজুন',
      'subtitle': 'এলাকার স্বেচ্ছাসেবকদের সাথে যোগাযোগ',
      'icon': Icons.people,
      'color': Colors.blue,
      'action': 'volunteer',
    },
    {
      'title': 'জরুরি পরিবহন',
      'subtitle': 'অ্যাম্বুলেন্স বা পরিবহন সেবা',
      'icon': Icons.local_taxi,
      'color': Colors.green,
      'action': 'transport',
    },
    {
      'title': AppLocalizations.of(context)!.firstAid,
      'subtitle': 'জরুরি প্রাথমিক চিকিৎসার গাইড',
      'icon': Icons.healing,
      'color': Colors.purple,
      'action': 'first_aid',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F6),
      appBar: AppBar(
        title: Text(
          'জরুরি সাহায্য',
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00A651)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Emergency Alert
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red.shade600, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'জরুরি অবস্থায়',
                          style: GoogleFonts.hindSiliguri(
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        Text(
                          'তাৎক্ষণিক সাহায্যের জন্য ৯৯৯ নম্বরে কল করুন',
                          style: GoogleFonts.hindSiliguri(
                            color: Colors.red.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _makePhoneCall('999'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      '৯৯৯',
                      style: GoogleFonts.hindSiliguri(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Emergency Contacts
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.emergencyContacts,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...emergencyContacts.map((contact) => _buildContactCard(contact)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Quick Actions
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'দ্রুত সাহায্য',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: quickActions.length,
                    itemBuilder: (context, index) {
                      final action = quickActions[index];
                      return _buildQuickActionCard(action);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Safety Tips
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'নিরাপত্তা টিপস',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSafetyTip(
                    Icons.phone,
                    'জরুরি নম্বর মনে রাখুন',
                    '৯৯৯, ১০৯৮, ১৬২৬৩ নম্বরগুলো মনে রাখুন',
                  ),
                  _buildSafetyTip(
                    Icons.location_on,
                    'অবস্থান শেয়ার করুন',
                    'জরুরি অবস্থায় আপনার অবস্থান পরিবারের সাথে শেয়ার করুন',
                  ),
                  _buildSafetyTip(
                    Icons.medical_services,
                    'প্রাথমিক চিকিৎসা শিখুন',
                    'মৌলিক প্রাথমিক চিকিৎসার নিয়ম জেনে রাখুন',
                  ),
                  _buildSafetyTip(
                    Icons.contact_emergency,
                    'জরুরি যোগাযোগ তালিকা',
                    'পরিবার ও বন্ধুদের নম্বর সহজলভ্য রাখুন',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  Widget _buildContactCard(Map<String, dynamic> contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: contact['color'].withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: contact['color'].withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: contact['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              contact['icon'],
              color: contact['color'],
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact['title'],
                  style: GoogleFonts.hindSiliguri(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  contact['description'],
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'উপলব্ধ: ${contact['available']}',
                  style: GoogleFonts.hindSiliguri(
                    color: contact['color'],
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _makePhoneCall(contact['number']),
            style: ElevatedButton.styleFrom(
              backgroundColor: contact['color'],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: Text(
              contact['number'],
              style: GoogleFonts.hindSiliguri(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(Map<String, dynamic> action) {
    return GestureDetector(
      onTap: () => _handleQuickAction(action['action']),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: action['color'].withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: action['color'].withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: action['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                action['icon'],
                color: action['color'],
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              action['title'],
              style: GoogleFonts.hindSiliguri(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              action['subtitle'],
              style: GoogleFonts.hindSiliguri(
                color: Colors.grey.shade600,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyTip(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF00A651).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF00A651),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.hindSiliguri(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'ফোন কল করা যাচ্ছে না: $phoneNumber',
                style: GoogleFonts.hindSiliguri(),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ত্রুটি: $phoneNumber নম্বরে কল করা যাচ্ছে না',
              style: GoogleFonts.hindSiliguri(),
            ),
          ),
        );
      }
    }
  }

  void _handleQuickAction(String action) {
    switch (action) {
      case 'hospital':
        _showNearbyHospitals();
        break;
      case 'volunteer':
        _showNearbyVolunteers();
        break;
      case 'transport':
        _showTransportOptions();
        break;
      case 'first_aid':
        _showFirstAidGuide();
        break;
    }
  }

  void _showNearbyHospitals() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.nearestHospital,
              style: GoogleFonts.hindSiliguri(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _buildHospitalItem('ঢাকা মেডিকেল কলেজ হাসপাতাল', '২.৫ কিমি', '০২-৮৬২৬৮১২'),
                  _buildHospitalItem('বঙ্গবন্ধু শেখ মুজিব মেডিকেল বিশ্ববিদ্যালয়', '৩.২ কিমি', '০২-৯৬৬৬৭৭১'),
                  _buildHospitalItem('স্যার সলিমুল্লাহ মেডিকেল কলেজ', '১.৮ কিমি', '০২-৭৩১৯৪৯৮'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNearbyVolunteers() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'নিকটতম স্বেচ্ছাসেবক',
              style: GoogleFonts.hindSiliguri(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _buildVolunteerItem('রহিমা খাতুন', 'স্বাস্থ্যকর্মী', '০১৭১২৩৪৫৬৭৮', true),
                  _buildVolunteerItem('করিম উদ্দিন', 'কমিউনিটি লিডার', '০১৮১২৩৪৫৬৭৮', false),
                  _buildVolunteerItem('ফাতেমা বেগম', 'পুষ্টি বিশেষজ্ঞ', '০১৯১২৩৪৫৬৭৮', true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTransportOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'জরুরি পরিবহন',
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.local_hospital, color: Colors.red),
              title: Text('অ্যাম্বুলেন্স', style: GoogleFonts.hindSiliguri()),
              subtitle: Text('৯৯৯', style: GoogleFonts.hindSiliguri()),
              onTap: () {
                Navigator.pop(context);
                _makePhoneCall('999');
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_taxi, color: Colors.green),
              title: Text('উবার/পাঠাও', style: GoogleFonts.hindSiliguri()),
              subtitle: Text('রাইড শেয়ার সেবা', style: GoogleFonts.hindSiliguri()),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'রাইড শেয়ার অ্যাপ খোলা হচ্ছে...',
                      style: GoogleFonts.hindSiliguri(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.hindSiliguri(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  void _showFirstAidGuide() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FirstAidGuideScreen(),
      ),
    );
  }

  Widget _buildHospitalItem(String name, String distance, String phone) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_hospital, color: Colors.red, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.hindSiliguri(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'দূরত্ব: $distance',
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _makePhoneCall(phone),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            child: Text(
              'কল',
              style: GoogleFonts.hindSiliguri(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVolunteerItem(String name, String role, String phone, bool isOnline) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isOnline 
                  ? const Color(0xFF00A651).withOpacity(0.1)
                  : Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              color: isOnline ? const Color(0xFF00A651) : Colors.grey.shade600,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.hindSiliguri(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isOnline)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                Text(
                  role,
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _makePhoneCall(phone),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            child: Text(
              'কল',
              style: GoogleFonts.hindSiliguri(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// First Aid Guide Screen
class FirstAidGuideScreen extends StatelessWidget {
  const FirstAidGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F6),
      appBar: AppBar(
        title: Text(
          'প্রাথমিক চিকিৎসা গাইড',
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00A651)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFirstAidItem(
              'শ্বাসকষ্ট',
              'শিশুর শ্বাসকষ্ট হলে তাৎক্ষণিক করণীয়',
              Icons.air,
              Colors.red,
              [
                'শিশুকে সোজা করে বসান',
                'আঁটসাঁট কাপড় ঢিলা করুন',
                'তাজা বাতাসের ব্যবস্থা করুন',
                'তাৎক্ষণিক ডাক্তারের কাছে নিয়ে যান',
              ],
            ),
            _buildFirstAidItem(
              'জ্বর',
              'উচ্চ জ্বরের ক্ষেত্রে প্রাথমিক চিকিৎসা',
              Icons.thermostat,
              Colors.orange,
              [
                'শিশুর কপালে ঠান্ডা পানির কাপড় দিন',
                'হালকা কাপড় পরান',
                'প্রচুর পানি খাওয়ান',
                'প্যারাসিটামল দিন (ডাক্তারের পরামর্শ অনুযায়ী)',
              ],
            ),
            _buildFirstAidItem(
              'ডায়রিয়া',
              'ডায়রিয়ার ক্ষেত্রে জরুরি ব্যবস্থা',
              Icons.water_drop,
              Colors.blue,
              [
                'খাবার স্যালাইন খাওয়ান',
                'প্রচুর তরল খাবার দিন',
                'পরিষ্কার-পরিচ্ছন্নতা বজায় রাখুন',
                'ডাক্তারের পরামর্শ নিন',
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirstAidItem(
    String title,
    String description,
    IconData icon,
    Color color,
    List<String> steps,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.hindSiliguri(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      description,
                      style: GoogleFonts.hindSiliguri(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'করণীয়:',
            style: GoogleFonts.hindSiliguri(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ...steps.asMap().entries.map((entry) {
            int index = entry.key;
            String step = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.hindSiliguri(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: GoogleFonts.hindSiliguri(fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}