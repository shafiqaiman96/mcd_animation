---
name: animation-implementation
description: "Complete workflow for implementing Flutter animations from concept to optimized code. Use when: creating new animations, implementing complex motion design, optimizing animation performance, choosing animation approaches, debugging animation issues, implementing staggered or sequential animations, or building custom animation controllers."
argument-hint: "Describe the animation behavior you want to implement..."
---

# Animation Implementation Workflow

A systematic approach to planning, implementing, testing, and optimizing Flutter animations.

## When to Use

- Implementing new animations in your Flutter app
- Converting design mockups or motion specs into code
- Choosing between implicit, explicit, or physics-based animations
- Optimizing existing animations for better performance
- Debugging animation timing, curves, or synchronization issues
- Creating complex multi-step or staggered animations

## Complete Workflow

### Phase 1: Planning & Analysis

**1.1 Define Animation Behavior**

- What changes? (position, size, opacity, rotation, color, etc.)
- Trigger: User interaction, state change, or automatic?
- Duration and timing (single shot, looping, reversible?)
- Should it feel natural, snappy, or smooth?

**1.2 Choose Animation Approach**

| Approach           | When to Use                                       | Complexity |
| ------------------ | ------------------------------------------------- | ---------- |
| **Implicit**       | Simple property changes, minimal control needed   | Low        |
| **Explicit**       | Complex sequences, precise control, custom curves | Medium     |
| **Physics-based**  | Natural motion (spring, gravity, friction)        | Medium     |
| **Custom Painter** | Shape morphing, particle effects, unique visuals  | High       |
| **Pre-built**      | Rive/Lottie for designer-created animations       | Low        |

**Decision Tree:**

- Does the animation loop or depend on user input continuously? → Explicit
- Is it a simple property change (opacity, size)? → Implicit (AnimatedFoo widgets)
- Does it need to feel physically realistic? → Physics-based (SpringSimulation)
- Is it a complex illustration or character animation? → Rive/Lottie
- Everything else → Explicit with AnimationController

**1.3 Performance Considerations**

- Will this animate frequently? → Optimize early
- Large widget tree? → Use RepaintBoundary
- Many simultaneous animations? → Consider AnimationController reuse
- Complex layouts? → Profile before and after

### Phase 2: Implementation

**2.1 Implicit Animations (Simplest)**

For single property changes with automatic transitions:

```dart
// Use built-in Animated* widgets
AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  curve: Curves.easeInOut,
  // Animated properties
  width: _isExpanded ? 200 : 100,
  height: _isExpanded ? 200 : 100,
  color: _isExpanded ? Colors.blue : Colors.red,
)
```

**Common Implicit Widgets:** AnimatedContainer, AnimatedOpacity, AnimatedPositioned, AnimatedAlign, AnimatedPadding, AnimatedDefaultTextStyle

**2.2 Explicit Animations (Most Control)**

For complex sequences and precise timing:

```dart
class _MyWidgetState extends State<MyWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose(); // CRITICAL: Always dispose!
    super.dispose();
  }

  // Trigger animation
  void _startAnimation() {
    _controller.forward();
  }
}
```

**2.3 Tween-based Animations**

For interpolating values:

```dart
// Single value
final Animation<double> opacity = Tween<double>(
  begin: 0.0,
  end: 1.0,
).animate(_controller);

// Multiple properties with different curves
final Animation<Offset> slide = Tween<Offset>(
  begin: const Offset(0, 1),
  end: Offset.zero,
).animate(CurvedAnimation(
  parent: _controller,
  curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
));

final Animation<double> fade = Tween<double>(
  begin: 0.0,
  end: 1.0,
).animate(CurvedAnimation(
  parent: _controller,
  curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
));
```

**2.4 Staggered Animations**

For sequential effects:

```dart
// Create intervals for staggered effects
final Animation<double> item1 = Tween<double>(begin: 0, end: 1).animate(
  CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
  ),
);

final Animation<double> item2 = Tween<double>(begin: 0, end: 1).animate(
  CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
  ),
);

final Animation<double> item3 = Tween<double>(begin: 0, end: 1).animate(
  CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.4, 0.7, curve: Curves.easeOut),
  ),
);
```

**2.5 Physics-based Animations**

For natural, realistic motion:

```dart
void _simulateSpring() {
  _controller.animateWith(
    SpringSimulation(
      const SpringDescription(
        mass: 1.0,
        stiffness: 100.0,
        damping: 10.0,
      ),
      0.0, // starting value
      1.0, // ending value
      0.0, // initial velocity
    ),
  );
}
```

### Phase 3: Widget Integration

**3.1 Use Appropriate Builders**

```dart
// For single animation
AnimatedBuilder(
  animation: _controller,
  builder: (context, child) {
    return Transform.scale(
      scale: _scaleAnimation.value,
      child: child,
    );
  },
  child: const MyExpensiveWidget(), // Built once, not on every frame
)

// For listening without rebuilding
void initState() {
  super.initState();
  _controller.addListener(() {
    // Update non-widget state
  });
  _controller.addStatusListener((status) {
    if (status == AnimationStatus.completed) {
      // Animation finished
    }
  });
}
```

**3.2 Optimize Rebuilds**

- Extract child widgets that don't animate
- Use `const` constructors wherever possible
- Wrap expensive widgets in `RepaintBoundary`
- Use `AnimatedBuilder` instead of `setState()` when possible

### Phase 4: Testing & Debugging

**4.1 Visual Debugging**

