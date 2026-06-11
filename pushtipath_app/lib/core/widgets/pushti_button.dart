import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';

enum PushtiButtonVariant { primary, outlined, danger, ghost }

/// Consistent full-width button with primary / outlined / danger / ghost styles.
class PushtiButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final PushtiButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final double? width;

  const PushtiButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PushtiButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, side) = _colors();
    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fg,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: fg, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          );

    final style = ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: variant == PushtiButtonVariant.primary ? 2 : 0,
      shadowColor: variant == PushtiButtonVariant.primary
          ? AppColors.primary.withValues(alpha: 0.3)
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: side,
      ),
      minimumSize: Size(width ?? double.infinity, 48),
    );

    return ElevatedButton(
      style: style,
      onPressed: loading ? null : onPressed,
      child: content,
    );
  }

  (Color, Color, BorderSide) _colors() {
    switch (variant) {
      case PushtiButtonVariant.primary:
        return (AppColors.primary, Colors.white, BorderSide.none);
      case PushtiButtonVariant.outlined:
        return (
          Colors.transparent,
          AppColors.primary,
          const BorderSide(color: AppColors.primary, width: 1.5),
        );
      case PushtiButtonVariant.danger:
        return (AppColors.riskRed, Colors.white, BorderSide.none);
      case PushtiButtonVariant.ghost:
        return (
          Colors.transparent,
          AppColors.textSecondary,
          BorderSide.none,
        );
    }
  }
}
