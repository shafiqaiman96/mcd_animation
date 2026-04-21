# Animation Curves Reference

Visual guide to Flutter's built-in curves and when to use them.

## Understanding Curves

Curves control the **rate of change** during an animation. They map a linear time value (0.0 to 1.0) to an animation value that may accelerate, decelerate, bounce, or follow other patterns.

```dart
// Linear: constant speed throughout
// Input:  0.0  0.25  0.5  0.75  1.0
// Output: 0.0  0.25  0.5  0.75  1.0

// EaseIn: slow start, fast finish
// Input:  0.0  0.25  0.5  0.75  1.0
// Output: 0.0  0.06  0.25  0.56  1.0

// EaseOut: fast start, slow finish
// Input:  0.0  0.25  0.5  0.75  1.0
// Output: 0.0  0.44  0.75  0.94  1.0
```

## Curve Categories

### 1. Linear

No easing - constant speed throughout.

**Curves.linear**

- Usage: Almost never used (feels robotic)
- When: Progress indicators, loaders that need consistent speed
- Feel: Mechanical, unnatural

### 2. Ease (Cubic Bezier)

**Curves.ease**

- Default gentle easing
- Usage: General purpose when unsure
- Feel: Subtle, pleasant

**Curves.easeIn**

- Slow start → fast finish
- Usage: Exits, objects leaving screen
- Feel: Accelerating away

**Curves.easeOut**

- Fast start → slow finish
- Usage: Entrances, objects appearing
- Feel: Natural deceleration
- ⭐ **Most commonly used**

**Curves.easeInOut**

- Slow start → fast middle → slow finish
- Usage: Reversible animations, toggles
- Feel: Smooth and balanced

### 3. Strong Ease (More Dramatic)

**Curves.easeInCubic**

- Slower start than easeIn
- Usage: Dramatic exits
- Feel: Building momentum

**Curves.easeOutCubic**

- More abrupt slowdown
- Usage: Attention-grabbing entrances
- Feel: Confident arrival
- ⭐ **Great for UI interactions**

**Curves.easeInOutCubic**

- Balanced but more pronounced
- Usage: Modal transitions, page changes
- Feel: Polished, refined

**Curves.easeInQuart / Curves.easeOutQuart**

- Even more dramatic acceleration/deceleration
- Usage: Large movements, full-screen transitions
- Feel: Powerful, emphasized

**Curves.easeInExpo / Curves.easeOutExpo**

- Extreme acceleration/deceleration
- Usage: Zoom effects, rapid reveals
- Feel: Dramatic, cinematic

### 4. Back (Overshoot)

**Curves.easeInBack**

- Pulls back before going forward
- Usage: Anticipation before action
- Feel: Playful wind-up

**Curves.easeOutBack**

- Overshoots then settles
- Usage: Buttons, cards, playful interactions
- Feel: Bouncy, delightful
- ⭐ **Excellent for micro-interactions**

**Curves.easeInOutBack**

- Wind-up and overshoot
- Usage: Attention-grabbing toggles
- Feel: Very playful

### 5. Elastic (Spring-like)

**Curves.elasticIn**

- Oscillates before reaching end
- Usage: Rarely used alone
- Feel: Bouncy entrance

**Curves.elasticOut**

- Oscillates at the end
- Usage: Notifications, alerts, "pop" effects
- Feel: Springy, playful
- ⭐ **Great for alerts and badges**

**Curves.elasticInOut**

- Oscillates at both ends
- Usage: Very playful interactions
- Feel: Bouncy, toy-like

### 6. Bounce

**Curves.bounceIn**

- Bounces before settling at start
- Usage: Rarely used
- Feel: Ball bouncing to a stop

**Curves.bounceOut**

- Bounces at the end like a ball
- Usage: Playful confirmations, game elements
- Feel: Energetic, fun

**Curves.bounceInOut**

