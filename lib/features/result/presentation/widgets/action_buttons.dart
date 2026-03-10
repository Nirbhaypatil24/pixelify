import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/image_utils.dart';
import '../../../../core/utils/permission_utils.dart';
import '../../../../features/result/providers/result_provider.dart';
import '../../../../shared/widgets/app_snackbar.dart';

/// Save / Share / Retake action buttons shown at the bottom of the result screen.
class ActionButtons extends StatelessWidget {
  final ResultProvider provider;
  final VoidCallback onRetake;

  const ActionButtons({
    super.key,
    required this.provider,
    required this.onRetake,
  });

  // ── Save ───────────────────────────────────────────────────────────────────

  Future<void> _onSave(BuildContext context) async {
    final bytes = provider.pixelBytes;
    if (bytes == null) return;

    final hasPermission = await PermissionUtils.requestStoragePermission();
    if (!hasPermission) {
      if (context.mounted) {
        AppSnackbar.showError(context, AppStrings.permissionRequired);
      }
      return;
    }

    try {
      final file = await ImageUtils.writeTempFile(bytes, extension: '.png');
      await Gal.putImage(file.path, album: 'Pixelify');
      await ImageUtils.deleteFile(file);

      if (context.mounted) {
        AppSnackbar.showSuccess(context, AppStrings.savedToGallery);
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(context, '${AppStrings.saveFailed} $e');
      }
    }
  }

  // ── Share ──────────────────────────────────────────────────────────────────

  Future<void> _onShare(BuildContext context) async {
    final bytes = provider.pixelBytes;
    if (bytes == null) return;

    try {
      final file = await ImageUtils.writeTempFile(bytes, extension: '.png');
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        subject: 'My pixel art from Pixelify',
      );
      // Cleanup after sharing (best effort – OS may still be using the file).
      Future.delayed(const Duration(seconds: 10), () => ImageUtils.deleteFile(file));
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(context, AppStrings.shareError);
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final enabled = provider.isReady;

    return Row(
      children: [
        // Retake
        _ActionButton(
          icon: Icons.camera_alt_rounded,
          label: AppStrings.retake,
          onTap: onRetake,
          primary: false,
        ),
        const SizedBox(width: 10),
        // Save
        Expanded(
          child: _ActionButton(
            icon: Icons.download_rounded,
            label: AppStrings.saveToGallery,
            onTap: enabled ? () => _onSave(context) : null,
          ),
        ),
        const SizedBox(width: 10),
        // Share
        Expanded(
          child: _ActionButton(
            icon: Icons.share_rounded,
            label: AppStrings.shareImage,
            onTap: enabled ? () => _onShare(context) : null,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = primary ? AppColors.primary : AppColors.surfaceVariant;
    final textColor = primary ? AppColors.textPrimary : AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.5 : 1,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: textColor, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
