import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ImpactAboutScreen extends StatefulWidget {
  const ImpactAboutScreen({super.key});

  @override
  State<ImpactAboutScreen> createState() => _ImpactAboutScreenState();
}

class _ImpactAboutScreenState extends State<ImpactAboutScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> get impactStats => [
    {
      'title': 'শিশুদের সাহায্য করা হয়েছে',
      'value': '১২,৫৪৮',
      'icon': Icons.child_care,
      'color': Colors.blue,
      'growth': '+১৫%',
    },
    {
      'title': 'পরিবার উপকৃত হয়েছে',
      'value': '৮,৭৬২',
      'icon': Icons.family_restroom,
      'color': Colors.green,
      'growth': '+২২%',
    },
    {
      'title': 'স্বেচ্ছাসেবক সক্রিয়',
      'value': '২,৩৪৫',
      'icon': Icons.people,
      'color': Colors.orange,
      'growth': '+৮%',
    },
    {
      'title': 'এলাকা কভার করা হয়েছে',
      'value': '৪৫৬',
      'icon': Icons.location_city,
      'color': Colors.purple,
      'growth': '+১২%',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F6),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.impactAbout,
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF00A651),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF00A651),
          tabs: [
            Tab(
              child: Text(
                AppLocalizations.of(context)!.ourImpact,
                style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w600),
              ),
            ),
            Tab(
              child: Text(
                'পরিচিতি',
                style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildImpactTab(),
          _buildAboutTab(),
        ],
      ),
    );
  }
  Widget _buildImpactTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Section
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00A651), Color(0xFF00C853)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'একসাথে আমরা পরিবর্তন আনছি',
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'পুষ্টিপথ অ্যাপের মাধ্যমে আমরা হাজারো শিশুর জীবনে ইতিবাচক প্রভাব ফেলেছি',
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Impact Statistics
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: impactStats.length,
            itemBuilder: (context, index) {
              final stat = impactStats[index];
              return _buildStatCard(stat);
            },
          ),

          // Timeline
          Container(
            margin: const EdgeInsets.all(16),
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
                  'আমাদের যাত্রা',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTimelineItem(
                  '২০২৪',
                  'পুষ্টিপথ অ্যাপ চালু',
                  'প্রথম ১০০ জন স্বেচ্ছাসেবক নিয়ে যাত্রা শুরু',
                  true,
                ),
                _buildTimelineItem(
                  '২০২৪',
                  '১০,০০০ শিশু',
                  'প্রথম ১০,০০০ শিশুর স্বাস্থ্য পরীক্ষা সম্পন্ন',
                  true,
                ),
                _buildTimelineItem(
                  '২০২৪',
                  'জাতীয় স্বীকৃতি',
                  'সরকারি স্বীকৃতি ও পুরস্কার প্রাপ্তি',
                  false,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // App Info
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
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
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00A651).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.health_and_safety,
                    color: Color(0xFF00A651),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.pushtipath,
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF00A651),
                  ),
                ),
                Text(
                  'সংস্করণ ১.০.০',
                  style: GoogleFonts.hindSiliguri(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'পুষ্টিপথ একটি ডিজিটাল স্বাস্থ্য প্ল্যাটফর্ম যা শিশুদের অপুষ্টি প্রতিরোধ ও চিকিৎসায় সহায়তা করে। আমাদের লক্ষ্য প্রতিটি শিশুর সুস্বাস্থ্য নিশ্চিত করা।',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Features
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
                  'মূল বৈশিষ্ট্য',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  Icons.camera_alt,
                  'AI স্ক্যানিং',
                  'কৃত্রিম বুদ্ধিমত্তা দিয়ে শিশুর পুষ্টি অবস্থা নির্ণয়',
                ),
                _buildFeatureItem(
                  Icons.people,
                  'কমিউনিটি সাপোর্ট',
                  'স্থানীয় স্বেচ্ছাসেবক ও স্বাস্থ্যকর্মীদের সহায়তা',
                ),
                _buildFeatureItem(
                  Icons.track_changes,
                  'অগ্রগতি ট্র্যাকিং',
                  'শিশুর স্বাস্থ্য উন্নতির নিয়মিত পর্যবেক্ষণ',
                ),
                _buildFeatureItem(
                  Icons.school,
                  'শিক্ষামূলক কন্টেন্ট',
                  'পুষ্টি ও স্বাস্থ্য বিষয়ক তথ্য ও পরামর্শ',
                ),
              ],
            ),
          ),

          // Team
          Container(
            margin: const EdgeInsets.all(16),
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
                  'আমাদের টিম',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'পুষ্টিপথ তৈরি করেছে একদল অভিজ্ঞ ডেভেলপার, স্বাস্থ্য বিশেষজ্ঞ এবং সামাজিক কর্মী। আমরা প্রযুক্তির মাধ্যমে স্বাস্থ্যসেবায় ইতিবাচক পরিবর্তন আনতে প্রতিশ্রুতিবদ্ধ।',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // Contact & Legal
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
                  'যোগাযোগ ও আইনি তথ্য',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildContactItem(AppLocalizations.of(context)!.email, 'support@pushtipath.com'),
                _buildContactItem('ওয়েবসাইট', 'www.pushtipath.com'),
                _buildContactItem(AppLocalizations.of(context)!.address, 'ঢাকা, বাংলাদেশ'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => _showPrivacyPolicy(),
                        child: Text(
                          AppLocalizations.of(context)!.privacyPolicy,
                          style: GoogleFonts.hindSiliguri(
                            color: const Color(0xFF00A651),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () => _showTermsOfService(),
                        child: Text(
                          'ব্যবহারের শর্তাবলী',
                          style: GoogleFonts.hindSiliguri(
                            color: const Color(0xFF00A651),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
  Widget _buildStatCard(Map<String, dynamic> stat) {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: stat['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              stat['icon'],
              color: stat['color'],
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            stat['value'],
            style: GoogleFonts.hindSiliguri(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: stat['color'],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat['title'],
            style: GoogleFonts.hindSiliguri(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              stat['growth'],
              style: GoogleFonts.hindSiliguri(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String year, String title, String description, bool isCompleted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isCompleted ? const Color(0xFF00A651) : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
            ),
            if (year != '২০২৪' || title != 'জাতীয় স্বীকৃতি')
              Container(
                width: 2,
                height: 40,
                color: Colors.grey.shade200,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                year,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                description,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF00A651).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF00A651),
              size: 20,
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
                    fontSize: 14,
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
    );
  }

  Widget _buildContactItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: GoogleFonts.hindSiliguri(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.hindSiliguri(),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.privacyPolicy,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            'আমরা আপনার গোপনীয়তাকে সম্মান করি এবং আপনার ব্যক্তিগত তথ্য সুরক্ষিত রাখতে প্রতিশ্রুতিবদ্ধ। আমাদের অ্যাপ শুধুমাত্র প্রয়োজনীয় তথ্য সংগ্রহ করে এবং তা তৃতীয় পক্ষের সাথে শেয়ার করে না।',
            style: GoogleFonts.hindSiliguri(),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              'বুঝেছি',
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'ব্যবহারের শর্তাবলী',
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            'পুষ্টিপথ অ্যাপ ব্যবহার করে আপনি আমাদের শর্তাবলী মেনে নিতে সম্মত হচ্ছেন। অ্যাপটি শুধুমাত্র তথ্যগত উদ্দেশ্যে এবং পেশাদার চিকিৎসা পরামর্শের বিকল্প নয়।',
            style: GoogleFonts.hindSiliguri(),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              'বুঝেছি',
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}