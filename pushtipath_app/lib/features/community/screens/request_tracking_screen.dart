import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';

class RequestTrackingScreen extends StatefulWidget {
  const RequestTrackingScreen({super.key});

  @override
  State<RequestTrackingScreen> createState() => _RequestTrackingScreenState();
}

class _RequestTrackingScreenState extends State<RequestTrackingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.85, end: 1.15).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          'সহায়তা ট্র্যাকিং',
          style: AppTextStyles.titleSm.copyWith(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.amber,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.smart_toy_outlined),
            tooltip: 'AI চ্যাট',
            onPressed: () => Navigator.pushNamed(context, '/ai_chatbot'),
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined),
            tooltip: 'কল করুন',
            onPressed: () => _showCallDialog(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map placeholder (top portion)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 260,
            child: _MapPlaceholder(pulseAnim: _pulseAnim),
          ),

          // Bottom status sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: _StatusPanel(context: context),
          ),
        ],
      ),
    );
  }

  void _showCallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('সহায়তাকারীকে কল করুন',
            style: AppTextStyles.titleSm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary50,
              child: Icon(Icons.person, color: AppColors.primary, size: 30),
            ),
            const SizedBox(height: 12),
            Text('মোঃ আব্দুর রহমান',
                style: AppTextStyles.titleSm),
            Text('প্রশিক্ষিত স্বাস্থ্যকর্মী',
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context)!.no,
                style:
                    AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('কল শুরু হচ্ছে...'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            icon: const Icon(Icons.call, color: Colors.white, size: 16),
            label: const Text('কল করুন',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Map Placeholder ──────────────────────────────────────────────────────────

class _MapPlaceholder extends StatelessWidget {
  final Animation<double> pulseAnim;
  const _MapPlaceholder({required this.pulseAnim});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8F0E8),
      child: CustomPaint(
        painter: _MapGridPainter(),
        child: Stack(
          children: [
            // Your location marker (bottom-left area)
            Positioned(
              bottom: 80,
              left: MediaQuery.of(context).size.width * 0.35,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4)
                      ],
                    ),
                    child: Text('আপনার অবস্থান',
                        style: AppTextStyles.bodySm
                            .copyWith(fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 4),
                  const CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.home, color: Colors.white, size: 14),
                  ),
                ],
              ),
            ),

            // Helper marker (animated pulse)
            Positioned(
              top: 100,
              left: MediaQuery.of(context).size.width * 0.55,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.amber.withValues(alpha: 0.4),
                            blurRadius: 6)
                      ],
                    ),
                    child: Text('সহায়তাকারী',
                        style: AppTextStyles.bodySm
                            .copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 4),
                  ScaleTransition(
                    scale: pulseAnim,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.amber,
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.amber.withValues(alpha: 0.5),
                              blurRadius: 12,
                              spreadRadius: 4)
                        ],
                      ),
                      child: const Icon(Icons.directions_bike,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // Route line indication
            Positioned.fill(
              child: CustomPaint(painter: _RoutePainter()),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD0DDD0)
      ..strokeWidth = 0.8;

    // Horizontal streets
    for (int i = 1; i < 8; i++) {
      final y = size.height * i / 8;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Vertical streets
    for (int i = 1; i < 6; i++) {
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // "Main road" — wider green lines
    final roadPaint = Paint()
      ..color = const Color(0xFFB8CBB8)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, size.height * 0.5),
        Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(Offset(size.width * 0.4, 0),
        Offset(size.width * 0.4, size.height), roadPaint);

    // Block fills
    final blockPaint = Paint()..color = const Color(0xFFD8E8D8);
    final blocks = [
      Rect.fromLTWH(size.width * 0.1, size.height * 0.1,
          size.width * 0.2, size.height * 0.2),
      Rect.fromLTWH(size.width * 0.6, size.height * 0.15,
          size.width * 0.25, size.height * 0.25),
      Rect.fromLTWH(size.width * 0.1, size.height * 0.6,
          size.width * 0.25, size.height * 0.2),
    ];
    for (final b in blocks) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(b, const Radius.circular(4)), blockPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.amber.withValues(alpha: 0.6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    // Helper pos → your pos (approximate screen coords)
    path.moveTo(size.width * 0.6, size.height * 0.3);
    path.cubicTo(
      size.width * 0.55, size.height * 0.5,
      size.width * 0.5, size.height * 0.55,
      size.width * 0.38, size.height * 0.72,
    );
    canvas.drawPath(path, paint);

    // Dashed overlay
    final dashPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, dashPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Status Panel ─────────────────────────────────────────────────────────────

class _StatusPanel extends StatelessWidget {
  final BuildContext context;
  const _StatusPanel({required this.context});

  @override
  Widget build(BuildContext outerContext) {
    return Container(
      height: 280,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
              color: Color(0x14000000),
              blurRadius: 20,
              offset: Offset(0, -5)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ETA row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('সাহায্যকারী আসছেন',
                      style: AppTextStyles.titleSm),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.schedule,
                          color: AppColors.amber, size: 15),
                      const SizedBox(width: 4),
                      Text('প্রায় ১২ মিনিটের মধ্যে পৌঁছাবেন',
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.amber)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('১২',
                        style: AppTextStyles.displayLg.copyWith(
                            color: AppColors.amber, fontSize: 22)),
                    Text('মিনিট',
                        style: AppTextStyles.labelSm
                            .copyWith(color: AppColors.amber)),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Helper profile row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                // Avatar — initials-based (no random network image)
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary50,
                  child: Text('আব',
                      style: AppTextStyles.titleSm
                          .copyWith(color: AppColors.primary)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('মোঃ আব্দুর রহমান',
                          style: AppTextStyles.titleSm.copyWith(fontSize: 15)),
                      const SizedBox(height: 2),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < 4 ? Icons.star : Icons.star_half,
                            color: AppColors.amber,
                            size: 14,
                          ),
                        )
                          ..add(const SizedBox(width: 4))
                          ..add(Text('(৪৮২)',
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.textMuted))),
                      ),
                      Text('প্রশিক্ষিত স্বাস্থ্যকর্মী',
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmCancel(outerContext),
                  icon: const Icon(Icons.close,
                      color: AppColors.textPrimary, size: 18),
                  label: Text('বাতিল করুন',
                      style: AppTextStyles.labelMd
                          .copyWith(color: AppColors.textPrimary)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.borderLight),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(outerContext, '/ai_chatbot'),
                  icon: const Icon(Icons.smart_toy_outlined,
                      color: Colors.white, size: 18),
                  label: Text('AI চ্যাট',
                      style: AppTextStyles.labelMd
                          .copyWith(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmCancel(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title:
            Text('অনুরোধ বাতিল করুন', style: AppTextStyles.titleSm),
        content: Text(
          'সহায়তার অনুরোধ বাতিল করতে চান?',
          style: AppTextStyles.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('না',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.riskRed,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              Navigator.pop(ctx);
            },
            child: const Text('হ্যাঁ, বাতিল করুন',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
