# Animation Performance Checklist

A comprehensive checklist for optimizing Flutter animation performance.

## Pre-Implementation Checks

- [ ] **Chose the simplest approach** - Using implicit animations where possible?
- [ ] **Estimated rebuild cost** - How many widgets will rebuild per frame?
- [ ] **Planned repaint boundaries** - Identified widgets that need isolation?
- [ ] **Considered alternatives** - Could this be achieved with transforms instead of layout changes?

## During Implementation

### Controller Management

- [ ] **Using vsync** - All AnimationControllers have vsync parameter set
- [ ] **Proper ticker provider** - SingleTickerProviderStateMixin or TickerProviderStateMixin
- [ ] **Controller disposal** - All controllers disposed in dispose() method
- [ ] **Controller reuse** - Not creating new controllers on every build
- [ ] **Status listeners cleaned** - Removed listeners before disposal if added dynamically

### Animation Structure

- [ ] **AnimatedBuilder used** - Minimizing widget rebuilds with AnimatedBuilder
- [ ] **Static children separated** - Non-animating children marked as 'child' parameter
- [ ] **Const constructors** - Using const for all static widgets
- [ ] **Avoid nested animations** - Not wrapping multiple animated widgets unnecessarily

### Widget Optimization

- [ ] **RepaintBoundary placed** - Added around complex animated widgets
- [ ] **No expensive build operations** - Moved calculations outside build method
- [ ] **Efficient lists** - Using ListView.builder for animated lists
- [ ] **Image precaching** - Preloaded images that will be animated
- [ ] **Opacity optimization** - Using AnimatedOpacity or FadeTransition, not manual opacity

## Common Performance Killers

### ❌ Avoid These

```dart
// BAD: Creating controller in build method
@override
Widget build(BuildContext context) {
  final controller = AnimationController(...); // NEVER!
  return AnimatedBuilder(...);
}

// BAD: Using setState for animations
setState(() {
  _animationValue += 0.1;
});

// BAD: Animating layout properties excessively
AnimatedContainer(
  width: _width, // Causes layout recalculation
  height: _height,
  child: VeryComplexWidget(), // Rebuilds entire tree
)

// BAD: Opacity on complex widget tree
Opacity(
  opacity: _opacity,
  child: ComplexWidgetTree(), // Expensive - creates offscreen buffer
)

// BAD: Not disposing controllers
// Missing dispose() method = memory leak
```

### ✅ Do These Instead

```dart
// GOOD: Controller in state
late AnimationController _controller;

@override
void initState() {
  super.initState();
  _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
}

@override
void dispose() {
  _controller.dispose();
  super.dispose();
}

// GOOD: AnimatedBuilder with static child
AnimatedBuilder(
  animation: _controller,
  builder: (context, child) {
    return Transform.scale(
      scale: _controller.value,
      child: child, // Not rebuilt
    );
  },
  child: const ExpensiveWidget(), // Built once!
)

// GOOD: FadeTransition instead of Opacity
FadeTransition(
  opacity: _animation,
  child: MyWidget(), // More performant
)

// GOOD: Use Transform instead of changing layout
Transform.translate(
  offset: Offset(_x, _y), // No layout, just paint
  child: MyWidget(),
)
```

## Transform vs Layout Animation

**Use Transform (cheap)** for:

- Translation (moving position)
- Scaling
- Rotation
- Skew/perspective

**Avoid Layout Changes (expensive)** for:

- Changing width/height during animation
- Padding/margin modifications
- Alignment changes
- Flex properties

### Performance Comparison

```dart
// ⚡ FAST: Transform (no layout)
Transform.translate(
  offset: Offset(100, 0),
  child: MyWidget(),
)

// 🐌 SLOW: Position change (layout)
Positioned(
  left: 100,
  child: MyWidget(),
)

// ⚡ FAST: Transform.scale
Transform.scale(
  scale: 1.5,
  child: MyWidget(),
)

// 🐌 SLOW: Container size
Container(
  width: 150,
  height: 150,
  child: MyWidget(),
)
```

## RepaintBoundary Usage

### When to Use

- [ ] Complex CustomPaint widgets
- [ ] Widgets that animate independently from parent
- [ ] Frequently changing widgets in static container
- [ ] Expensive widget trees that don't need to repaint with parent

### When NOT to Use

