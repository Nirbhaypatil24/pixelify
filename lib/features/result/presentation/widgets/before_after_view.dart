import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

/// Side-by-side or toggle view comparing the original photo to the pixel art.
class BeforeAfterView extends StatefulWidget {
  final String originalPath;
  final Uint8List pixelBytes;

  const BeforeAfterView({
    super.key,
    required this.originalPath,
    required this.pixelBytes,
  });

  @override
  State<BeforeAfterView> createState() => _BeforeAfterViewState();
}

class _BeforeAfterViewState extends State<BeforeAfterView> {
  bool _showPixel = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Toggle chips
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ToggleChip(
              label: AppStrings.original,
              isSelected: !_showPixel,
              onTap: () => setState(() => _showPixel = false),
            ),
            const SizedBox(width: 8),
            _ToggleChip(
              label: AppStrings.pixelArt,
              isSelected: _showPixel,
              onTap: () => setState(() => _showPixel = true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Image display
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _showPixel
              ? _PixelImage(key: const ValueKey('pixel'), bytes: widget.pixelBytes)
              : _OriginalImage(
                  key: const ValueKey('original'),
                  path: widget.originalPath,
                ),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:
                isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _PixelImage extends StatelessWidget {
  final Uint8List bytes;
  const _PixelImage({super.key, required this.bytes});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.memory(
        bytes,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none, // keep pixel art sharp (no AA)
        width: double.infinity,
      ),
    );
  }
}

class _OriginalImage extends StatelessWidget {
  final String path;
  const _OriginalImage({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.file(
        File(path),
        fit: BoxFit.contain,
        width: double.infinity,
      ),
    );
  }
}
