import 'dart:async';
import 'package:flutter/material.dart';

/// Wraps its child with a full-screen ripple layer.
/// Every pointer-down event spawns a circle that grows from 0 → full-screen
/// radius, then fades out — purely visual, never blocks touches.
class TapRippleOverlay extends StatefulWidget {
  final Widget child;

  const TapRippleOverlay({super.key, required this.child});

  @override
  State<TapRippleOverlay> createState() => _TapRippleOverlayState();
}

class _TapRippleOverlayState extends State<TapRippleOverlay> {
  final List<_RippleData> _ripples = [];

  void _onPointerDown(PointerDownEvent event) {
    final ripple = _RippleData(offset: event.localPosition);
    setState(() => _ripples.add(ripple));

    // Remove after animation completes (600 ms grow + 200 ms fade = 800 ms)
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _ripples.remove(ripple));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      child: Stack(
        children: [
          widget.child,
          // Ripple layer — IgnorePointer so it never steals gestures
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: _ripples.map((r) => _RippleCircle(data: r)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RippleData {
  final Offset offset;
  _RippleData({required this.offset});
}

class _RippleCircle extends StatefulWidget {
  final _RippleData data;
  const _RippleCircle({required this.data});

  @override
  State<_RippleCircle> createState() => _RippleCircleState();
}

class _RippleCircleState extends State<_RippleCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _radius;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Radius: 0 → 60 with ease-out
    _radius = Tween<double>(
      begin: 0,
      end: 60,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    // Opacity: starts at 0.18, fades out in the last 40% of the animation
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.18), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 0.18, end: 0.0), weight: 40),
    ]).animate(_ctrl);

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => CustomPaint(
        painter: _CirclePainter(
          center: widget.data.offset,
          radius: _radius.value,
          opacity: _opacity.value,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final double opacity;

  _CirclePainter({
    required this.center,
    required this.radius,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0 || radius <= 0) return;
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_CirclePainter old) =>
      old.radius != radius || old.opacity != opacity;
}
