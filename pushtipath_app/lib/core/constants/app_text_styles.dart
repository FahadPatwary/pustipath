import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle _hs(double size, FontWeight weight, Color color) =>
      GoogleFonts.hindSiliguri(fontSize: size, fontWeight: weight, color: color);

  // ── Display ───────────────────────────────────────────────────────────────
  static TextStyle displayLg = _hs(28, FontWeight.w700, AppColors.textPrimary);
  static TextStyle displayMd = _hs(24, FontWeight.w700, AppColors.textPrimary);

  // ── Title / Headline ─────────────────────────────────────────────────────
  static TextStyle headline = _hs(22, FontWeight.w600, AppColors.textPrimary);
  static TextStyle titleMd = _hs(20, FontWeight.w600, AppColors.textPrimary);
  static TextStyle titleSm = _hs(17, FontWeight.w600, AppColors.textPrimary);
  static TextStyle title = _hs(18, FontWeight.w600, AppColors.textPrimary);

  // ── Body ──────────────────────────────────────────────────────────────────
  static TextStyle bodyLg = _hs(16, FontWeight.w400, AppColors.textSecondary);
  static TextStyle bodyMd = _hs(15, FontWeight.w400, AppColors.textSecondary);
  static TextStyle bodySm = _hs(13, FontWeight.w400, AppColors.textMuted);

  // ── Labels ────────────────────────────────────────────────────────────────
  static TextStyle labelLg = _hs(17, FontWeight.w700, Colors.white);
  static TextStyle labelMd = _hs(15, FontWeight.w600, AppColors.textPrimary);
  static TextStyle labelSm = _hs(12, FontWeight.w500, AppColors.textMuted);

  // ── Section caption (ALL CAPS) ─────────────────────────────────────────
  static TextStyle sectionCap = _hs(12, FontWeight.w700, AppColors.textMuted)
      .copyWith(letterSpacing: 1.2);

  // ── Risk labels ───────────────────────────────────────────────────────────
  static TextStyle riskLabel(String? status) =>
      labelSm.copyWith(color: AppColors.riskForeground(status));
}
