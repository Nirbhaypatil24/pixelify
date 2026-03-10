import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

/// Helpers for requesting and checking runtime permissions.
class PermissionUtils {
  PermissionUtils._();

  /// Requests camera permission. Returns `true` if granted.
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Requests storage / photos permission appropriate for the current OS.
  ///
  /// On Android 13+ we use [Permission.photos]; on earlier Android and iOS we
  /// use [Permission.storage] / [Permission.photos] as appropriate.
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      // Android 13+ (API 33+): READ_MEDIA_IMAGES
      final photos = await Permission.photos.request();
      if (photos.isGranted) return true;
      // Fallback for older Android
      final storage = await Permission.storage.request();
      return storage.isGranted;
    } else if (Platform.isIOS) {
      final status = await Permission.photos.request();
      return status.isGranted || status.isLimited;
    }
    return false;
  }

  /// Returns `true` if camera permission has already been granted.
  static Future<bool> hasCameraPermission() async =>
      (await Permission.camera.status).isGranted;

  /// Opens the system settings page so the user can enable a denied permission.
  static Future<void> openSettings() => openAppSettings();
}
