import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class SsPillBadge extends StatelessWidget {
  const SsPillBadge({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.softBackground,
    this.textColor = AppColors.primaryText,
    this.fontSize = 10.5,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: AppTypography.pill(size: fontSize, color: textColor),
      ),
    );
  }
}

class SsFilterChip extends StatelessWidget {
  const SsFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.unselectedColor = AppColors.softBackground,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color unselectedColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryText : unselectedColor,
          borderRadius: BorderRadius.circular(30),
          border: unselectedColor == AppColors.cardBackground && !selected
              ? Border.all(color: AppColors.border)
              : null,
        ),
        child: Text(
          label,
          style: AppTypography.pill(
            size: 11,
            color: selected ? Colors.white : AppColors.primaryText,
          ),
        ),
      ),
    );
  }
}
