import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';

/// Color-coded risk status chip.
/// [status] accepts 'green'/'normal', 'yellow'/'moderate', 'red'/'severe'.
class RiskBadge extends StatelessWidget {
  final String status;
  final bool large;

  const RiskBadge({super.key, required this.status, this.large = false});

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = _resolve(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: large ? 8 : 6,
            height: large ? 8 : 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          SizedBox(width: large ? 6 : 4),
          Text(
            label,
            style: TextStyle(
              fontSize: large ? 13 : 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  static (String, Color, Color) _resolve(String s) {
    switch (s.toLowerCase()) {
      case 'red':
      case 'severe':
        return ('Severe', AppColors.riskRed, AppColors.riskRedBg);
      case 'yellow':
      case 'moderate':
        return ('Moderate', AppColors.riskYellow, AppColors.riskYellowBg);
      default:
        return ('Normal', AppColors.riskGreen, AppColors.riskGreenBg);
    }
  }
}
