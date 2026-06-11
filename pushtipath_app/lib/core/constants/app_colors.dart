import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Primary ───────────────────────────────────────────────────────────────
  static const primary = Color(0xFF00A651);
  static const primaryDark = Color(0xFF006B35);
  static const primaryLight = Color(0xFF2D6A4F);
  static const primary100 = Color(0xFFD1FAE5);
  static const primary50 = Color(0xFFF0FDF4);

  // ── Risk / Semantic ───────────────────────────────────────────────────────
  static const riskGreen = Color(0xFF16A34A);
  static const riskYellow = Color(0xFFD97706);
  static const riskRed = Color(0xFFDC2626);
  static const amber = Color(0xFFF59E0B);

  static const riskGreenBg = Color(0xFFF0FDF4);
  static const riskYellowBg = Color(0xFFFFFBEB);
  static const riskRedBg = Color(0xFFFEF2F2);

  // ── Neutral ───────────────────────────────────────────────────────────────
  static const bg = Color(0xFFF4F7F4);
  static const surface = Color(0xFFFCFBF7);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFFEFDF9);
  static const borderLight = Color(0xFFE4EBE4);
  static const gray50 = Color(0xFFF9FAFB);
  static const gray100 = Color(0xFFF3F4F6);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray300 = Color(0xFFD1D5DB);
  static const gray500 = Color(0xFF6B7280);
  static const gray700 = Color(0xFF374151);
  static const gray900 = Color(0xFF111827);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFF111D11);
  static const textSecondary = Color(0xFF4A6650);
  static const textMuted = Color(0xFF8FA58F);

  // ── Special surfaces ──────────────────────────────────────────────────────
  static const cameraBg = Color(0xFF000000);
  static const scannerOverlay = Color(0xFF0D3B2E);
  static const drawerHeader = Color(0xFF00A651);

  // ── Risk color helpers ────────────────────────────────────────────────────
  static Color riskForeground(String? status) => switch (status) {
        'yellow' => riskYellow,
        'red' => riskRed,
        _ => riskGreen,
      };

  static Color riskBackground(String? status) => switch (status) {
        'yellow' => riskYellowBg,
        'red' => riskRedBg,
        _ => riskGreenBg,
      };
}
