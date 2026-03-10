/// All user-facing strings in one place for easy localisation later.
class AppStrings {
  AppStrings._();

  // ---------- App ----------
  static const String appName = 'Pixelify';
  static const String appTagline = 'Turn moments into pixel art';

  // ---------- Camera screen ----------
  static const String cameraInitializing = 'Initializing camera…';
  static const String cameraPermissionDenied =
      'Camera permission denied. Please enable it in Settings.';
  static const String cameraError = 'Camera error. Please restart the app.';
  static const String noCameraAvailable = 'No camera found on this device.';
  static const String pixelSize = 'Pixel Size';
  static const String tapToCapture = 'Tap to capture';

  // ---------- Processing ----------
  static const String processing = 'Pixelating…';
  static const String processingSubtitle = 'Crunching pixels for you';

  // ---------- Result screen ----------
  static const String resultTitle = 'Your Pixel Art';
  static const String original = 'Original';
  static const String pixelArt = 'Pixel Art';
  static const String palette = 'Palette';
  static const String saveToGallery = 'Save';
  static const String shareImage = 'Share';
  static const String retake = 'Retake';
  static const String toggleView = 'Toggle';

  // ---------- Feedback ----------
  static const String savedToGallery = 'Saved to gallery!';
  static const String saveFailed = 'Failed to save image.';
  static const String shareError = 'Failed to share image.';
  static const String permissionRequired =
      'Storage permission is required to save images.';
}