- Bounces at both ends
- Usage: Game UI, very playful apps
- Feel: Highly animated

### 7. Fast/Slow Variants

**Curves.fastOutSlowIn**

- Material Design standard
- Fast start, gradual slowdown
- Usage: Material transitions, default choice
- Feel: Material Design standard motion
- ⭐ **Material Design default**

**Curves.slowMiddle**

- Slow in middle, fast at edges
- Usage: Special effects
- Feel: Unique, less common

**Curves.fastLinearToSlowEaseIn**

- Very fast start, slow end
- Usage: Deceleration emphasis
- Feel: Sudden then gentle

### 8. Decelerate/Accelerate

**Curves.decelerate**

- Linear slowdown
- Usage: Scroll physics, flings
- Feel: Natural friction

**Curves.accelerateDecelerate**

- Speeds up then slows down
- Usage: Smooth back-and-forth
- Feel: Wave-like motion

## Practical Usage Guide

### By Use Case

#### UI Micro-interactions (buttons, toggles, small elements)

```dart
// Recommended
Curves.easeOutCubic      // Confident, snappy
Curves.easeOutBack       // Playful overshoot
Curves.fastOutSlowIn     // Material standard

// Duration: 150-250ms
```

#### Page Transitions

```dart
// Recommended
Curves.easeInOut         // Smooth, balanced
Curves.easeInOutCubic    // More pronounced
Curves.fastOutSlowIn     // Material standard

// Duration: 300-400ms
```

#### Entrances (fade in, slide in)

```dart
// Recommended
Curves.easeOut           // Natural deceleration
Curves.easeOutCubic      // More dramatic
Curves.easeOutBack       // Playful bounce

// Duration: 200-350ms
```

#### Exits (fade out, slide out)

```dart
// Recommended
Curves.easeIn            // Accelerate away
Curves.easeInCubic       // More dramatic exit
Curves.easeInOut         // If reversible

// Duration: 200-300ms
```

#### Notifications, Alerts, Badges

```dart
// Recommended
Curves.elasticOut        // Attention-grabbing
Curves.easeOutBack       // Playful pop
Curves.bounceOut         // Energetic

// Duration: 300-500ms
```

#### Loading Indicators

```dart
// Recommended
Curves.linear            // Consistent rotation/progress
Curves.easeInOut         // If pulsing

// Duration: 1000-2000ms (looping)
```

#### Hero Transitions

```dart
// Recommended
Curves.fastOutSlowIn     // Material standard
Curves.easeInOutCubic    // Smooth zoom
Curves.easeInOut         // Balanced

// Duration: 300-400ms
```

#### Scale Animations

```dart
// Recommended
Curves.easeOutCubic      // Grow/shrink
Curves.easeOutBack       // Pop in/out
Curves.elasticOut        // Playful bounce

// Duration: 200-400ms
```

#### Scroll Physics / Flings

```dart
// Recommended
Curves.decelerate        // Natural friction
Curves.easeOut           // Controlled slowdown

// Duration: Variable (momentum-based)
```

## Curve Comparison Examples

### Subtle vs. Dramatic

```dart
// Subtle (everyday UI)
AnimatedContainer(
  duration: const Duration(milliseconds: 200),
  curve: Curves.easeOut,
  // ...
)

// Dramatic (attention-grabbing)
AnimatedContainer(
  duration: const Duration(milliseconds: 400),
  curve: Curves.elasticOut,
  // ...
)
```

### Professional vs. Playful

```dart
// Professional (business apps)
CurvedAnimation(
  parent: _controller,
  curve: Curves.easeInOutCubic,
)

// Playful (games, creative apps)
CurvedAnimation(
  parent: _controller,
  curve: Curves.bounceOut,
)
```

### Fast vs. Smooth

