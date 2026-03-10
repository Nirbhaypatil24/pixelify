import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';

/// The large circular shutter button shown at the bottom of the camera screen.
///
/// Displays a pulsing animation while [isCapturing] is true.
class CaptureButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isCapturing;

  const CaptureButton({
    super.key,
    required this.onPressed,
    this.isCapturing = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCapturing ? null : onPressed,
      child: AnimatedOpacity(
        opacity: isCapturing ? 0.6 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.captureButtonBorder,
                    width: 3,
                  ),
                ),
              ),
              // Inner button
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.captureButton,
                ),
              )
                  .animate(
                    onPlay: (c) => c.repeat(reverse: true),
                    autoPlay: isCapturing,
                  )
                  .scaleXY(
                    begin: 1.0,
                    end: 0.85,
                    duration: 600.ms,
                    curve: Curves.easeInOut,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
