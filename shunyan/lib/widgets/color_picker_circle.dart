import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class ColorPickerCircle extends StatelessWidget {
  final int index;
  final bool isSelected;
  final ValueChanged<int> onTap;

  const ColorPickerCircle({
    super.key,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = index >= 0 && index < AppColors.macaronColors.length
        ? AppColors.macaronColors[index]
        : Colors.grey;

    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: isSelected ? AppColors.mossGreen : Colors.transparent,
            width: 3,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.mossGreen.withValues(alpha: 0.4),
                    blurRadius: 6,
                  )
                ]
              : null,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: AppColors.mossGreen, size: 22)
            : null,
      ),
    );
  }
}
