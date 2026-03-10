import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

/// A row of segmented buttons that let the user choose the pixel block size.
///
/// Available sizes: 8, 16, 32.
class PixelSizeSelector extends StatelessWidget {
  final int selectedSize;
  final ValueChanged<int> onSizeChanged;

  const PixelSizeSelector({
    super.key,
    required this.selectedSize,
    required this.onSizeChanged,
  });

  static const List<int> _sizes = [8, 16, 32];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.pixelSize,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 1,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _sizes
              .map(
                (size) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _SizeChip(
                    label: '${size}px',
                    isSelected: selectedSize == size,
                    onTap: () => onSizeChanged(size),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _SizeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SizeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.overlayDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: 13,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
