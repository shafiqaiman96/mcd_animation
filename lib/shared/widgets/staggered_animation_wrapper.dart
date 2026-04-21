import 'package:flutter/material.dart';
import '../../core/constants/animation_constants.dart';

/// Wrapper for staggered fade+slide animations
class StaggeredAnimationWrapper extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;
  final Offset begin;

  const StaggeredAnimationWrapper({
    super.key,
    required this.child,
    required this.index,
    this.delay = AnimationConstants.staggerDelay,
    this.begin = const Offset(0, 0.3),
  });

  @override
  State<StaggeredAnimationWrapper> createState() =>
      _StaggeredAnimationWrapperState();
}

class _StaggeredAnimationWrapperState extends State<StaggeredAnimationWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: AnimationConstants.medium,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AnimationConstants.easeOutCurve,
      ),
    );

    _slideAnimation = Tween<Offset>(begin: widget.begin, end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: AnimationConstants.easeOutCurve,
          ),
        );

    // Staggered start
    Future.delayed(widget.delay * widget.index, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(opacity: _fadeAnimation, child: widget.child),
    );
  }
}
