import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VoucherRedemptionScreen extends StatelessWidget {
  const VoucherRedemptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        title: Text(
          'ভাউচার ও সহায়তা',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'RUTF ভাউচার ৫০০ টাকা',
              style: GoogleFonts.hindSiliguri(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'পুষ্টিপথ ডিজিটাল স্বাস্থ্য সহায়তা',
              style: GoogleFonts.hindSiliguri(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            
            // QR Code Container
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFEC5B13).withValues(alpha: 0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.network(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuA4qo3WlgW6JQ2KeWkLLOZcGl8fLaTCPR0nSb1nhUwwsIqt40f6yaDxPL3jaM37DmJtjDpDg_vjvmyf9Zgdt0oBx0ZnruHUPUfi1e-dvvMpn0sUSUiC8MXJgV1VJ8S9-p5TyQVlTngCT9RKhacALdV-EdrTE5S2cPtof9KhlSJbP2kKHBaKb8A6So6V1Pp8UVVxWRyGInqiTk42rtSOIwAeTaIqVCgEbFuR3vEtN8RTprhTHabXF8TAhbtkvjKmR-u9I0dMSCLud8ni',
                      height: 200,
                      width: 200,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : const SizedBox(
                              height: 200,
                              width: 200,
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                      errorBuilder: (_, __, ___) => const SizedBox(
                        height: 200,
                        width: 200,
                        child: Icon(Icons.qr_code_2, size: 80, color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'সঠিক পুষ্টির জন্য এই কিউআর কোডটি আপনার নিকটস্থ স্বাস্থ্য কেন্দ্রে স্ক্যান করুন',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFEC5B13).withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                children: [
                  _buildDetailRow('ভাউচার আইডি:', '#PP-8829-01X', const Color(0xFFEC5B13)),
                  const Divider(height: 24),
                  _buildDetailRow('মেয়াদ শেষ:', '৩০ ডিসেম্বর, ২০২৪', Colors.black87),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'পরিমাণ:',
                        style: GoogleFonts.hindSiliguri(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '৳ ৫০০.০০',
                        style: GoogleFonts.hindSiliguri(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Info Note
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEC5B13).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFEC5B13).withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info, color: Color(0xFFEC5B13)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'এই ভাউচারটি শুধুমাত্র অনুমোদিত RUTF বিতরণ কেন্দ্রে ব্যবহারযোগ্য। কোনো সমস্যার ক্ষেত্রে সরাসরি হেল্পলাইনে যোগাযোগ করুন।',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: Colors.grey.shade800,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Redeem Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'ভাউচার রিডিম করা হয়েছে!',
                      style: GoogleFonts.hindSiliguri(),
                    ),
                  ),
                ),
                icon: const Icon(Icons.check_circle, color: Colors.white),
                label: Text(
                  'রিডিম করুন',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E7E34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.hindSiliguri(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.hindSiliguri(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