```dart
// Fast, snappy (responsive feel)
AnimatedOpacity(
  duration: const Duration(milliseconds: 150),
  curve: Curves.easeOutCubic,
  // ...
)

// Smooth, gentle (relaxed feel)
AnimatedOpacity(
  duration: const Duration(milliseconds: 400),
  curve: Curves.easeInOut,
  // ...
)
```

## Custom Curves

### Creating Custom Curves

```dart
// Simple cubic bezier
class MyCustomCurve extends Curve {
  @override
  double transform(double t) {
    // Custom math formula
    // t goes from 0.0 to 1.0
    return t * t; // Example: quadratic ease-in
  }
}

// Cubic bezier (like CSS)
const customCurve = Cubic(0.42, 0.0, 0.58, 1.0);

// Using CSS cubic-bezier values
// cubic-bezier(0.42, 0, 0.58, 1) → Cubic(0.42, 0.0, 0.58, 1.0)
```

### Custom Curve Examples

```dart
// Sine wave
class SineCurve extends Curve {
  const SineCurve();

  @override
  double transform(double t) {
    return math.sin(t * math.pi / 2);
  }
}

// Custom elastic
class CustomElastic extends Curve {
  const CustomElastic({this.period = 0.4});
  final double period;

  @override
  double transform(double t) {
    return math.pow(2, -10 * t) *
           math.sin((t - period / 4) * (2 * math.pi) / period) + 1;
  }
}

// Smooth step
class SmoothStepCurve extends Curve {
  const SmoothStepCurve();

  @override
  double transform(double t) {
    return t * t * (3.0 - 2.0 * t);
  }
}
```

## Interval Curves

Intervals let you apply curves to specific portions of an animation timeline.

```dart
// Only apply curve to first 50% of animation
CurvedAnimation(
  parent: _controller,
  curve: const Interval(
    0.0,  // Start at 0%
    0.5,  // End at 50%
    curve: Curves.easeOut,
  ),
)

// Staggered animations
final fadeIn = CurvedAnimation(
  parent: _controller,
  curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
);

final slideIn = CurvedAnimation(
  parent: _controller,
  curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
);

final scaleIn = CurvedAnimation(
  parent: _controller,
  curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
);
```

## Curve Selection Decision Tree

```
Is it attention-grabbing?
├─ Yes → Elastic or Bounce curves
│   ├─ Alert/notification → elasticOut
│   └─ Game/playful → bounceOut
│
└─ No → Is it an entrance or exit?
    ├─ Entrance → easeOut variants
    │   ├─ Subtle → easeOut
    │   ├─ Confident → easeOutCubic
    │   └─ Playful → easeOutBack
    │
    ├─ Exit → easeIn variants
    │   ├─ Subtle → easeIn
    │   └─ Dramatic → easeInCubic
    │
    └─ Reversible/Toggle → easeInOut variants
        ├─ Material Design → fastOutSlowIn
        ├─ Balanced → easeInOut
        └─ Pronounced → easeInOutCubic
```

## Testing Curves

### Visual Testing

```dart
import 'package:flutter/scheduler.dart';

// Slow down all animations
timeDilation = 5.0; // 5x slower

// Test individual curve
void testCurve() {
  for (double t = 0.0; t <= 1.0; t += 0.1) {
    print('t: $t → curve: ${Curves.easeOutCubic.transform(t)}');
  }
}
```

### Interactive Curve Tester Widget

```dart
class CurveTester extends StatefulWidget {
  final Curve curve;

  const CurveTester({Key? key, required this.curve}) : super(key: key);

  @override
  State<CurveTester> createState() => _CurveTesterState();
}

class _CurveTesterState extends State<CurveTester>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final curvedValue = widget.curve.transform(_controller.value);

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Input: ${_controller.value.toStringAsFixed(2)}'),
            Text('Output: ${curvedValue.toStringAsFixed(2)}'),
            const SizedBox(height: 20),
            Transform.translate(
              offset: Offset(curvedValue * 200 - 100, 0),
              child: Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Usage
CurveTester(curve: Curves.easeOutBack)
```