- [ ] Around every widget (overhead isn't worth it)
- [ ] On simple widgets (Icon, Text)
- [ ] When entire screen animates together

### Examples

```dart
// GOOD: Isolate animated component
RepaintBoundary(
  child: AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      return CustomPaint(
        painter: ComplexAnimatedPainter(_controller.value),
      );
    },
  ),
)

// GOOD: Static list with one animated item
ListView(
  children: [
    const StaticItem1(),
    const StaticItem2(),
    RepaintBoundary(
      child: AnimatedItem(), // Only this repaints
    ),
    const StaticItem3(),
  ],
)
```

## Memory & Lifecycle

### Controller Lifecycle

- [ ] **Created in initState** - Not in build method
- [ ] **Disposed in dispose** - No exceptions
- [ ] **Separated by duration** - Different durations = different controllers (usually)
- [ ] **Pooled for repeated use** - Consider reusing for similar animations

### Listener Management

```dart
// Clean up listeners added after initState
void _addDynamicListener() {
  void listener() {
    print('Animation value: ${_controller.value}');
  }

  _controller.addListener(listener);

  // Remember to remove!
  // Option 1: In dispose
  @override
  void dispose() {
    _controller.removeListener(listener);
    _controller.dispose();
    super.dispose();
  }

  // Option 2: Remove when done
  _controller.addStatusListener((status) {
    if (status == AnimationStatus.completed) {
      _controller.removeListener(listener);
    }
  });
}
```

## Profiling Strategy

### DevTools Workflow

1. **Enable Performance Overlay**

   ```dart
   MaterialApp(
     showPerformanceOverlay: true,
   )
   ```

2. **Run in Profile Mode**

   ```bash
   flutter run --profile
   ```

3. **Record Timeline**
   - Open DevTools → Performance tab
   - Click "Record"
   - Trigger animation
   - Stop recording

4. **Analyze Results**
   - Look for frames exceeding 16.67ms (60 FPS) or 8.33ms (120 FPS)
   - Red bars = janky frames
   - Check UI thread and Raster thread separately

### What to Look For

- [ ] **Frame time budgets** - Staying under 16.67ms per frame
- [ ] **Build time** - Should be minimal during animation
- [ ] **Layout time** - Should be zero for transform-only animations
- [ ] **Paint time** - Main cost for most animations
- [ ] **Rasterization** - CustomPaint operations

### Common Issues in Timeline

| Issue              | Symptom                     | Fix                                     |
| ------------------ | --------------------------- | --------------------------------------- |
| High BUILD time    | Rebuilding too many widgets | Use AnimatedBuilder                     |
| High LAYOUT time   | Layout recalculation        | Use Transform instead of layout changes |
| High PAINT time    | Expensive painting          | Add RepaintBoundary                     |
| Raster thread slow | Complex CustomPaint         | Simplify painter or cache images        |

## Platform-Specific Optimizations

### Android

- [ ] **Raster cache enabled** - For frequently painted widgets
- [ ] **Hardware acceleration** - Enabled by default, verify in manifest
- [ ] **Reduce overdraw** - Check with "Debug GPU Overdraw" in developer options

### iOS

- [ ] **Metal enabled** - Default in Flutter
- [ ] **CA layers optimized** - Avoid excessive layer count
- [ ] **Simulator vs device** - Always test on real devices

### Web

- [ ] **CanvasKit vs HTML** - Choose renderer based on animation complexity
- [ ] **Image formats** - Use WebP for animated images
- [ ] **Limit simultaneous animations** - More conservative on web

## Advanced Optimization Techniques

### Animation Value Caching

```dart
class CachedAnimation {
  late final List<double> _cachedValues;

  CachedAnimation(Animation<double> animation, int samples) {
    _cachedValues = List.generate(
      samples,
      (i) => animation.value, // Precompute
    );
  }

  double valueAt(double t) {
    final index = (t * (_cachedValues.length - 1)).round();
    return _cachedValues[index.clamp(0, _cachedValues.length - 1)];
  }
}
```

### Reducing Animation Complexity

```dart
// Instead of animating 100 items individually
for (var item in items) {
  AnimatedBuilder( // 100 AnimatedBuilders!
    animation: _controller,
    builder: (context, child) => animateItem(item),
  );
}

// Animate groups or use single AnimatedBuilder
AnimatedBuilder( // 1 AnimatedBuilder
  animation: _controller,
  builder: (context, child) {
    return Column(
      children: items.map((item) => animateItem(item)).toList(),
    );
  },
)
```

### Compositor Layer Optimization

```dart
// Force compositor layer for performance
Opacity(
  opacity: 0.99, // Triggers compositor layer
  child: RepaintBoundary(
    child: ExpensiveAnimatedWidget(),
  ),
)
```

## Accessibility Performance

```dart
// Reduce or skip animations for accessibility
class PerformantAnimation extends StatefulWidget {
  @override
  State<PerformantAnimation> createState() => _PerformantAnimationState();
}

class _PerformantAnimationState extends State<PerformantAnimation> {
  Duration _getDuration(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return reduceMotion
      ? Duration.zero     // Instant for accessibility
      : const Duration(milliseconds: 300);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: _getDuration(context),
      child: MyWidget(),
    );
  }
}
```

## Performance Budget

### Target Metrics

- **60 FPS**: 16.67ms per frame (minimum)
- **120 FPS**: 8.33ms per frame (premium devices)

### Time Budget Breakdown

For a 16.67ms frame:

- Build: < 2ms
- Layout: < 1ms
- Paint: < 8ms
- Rasterization: < 5ms
- Overhead: ~1ms

## Final Checklist

Before shipping animations:

- [ ] Tested on low-end device (not just simulator)
- [ ] Recorded timeline in profile mode
- [ ] 95%+ frames under 16.67ms
- [ ] No janky frames during key interactions
- [ ] Memory usage stable (no leaks)
- [ ] Respects reduced motion preference
- [ ] Works at different screen sizes
- [ ] No visual glitches or artifacts
- [ ] Acceptable battery impact
- [ ] Tested on target platform(s)

## Emergency Fixes

If animation is janky and you need a quick fix:

1. **Add RepaintBoundary** around animated widget
2. **Use Transform** instead of layout changes
3. **Reduce animation duration** (shorter = less time to jank)
4. **Simplify widget tree** (remove unnecessary nesting)
5. **Use const** everywhere possible
6. **Cache images/assets** before animating
7. **Profile and identify bottleneck** - fix the slowest part first

## Resources

- Flutter Performance Best Practices: https://docs.flutter.dev/perf/best-practices
- DevTools Performance View: https://docs.flutter.dev/tools/devtools/performance
- Animation Performance: https://docs.flutter.dev/perf/rendering-performance