```dart
// Slow down animations for debugging
timeDilation = 2.0; // 2x slower (import 'package:flutter/scheduler.dart')

// Add debug print
_controller.addListener(() {
  print('Animation value: ${_controller.value}');
});

// Check animation curve visually
print('Curve output for 0.5: ${Curves.easeInOut.transform(0.5)}');
```

**4.2 Common Issues**

| Issue                   | Cause                    | Solution                                     |
| ----------------------- | ------------------------ | -------------------------------------------- |
| Animation doesn't start | Controller not triggered | Call `forward()`, `reverse()`, or `repeat()` |
| Janky/stuttering        | Too many rebuilds        | Use `AnimatedBuilder`, add `RepaintBoundary` |
| Animation stuck         | Missing `vsync`          | Add `TickerProviderStateMixin`               |
| Memory leak             | Controller not disposed  | Always dispose in `dispose()`                |
| Wrong duration          | Curve timing off         | Check `Interval` ranges sum to valid range   |

**4.3 Performance Testing**

```dart
// Enable performance overlay
MaterialApp(
  showPerformanceOverlay: true,
  // ...
)

// Profile in release mode
flutter run --profile
```

Target: 60 FPS (16.67ms per frame) or 120 FPS on capable devices (8.33ms per frame)

### Phase 5: Optimization

**5.1 Performance Checklist**

- [ ] Controllers are reused when possible (not recreated frequently)
- [ ] Dispose called for all controllers
- [ ] RepaintBoundary used for complex animated widgets
- [ ] Const constructors used for static children
- [ ] AnimatedBuilder used instead of setState when possible
- [ ] Expensive operations moved outside build method
- [ ] Image/asset preloading for animated assets

**5.2 Advanced Optimizations**

```dart
// Reuse controllers for similar animations
class AnimationPool {
  final List<AnimationController> _pool = [];

  AnimationController acquire(TickerProvider vsync) {
    if (_pool.isEmpty) {
      return AnimationController(vsync: vsync);
    }
    return _pool.removeLast();
  }

  void release(AnimationController controller) {
    controller.reset();
    _pool.add(controller);
  }
}

// Use RepaintBoundary strategically
RepaintBoundary(
  child: AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      return CustomPaint(
        painter: MyComplexPainter(_controller.value),
      );
    },
  ),
)

// Precompute animation values for complex calculations
final List<double> precomputedValues = List.generate(
  100,
  (i) => expensiveCalculation(i / 100),
);
```

**5.3 Profiling Strategy**

1. Record timeline in DevTools (Performance tab)
2. Look for frames exceeding budget (red bars)
3. Identify widget rebuild hotspots
4. Check raster thread performance for CustomPaint
5. Optimize the slowest operations first

### Phase 6: Polish & Refinement

**6.1 Curve Selection**
Choose curves that match the intended feel:

- **Snappy**: `Curves.easeOutCubic`, `Curves.easeOutExpo`
- **Smooth**: `Curves.easeInOut`, `Curves.easeInOutCubic`
- **Natural**: `Curves.elasticOut`, `Curves.bounceOut`
- **Attention**: `Curves.elasticInOut`, spring simulations

See [curves reference](./references/curves-reference.md) for visual guide.

**6.2 Timing Guidelines**

- Micro-interactions: 100-200ms
- Transitions: 200-400ms
- Large movements: 400-600ms
- Avoid > 600ms (feels sluggish)

**6.3 Accessibility**

```dart
// Respect reduced motion preference
final bool reduceMotion = MediaQuery.of(context).disableAnimations;

final duration = reduceMotion
  ? Duration.zero
  : const Duration(milliseconds: 300);
```

## Quick Reference

**Common Animation Patterns:** See [animation-patterns.md](./references/animation-patterns.md)

**Performance Optimization Checklist:** See [performance-checklist.md](./references/performance-checklist.md)

**Curve Visualization:** See [curves-reference.md](./references/curves-reference.md)

## Best Practices Summary

1. **Start simple**: Use implicit animations unless you need explicit control
2. **Always dispose**: Memory leaks from undisposed controllers are common
3. **Profile early**: Test performance during development, not after
4. **Use const**: Mark non-animated children as const
5. **Respect accessibility**: Honor reduced motion preferences
6. **60 FPS minimum**: Target smooth performance on mid-range devices
7. **Add easing**: Raw linear animations feel robotic—use curves
8. **Test on device**: Simulator performance isn't representative

## Example: Complete Animation Implementation

Here's a full example combining the workflow:

```dart
class FadeSlideCard extends StatefulWidget {
  final Widget child;

  const FadeSlideCard({Key? key, required this.child}) : super(key: key);

  @override
  State<FadeSlideCard> createState() => _FadeSlideCardState();
}

class _FadeSlideCardState extends State<FadeSlideCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Create controller
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // 2. Define animations with staggered timing
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
    ));

    // 3. Start animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose(); // 4. Clean up
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 5. Use AnimatedBuilder for efficiency
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: child,
          ),
        );
      },
      child: widget.child, // Built once, not per frame
    );
  }
}
```

## Next Steps

After implementing your animation:

1. Test on multiple devices (low-end, high-end)
2. Verify 60 FPS performance in DevTools
3. Check with `timeDilation` to spot timing issues
4. Get feedback on feel and responsiveness
5. Document any custom curves or timing choices

For more advanced techniques or troubleshooting, consult the reference materials or ask the UI Expert agent for specific guidance.
