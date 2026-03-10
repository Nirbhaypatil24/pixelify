# 🎮 Pixelify

> **Turn your moments into pixel art — instantly.**

A cross-platform Flutter camera app that captures photos and converts them into retro 8-bit / Minecraft-style pixel art entirely on-device.

---

## 📸 Screenshots

| Camera Screen | Processing | Result — Pixel Art | Result — Original |
|---|---|---|---|
| *(screenshot placeholder)* | *(screenshot placeholder)* | *(screenshot placeholder)* | *(screenshot placeholder)* |

---

## ✨ Features

| Feature | Details |
|---|---|
| 📷 **Live Camera Preview** | Full-screen preview with flash & camera-switch controls |
| 🎨 **Pixel Art Engine** | Downscale → colour quantize → upscale pipeline |
| 🕹️ **Retro Palettes** | Game Boy, NES, SNES, CGA, Commodore 64, Grayscale |
| 📐 **Pixel Sizes** | 8 px, 16 px, 32 px block sizes |
| 🔲 **Grid Overlay** | Optional pixel grid drawn over the result |
| ↔️ **Before / After** | Toggle between original and pixel art view |
| 💾 **Save to Gallery** | Saves PNG to the device gallery / photo library |
| 📤 **Share** | Shares via native share sheet (Instagram, WhatsApp, etc.) |
| ⚡ **On-Device** | No network calls; all processing runs in an isolate |
| 🌑 **Dark Theme** | Modern Material 3 dark UI throughout |

---

## 🏗️ Architecture

```
lib/
├── main.dart                         # App entry point + Provider setup
├── app.dart                          # MaterialApp + theme + orientation lock
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart           # Centralised colour palette
│   │   ├── app_strings.dart          # All user-facing strings
│   │   └── pixel_palettes.dart       # 6 retro colour palettes
│   ├── theme/
│   │   └── app_theme.dart            # Material 3 dark theme
│   └── utils/
│       ├── image_utils.dart          # Load / encode / temp-file helpers
│       └── permission_utils.dart     # Camera & storage permission helpers
│
├── features/
│   ├── camera/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── camera_screen.dart        # Main camera UI
│   │   │   └── widgets/
│   │   │       ├── capture_button.dart       # Animated shutter button
│   │   │       ├── camera_controls.dart      # Flash + camera-switch
│   │   │       └── pixel_size_selector.dart  # 8 / 16 / 32 px chips
│   │   └── providers/
│   │       └── camera_provider.dart          # Camera state management
│   │
│   ├── processing/
│   │   ├── services/
│   │   │   ├── pixelation_service.dart  # Main pixel art algorithm
│   │   │   └── color_quantizer.dart     # RGB → nearest palette colour
│   │   └── models/
│   │       └── pixel_art_config.dart    # Immutable processing config
│   │
│   └── result/
│       ├── presentation/
│       │   ├── screens/
│       │   │   └── result_screen.dart       # Result display UI
│       │   └── widgets/
│       │       ├── before_after_view.dart   # Toggle original / pixel art
│       │       ├── palette_selector.dart    # Retro palette chips
│       │       └── action_buttons.dart      # Save / Share / Retake
│       └── providers/
│           └── result_provider.dart         # Result state + re-processing
│
└── shared/
    └── widgets/
        ├── loading_overlay.dart   # Full-screen processing indicator
        └── app_snackbar.dart      # Consistent success/error toasts
```

### State Management

The app uses the **Provider** package with two `ChangeNotifier` classes:

- **`CameraProvider`** — manages camera initialisation, flash mode, camera-switch and photo capture.
- **`ResultProvider`** — holds the original image path and the processed pixel bytes; re-triggers the `PixelationService` when the user changes the palette or block size.

### Pixelation Algorithm

```
captured JPEG
    │
    ▼  ① Downscale by blockSize (nearest-neighbor)
small image  [W/blockSize × H/blockSize]
    │
    ▼  ② Colour quantization (Euclidean distance in RGB space)
quantized small image  [palette colours only]
    │
    ▼  ③ Upscale back to original dimensions (nearest-neighbor)
pixel art image  [W × H, blocky look]
    │
    ▼  ④ Optional 1-px grid overlay
final pixel art image
    │
    ▼  ⑤ Encode to PNG (in an Isolate)
Uint8List  →  displayed / saved / shared
```

All heavy work (steps ①–⑤) runs inside a `dart:isolate` via `Isolate.run()`, keeping the UI thread at 60 fps.

---

## 🚀 Setup & Installation

### Prerequisites

| Tool | Version |
|---|---|
| Flutter SDK | ≥ 3.0.0 |
| Dart SDK | ≥ 3.0.0 |
| Android Studio / Xcode | Latest stable |
| Android device / emulator | API 21+ (Android 5.0+) |
| iOS device / simulator | iOS 12.0+ |

### 1. Clone the repository

```bash
git clone https://github.com/Nirbhaypatil24/pixelify.git
cd pixelify
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run on Android

```bash
flutter run -d android
```

> **Note:** Camera preview does not work on Android emulators. Use a physical device.

### 4. Run on iOS

```bash
cd ios && pod install && cd ..
flutter run -d ios
```

> **Note:** Xcode must be installed and a valid development team must be set in `ios/Runner.xcodeproj`.

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `camera` | Live camera preview & photo capture |
| `image` | Low-level pixel manipulation (downscale / upscale / encode) |
| `path_provider` | Temporary file storage |
| `path` | File path utilities |
| `share_plus` | Native share sheet |
| `gal` | Save images to device gallery |
| `permission_handler` | Runtime permission requests |
| `provider` | Lightweight state management |
| `flutter_animate` | Smooth animations |

---

## 🤖 Android Configuration

Key settings in `android/app/build.gradle`:

```groovy
defaultConfig {
    minSdkVersion 21          // Android 5.0+
    targetSdkVersion 34
}
```

Permissions declared in `AndroidManifest.xml`:

- `android.permission.CAMERA`
- `android.permission.READ_EXTERNAL_STORAGE` (≤ API 32)
- `android.permission.WRITE_EXTERNAL_STORAGE` (≤ API 29)
- `android.permission.READ_MEDIA_IMAGES` (API 33+)

---

## 🍎 iOS Configuration

Keys added to `ios/Runner/Info.plist`:

| Key | Description |
|---|---|
| `NSCameraUsageDescription` | Explains why camera access is needed |
| `NSPhotoLibraryUsageDescription` | Explains why photo library access is needed |
| `NSPhotoLibraryAddUsageDescription` | Explains why the app needs to add photos |

Minimum iOS deployment target: **12.0**

---

## 🧪 Running Tests

```bash
flutter test
```

Unit tests cover:
- `PixelArtConfig` value semantics
- `PixelPalettes` palette counts
- `ColorQuantizer` nearest-colour mapping
- `AppColors` constants

---

## 🚢 Deployment

### Android Release Build

```bash
# Build an APK
flutter build apk --release

# Build an App Bundle (recommended for Play Store)
flutter build appbundle --release
```

Add your release signing config to `android/app/build.gradle` before publishing.

### iOS Release Build

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Set your **Team** and **Bundle Identifier**.
3. Select **Product → Archive** to create the release build.
4. Upload via **Xcode Organizer** or `altool`.

---

## 🙌 Contributing

Pull requests are welcome! Please open an issue first to discuss what you'd like to change.

---

## 📄 License

MIT © 2024 Nirbhay Patil