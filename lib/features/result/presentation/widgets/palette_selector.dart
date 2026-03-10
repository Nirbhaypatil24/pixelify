import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/pixel_palettes.dart';

/// Horizontal scroll of palette chips allowing the user to switch retro palettes.
class PaletteSelector extends StatelessWidget {
  final String? selectedPalette;
  final ValueChanged<String?> onPaletteSelected;

  const PaletteSelector({
    super.key,
    required this.selectedPalette,
    required this.onPaletteSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palettes = PixelPalettes.all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            AppStrings.palette,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                ),
          ),
        ),
        SizedBox(
          height: 68,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // "None" chip
              _PaletteChip(
                name: 'None',
                colors: const [Colors.white, Colors.grey],
                isSelected: selectedPalette == null,
                onTap: () => onPaletteSelected(null),
              ),
              const SizedBox(width: 8),
              ...palettes.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _PaletteChip(
                    name: e.key,
                    colors: e.value.take(6).toList(),
                    isSelected: selectedPalette == e.key,
                    onTap: () => onPaletteSelected(e.key),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaletteChip extends StatelessWidget {
  final String name;
  final List<Color> colors;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaletteChip({
    required this.name,
    required this.colors,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Mini colour swatches
            Row(
              mainAxisSize: MainAxisSize.min,
              children: colors
                  .take(6)
                  .map(
                    (c) => Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(right: 2),
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: TextStyle(
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 11,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
