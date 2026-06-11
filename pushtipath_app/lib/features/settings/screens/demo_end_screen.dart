import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pushtipath_app/services/language_service.dart';

class DemoEndScreen extends StatelessWidget {
  const DemoEndScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        title: Text(
          languageService.isBangla ? AppLocalizations.of(context)!.demoEnd : 'Demo End',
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
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 100,
              color: const Color(0xFF00A651),
            ),
            const SizedBox(height: 32),
            Text(
              languageService.isBangla 
                ? 'ডেমো সম্পন্ন হয়েছে!' 
                : 'Demo Completed!',
              style: GoogleFonts.hindSiliguri(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              languageService.isBangla
                ? 'পুষ্টিপথ অ্যাপের সব ফিচার দেখার জন্য ধন্যবাদ।'
                : 'Thank you for exploring all features of PushtiPath app.',
              style: GoogleFonts.hindSiliguri(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            
            // Language Toggle Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Text(
                    languageService.isBangla 
                      ? 'ভাষা পরিবর্তন করুন' 
                      : 'Change Language',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: languageService.isBangla 
                            ? null 
                            : () => languageService.setBangla(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: languageService.isBangla 
                              ? const Color(0xFF00A651) 
                              : Colors.grey.shade200,
                            foregroundColor: languageService.isBangla 
                              ? Colors.white 
                              : Colors.black54,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.bangla,
                            style: GoogleFonts.hindSiliguri(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: !languageService.isBangla 
                            ? null 
                            : () => languageService.setEnglish(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: !languageService.isBangla 
                              ? const Color(0xFF00A651) 
                              : Colors.grey.shade200,
                            foregroundColor: !languageService.isBangla 
                              ? Colors.white 
                              : Colors.black54,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'English',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, 
                  '/language', 
                  (route) => false,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A651),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  languageService.isBangla 
                    ? 'পুনরায় শুরু করুন' 
                    : 'Restart Demo',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}