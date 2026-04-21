import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'shared/widgets/tap_ripple_overlay.dart';

void main() {
  runApp(const McDonaldsApp());
}

/// Main application widget with theme configuration
class McDonaldsApp extends StatelessWidget {
  const McDonaldsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'McDonald\'s Order',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (context, child) => TapRippleOverlay(child: child!),
      home: const HomeScreen(),
    );
  }
}
