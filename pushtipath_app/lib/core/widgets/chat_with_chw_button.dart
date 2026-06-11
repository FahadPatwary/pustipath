import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/firebase/firestore.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

/// Button shown on high/moderate risk result screens.
/// Looks up the mother's assigned CHW and opens the chat screen directly.
class ChatWithChwButton extends StatefulWidget {
  final Color color;
  final Color textColor;

  const ChatWithChwButton({
    super.key,
    required this.color,
    this.textColor = Colors.white,
  });

  @override
  State<ChatWithChwButton> createState() => _ChatWithChwButtonState();
}

class _ChatWithChwButtonState extends State<ChatWithChwButton> {
  bool _loading = false;

  Future<void> _openChat() async {
    if (_loading) return;
    setState(() => _loading = true);

    try {
      final userId = context.read<FirebaseAuthService>().currentUser?.id;
      if (userId == null) {
        _showSnack('লগইন করা নেই।');
        return;
      }

      final firestoreDb = db;

      // Find assigned CHW
      final assignSnap = await firestoreDb
          .collection('chw_assignments')
          .where('mother_id', isEqualTo: userId)
          .where('is_active', isEqualTo: true)
          .limit(1)
          .get();

      if (assignSnap.docs.isEmpty) {
        _showSnack('আপনার এলাকায় এখনো কোনো স্বাস্থ্যকর্মী নির্ধারিত হয়নি।');
        return;
      }

      final chwId = assignSnap.docs.first.data()['chw_id'] as String;
      final chwDoc = await firestoreDb.collection('users').doc(chwId).get();

      if (!chwDoc.exists) {
        _showSnack('স্বাস্থ্যকর্মীর তথ্য পাওয়া যায়নি।');
        return;
      }

      final data = chwDoc.data()!;
      final name = (data['fullName'] ?? data['full_name'] ?? 'স্বাস্থ্যকর্মী') as String;

      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/chat',
        arguments: {
          'receiverId': chwId,
          'name': name,
          'role': 'কমিউনিটি স্বাস্থ্যকর্মী',
          'avatar': Icons.medical_services,
          'isOnline': false,
          'color': widget.color,
        },
      );
    } catch (e) {
      _showSnack('কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: widget.color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _loading ? null : _openChat,
        icon: _loading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: widget.color),
              )
            : Icon(Icons.chat_bubble_outline_rounded,
                color: widget.color, size: 18),
        label: Text(
          'CHW-এর সাথে চ্যাট করুন',
          style: TextStyle(
            color: widget.color,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: widget.color.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