## Common Mistakes

### 1. Using Linear for UI

```dart
// ❌ BAD: Feels robotic
AnimatedContainer(
  curve: Curves.linear,
  // ...
)

// ✅ GOOD: Feels natural
AnimatedContainer(
  curve: Curves.easeOut,
  // ...
)
```

### 2. Wrong Curve for Use Case

```dart
// ❌ BAD: Entrance with easeIn (accelerates away)
FadeTransition(
  opacity: CurvedAnimation(
    parent: _controller,
    curve: Curves.easeIn, // Wrong!
  ),
  // ...
)

// ✅ GOOD: Entrance with easeOut (decelerates in)
FadeTransition(
  opacity: CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut, // Correct!
  ),
  // ...
)
```

### 3. Too Dramatic for Frequent Interactions

```dart
// ❌ BAD: Elastic on every button tap (annoying)
AnimatedContainer(
  duration: const Duration(milliseconds: 800),
  curve: Curves.elasticOut,
  // ...
)

// ✅ GOOD: Subtle for frequent actions
AnimatedContainer(
  duration: const Duration(milliseconds: 200),
  curve: Curves.easeOutCubic,
  // ...
)
```

### 4. Inconsistent Curve Choices

```dart
// ❌ BAD: Different curves for similar actions
AnimatedOpacity(curve: Curves.easeIn, ...);  // Menu item 1
AnimatedOpacity(curve: Curves.bounceOut, ...); // Menu item 2
AnimatedOpacity(curve: Curves.elasticOut, ...); // Menu item 3

// ✅ GOOD: Consistent curves for similar elements
AnimatedOpacity(curve: Curves.easeOut, ...); // Menu item 1
AnimatedOpacity(curve: Curves.easeOut, ...); // Menu item 2
AnimatedOpacity(curve: Curves.easeOut, ...); // Menu item 3
```

## Recommended Defaults

### Conservative (Professional Apps)

- **Entrances**: `Curves.easeOut` or `Curves.easeOutCubic`
- **Exits**: `Curves.easeIn`
- **Transitions**: `Curves.easeInOut` or `Curves.fastOutSlowIn`
- **Micro-interactions**: `Curves.easeOutCubic`

### Moderate (General Apps)

- **Entrances**: `Curves.easeOutCubic`
- **Exits**: `Curves.easeInCubic`
- **Transitions**: `Curves.easeInOutCubic`
- **Micro-interactions**: `Curves.easeOutBack`

### Playful (Creative/Game Apps)

- **Entrances**: `Curves.easeOutBack`
- **Exits**: `Curves.easeInBack`
- **Transitions**: `Curves.easeInOutBack`
- **Special moments**: `Curves.elasticOut` or `Curves.bounceOut`

## Quick Reference Table

| Curve           | Feel         | Best For           | Avoid For         |
| --------------- | ------------ | ------------------ | ----------------- |
| `linear`        | Robotic      | Progress bars      | UI interactions   |
| `easeOut`       | Natural ⭐   | Entrances          | Exits             |
| `easeIn`        | Accelerating | Exits              | Entrances         |
| `easeInOut`     | Balanced     | Transitions        | -                 |
| `easeOutCubic`  | Confident ⭐ | Buttons, cards     | Loaders           |
| `easeOutBack`   | Playful ⭐   | Micro-interactions | Formal apps       |
| `elasticOut`    | Springy ⭐   | Alerts, badges     | Frequent actions  |
| `bounceOut`     | Energetic    | Games, fun moments | Professional apps |
| `fastOutSlowIn` | Material ⭐  | Material Design    | -                 |

⭐ = Most commonly used and recommended

## Resources

- Flutter Curves documentation: https://api.flutter.dev/flutter/animation/Curves-class.html
- Curve visualization: Run example CurveTester widget above
- Easings.net: https://easings.net (similar concepts, different naming)
