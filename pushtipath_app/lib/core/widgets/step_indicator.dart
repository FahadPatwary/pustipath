import 'package:flutter/material.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';

/// Horizontal step progress bar for multi-step flows (e.g. scan flow).
class StepIndicator extends StatelessWidget {
  final List<String> steps;
  final int currentStep; // 0-based index

  const StepIndicator({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Connector line
          final stepIndex = i ~/ 2;
          final done = stepIndex < currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: done ? AppColors.primary : AppColors.borderLight,
            ),
          );
        }
        // Step circle
        final stepIndex = i ~/ 2;
        final isDone = stepIndex < currentStep;
        final isActive = stepIndex == currentStep;
        return _StepDot(
          label: steps[stepIndex],
          number: stepIndex + 1,
          isDone: isDone,
          isActive: isActive,
        );
      }),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final int number;
  final bool isDone;
  final bool isActive;

  const _StepDot({
    required this.label,
    required this.number,
    required this.isDone,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = isDone
        ? AppColors.primary
        : isActive
            ? AppColors.primary
            : AppColors.borderLight;
    final Color fg = (isDone || isActive) ? Colors.white : AppColors.textMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: isActive
                ? Border.all(color: AppColors.primaryDark, width: 2)
                : null,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
