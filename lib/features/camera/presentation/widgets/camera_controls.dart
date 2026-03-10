import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../providers/camera_provider.dart';

/// Top-row controls: flash toggle and camera-switch button.
class CameraControls extends StatelessWidget {
  final CameraProvider provider;

  const CameraControls({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Flash button
        _IconButton(
          icon: _flashIcon(provider.flashMode),
          onTap: provider.cycleFlash,
          tooltip: 'Toggle flash',
        ),
        // Switch camera button
        _IconButton(
          icon: Icons.flip_camera_ios_rounded,
          onTap: provider.switchCamera,
          tooltip: 'Switch camera',
        ),
      ],
    );
  }

  IconData _flashIcon(FlashMode mode) => switch (mode) {
        FlashMode.off => Icons.flash_off_rounded,
        FlashMode.auto => Icons.flash_auto_rounded,
        FlashMode.always => Icons.flash_on_rounded,
        FlashMode.torch => Icons.highlight_rounded,
      };
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _IconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.overlayDark,
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 26),
        ),
      ),
    );
  }
}
