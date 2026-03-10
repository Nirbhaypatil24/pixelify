import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'features/camera/presentation/screens/camera_screen.dart';

/// Root application widget.
class PixelifyApp extends StatelessWidget {
  const PixelifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Lock the app to portrait orientation for a consistent camera experience.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return MaterialApp(
      title: 'Pixelify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const CameraScreen(),
    );
  }
}
