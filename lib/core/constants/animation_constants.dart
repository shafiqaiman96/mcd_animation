import 'package:flutter/material.dart';

/// Animation timing and curve constants for consistent app-wide animations
class AnimationConstants {
  AnimationConstants._();

  // Durations
  static const fast = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 350);
  static const slow = Duration(milliseconds: 500);
  static const backgroundTransition = Duration(milliseconds: 800);
  static const staggerDelay = Duration(milliseconds: 80);

  // Curves
  static const easeInOutCurve = Curves.easeInOutCubic;
  static const easeOutCurve = Curves.easeOutCubic;
  static const easeInCurve = Curves.easeInCubic;
  static const bounceCurve = Curves.easeOutBack;
}
