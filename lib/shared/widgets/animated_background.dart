import 'package:flutter/material.dart';
import '../../core/constants/animation_constants.dart';

/// Animated background that smoothly transitions between colors
class AnimatedBackground extends StatelessWidget {
  final Color color;
  final Widget child;
  final Duration duration;

  const AnimatedBackground({
    super.key,
    required this.color,
    required this.child,
    this.duration = AnimationConstants.backgroundTransition,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      curve: AnimationConstants.easeInOutCurve,
      color: color,
      child: child,
    );
  }
}
