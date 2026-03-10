import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../processing/models/pixel_art_config.dart';
import '../../providers/result_provider.dart';
import '../widgets/action_buttons.dart';
import '../widgets/before_after_view.dart';
import '../widgets/palette_selector.dart';

/// Displays the pixel art result with before/after toggle, palette selector,
/// pixel size slider, and save/share actions.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.resultTitle),
        leading: BackButton(
          color: AppColors.textPrimary,
          onPressed: () {
            context.read<ResultProvider>().clear();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          // Grid overlay toggle
          Consumer<ResultProvider>(
            builder: (context, provider, _) => IconButton(
              icon: Icon(
                provider.config.showGrid
                    ? Icons.grid_on_rounded
                    : Icons.grid_off_rounded,
                color: AppColors.textPrimary,
              ),
              tooltip: 'Toggle pixel grid',
              onPressed: provider.isReady ? provider.toggleGrid : null,
            ),
          ),
        ],
      ),
      body: Consumer<ResultProvider>(
        builder: (context, provider, _) {
          if (provider.state == ResultState.idle) {
            return const Center(
              child: Text(
                'No result to display.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return Stack(
            children: [
              _buildScrollContent(context, provider),
              if (provider.isProcessing)
                const LoadingOverlay(message: AppStrings.processing),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScrollContent(BuildContext context, ResultProvider provider) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image preview
          if (provider.originalPath != null && provider.pixelBytes != null)
            BeforeAfterView(
              originalPath: provider.originalPath!,
              pixelBytes: provider.pixelBytes!,
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 20),

          // Pixel size selector
          _PixelSizeRow(provider: provider),

          const SizedBox(height: 20),

          // Palette selector
          PaletteSelector(
            selectedPalette: provider.config.paletteName,
            onPaletteSelected: (name) => provider.setPalette(name),
          ),

          const SizedBox(height: 24),

          // Action buttons
          ActionButtons(
            provider: provider,
            onRetake: () {
              provider.clear();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// Pixel block size selector row.
class _PixelSizeRow extends StatelessWidget {
  final ResultProvider provider;
  const _PixelSizeRow({required this.provider});

  static const List<int> _sizes = [8, 16, 32];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            AppStrings.pixelSize,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                ),
          ),
        ),
        Row(
          children: _sizes
              .map(
                (s) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _SizeButton(
                      label: '${s}px',
                      isSelected: provider.config.pixelBlockSize == s,
                      onTap: provider.isReady
                          ? () => provider.setPixelSize(s)
                          : null,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _SizeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _SizeButton({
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
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
