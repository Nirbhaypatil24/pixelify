import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/pixel_palettes.dart';
import '../../../../features/processing/models/pixel_art_config.dart';
import '../../../../features/processing/services/pixelation_service.dart';
import '../../../../features/result/providers/result_provider.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../providers/camera_provider.dart';
import '../widgets/camera_controls.dart';
import '../widgets/capture_button.dart';
import '../widgets/pixel_size_selector.dart';
import '../../../result/presentation/screens/result_screen.dart';

/// The main entry screen: live camera preview + capture controls.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  late CameraProvider _cameraProvider;
  final PixelationService _pixelationService = const PixelationService();

  int _pixelBlockSize = 16;
  String _paletteName = 'NES';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cameraProvider = context.read<CameraProvider>();
      _cameraProvider.initialize();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final provider = _cameraProvider;
    if (provider.controller == null) return;

    if (state == AppLifecycleState.inactive) {
      provider.controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      provider.initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ── Capture & process ──────────────────────────────────────────────────────

  Future<void> _onCapture() async {
    final provider = _cameraProvider;
    final path = await provider.capturePhoto();
    if (path == null || !mounted) return;

    setState(() => _isProcessing = true);

    try {
      final palette = PixelPalettes.all[_paletteName];
      final config = PixelArtConfig(
        pixelBlockSize: _pixelBlockSize,
        paletteName: _paletteName,
        palette: palette,
      );

      final pixelBytes = await _pixelationService.process(path, config);

      if (!mounted) return;

      // Hand off to the result provider and navigate.
      context.read<ResultProvider>().setResult(
            originalPath: path,
            pixelBytes: pixelBytes,
            config: config,
          );

      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ResultScreen()),
      );
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Processing failed: $e');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<CameraProvider>(
        builder: (context, provider, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // ── Camera preview ──────────────────────────────────────────
              _buildPreview(provider),

              // ── Top controls ────────────────────────────────────────────
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                right: 16,
                child: CameraControls(provider: provider),
              ),

              // ── App title watermark ──────────────────────────────────────
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    AppStrings.appName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ).animate().fadeIn(duration: 600.ms),
                ),
              ),

              // ── Bottom controls ─────────────────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomBar(provider),
              ),

              // ── Processing overlay ──────────────────────────────────────
              if (_isProcessing)
                const LoadingOverlay(message: AppStrings.processing),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPreview(CameraProvider provider) {
    if (provider.state == CameraState.initializing) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              AppStrings.cameraInitializing,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    if (provider.state == CameraState.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage ?? AppStrings.cameraError,
                style: const TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: provider.initialize,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.controller == null || !provider.controller!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return ClipRect(
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: provider.controller!.value.previewSize?.height ?? 1,
            height: provider.controller!.value.previewSize?.width ?? 1,
            child: CameraPreview(provider.controller!),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(CameraProvider provider) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [AppColors.overlayDark, Colors.transparent],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pixel size selector
          PixelSizeSelector(
            selectedSize: _pixelBlockSize,
            onSizeChanged: (s) => setState(() => _pixelBlockSize = s),
          ),
          const SizedBox(height: 20),
          // Palette quick-select chips
          _buildPaletteRow(),
          const SizedBox(height: 24),
          // Capture button
          CaptureButton(
            onPressed: provider.isReady && !_isProcessing ? _onCapture : null,
            isCapturing: provider.isCapturing,
          ),
        ],
      ),
    );
  }

  Widget _buildPaletteRow() {
    final palettes = PixelPalettes.all.keys.toList();
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: palettes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = palettes[index];
          final isSelected = name == _paletteName;
          return GestureDetector(
            onTap: () => setState(() => _paletteName = name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.overlayDark,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryLight
                      : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: Text(
                name,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
