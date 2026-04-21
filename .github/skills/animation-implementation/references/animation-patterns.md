# Common Animation Patterns

Quick reference for frequently used Flutter animation patterns with copy-paste ready code.

## Basic Patterns

### Fade In/Out

```dart
// Using implicit animation
AnimatedOpacity(
  opacity: _isVisible ? 1.0 : 0.0,
  duration: const Duration(milliseconds: 300),
  child: MyWidget(),
)

// Using explicit animation
FadeTransition(
  opacity: _fadeAnimation, // Animation<double> from 0.0 to 1.0
  child: MyWidget(),
)
```

### Slide In/Out

```dart
// From bottom
SlideTransition(
  position: Tween<Offset>(
    begin: const Offset(0, 1), // Start below screen
    end: Offset.zero,           // End at normal position
  ).animate(_controller),
  child: MyWidget(),
)

// From right
SlideTransition(
  position: Tween<Offset>(
    begin: const Offset(1, 0), // Start right of screen
    end: Offset.zero,
  ).animate(_controller),
  child: MyWidget(),
)
```

### Scale In/Out

```dart
// Grow from center
ScaleTransition(
  scale: Tween<double>(
    begin: 0.0,
    end: 1.0,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack, // Overshoot for emphasis
  )),
  child: MyWidget(),
)

// Scale with alignment
ScaleTransition(
  scale: _scaleAnimation,
  alignment: Alignment.topLeft, // Scale from top-left corner
  child: MyWidget(),
)
```

### Rotation

```dart
RotationTransition(
  turns: Tween<double>(
    begin: 0.0,
    end: 1.0, // 1.0 = 360 degrees
  ).animate(_controller),
  child: Icon(Icons.refresh),
)

// Continuous rotation
_controller.repeat(); // Loop forever
```

## Combination Patterns

### Fade + Slide

```dart
class FadeSlide extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;
  final Offset begin;

  const FadeSlide({
    Key? key,
    required this.animation,
    required this.child,
    this.begin = const Offset(0, 0.3),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: begin,
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      )),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }
}
```

### Fade + Scale (Material-style)

```dart
ScaleTransition(
  scale: Tween<double>(
    begin: 0.8,
    end: 1.0,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  )),
  child: FadeTransition(
    opacity: _controller,
    child: MyWidget(),
  ),
)
```

## List & Stagger Patterns

### Staggered List Animation

```dart
class StaggeredList extends StatefulWidget {
  final List<Widget> children;

  const StaggeredList({Key? key, required this.children}) : super(key: key);

  @override
  State<StaggeredList> createState() => _StaggeredListState();
}

class _StaggeredListState extends State<StaggeredList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 350 + (widget.children.length * 100)),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.children.length,
      itemBuilder: (context, index) {
        final start = (index / widget.children.length) * 0.5;
        final end = start + 0.5;

        final animation = CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOut),
        );

        return FadeSlide(
          animation: animation,
          begin: const Offset(0, 0.2),
          child: widget.children[index],
        );
      },
    );
  }
}
```

### Cascade Effect

```dart
// Trigger items one by one with delay
void _animateItems() async {
  for (int i = 0; i < _controllers.length; i++) {
    await Future.delayed(const Duration(milliseconds: 100));
    _controllers[i].forward();
  }
}
```

## Page Transition Patterns

### Slide Transition

```dart
PageRouteBuilder(
  pageBuilder: (context, animation, secondaryAnimation) => NextPage(),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    const curve = Curves.easeInOut;

    var tween = Tween(begin: begin, end: end).chain(
      CurveTween(curve: curve),
    );

    return SlideTransition(
      position: animation.drive(tween),
      child: child,
    );
  },
)
```

### Fade Through

```dart
transitionsBuilder: (context, animation, secondaryAnimation, child) {
  return FadeTransition(
    opacity: animation,
    child: FadeTransition(
      opacity: Tween<double>(begin: 1.0, end: 0.0).animate(secondaryAnimation),
      child: child,
    ),
  );
}
```

### Scale Rotation Transition

```dart
transitionsBuilder: (context, animation, secondaryAnimation, child) {
  return ScaleTransition(
    scale: Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeOut),
    ),
    child: RotationTransition(
      turns: Tween<double>(begin: 0.05, end: 0.0).animate(animation),
      child: child,
    ),
  );
}
```

## Hero Patterns

### Basic Hero

```dart
// Source page
Hero(
  tag: 'hero-image-${item.id}',
  child: Image.network(item.imageUrl),
)

// Destination page
Hero(
  tag: 'hero-image-${item.id}', // Same tag!
  child: Image.network(item.imageUrl),
)
```

### Hero with Custom Flight

```dart
Hero(
  tag: 'custom-hero',
  flightShuttleBuilder: (
    flightContext,
    animation,
    flightDirection,
    fromHeroContext,
    toHeroContext,
  ) {
    return RotationTransition(
      turns: animation,
      child: toHeroContext.widget,
    );
  },
  child: MyWidget(),
)
```

## Loading & Progress Patterns

### Spinning Loader

```dart
class SpinningLoader extends StatefulWidget {
  const SpinningLoader({Key? key}) : super(key: key);

  @override
  State<SpinningLoader> createState() => _SpinningLoaderState();
}

class _SpinningLoaderState extends State<SpinningLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: const Icon(Icons.refresh, size: 40),
    );
  }
}
```

### Pulsing Effect

```dart
class PulsingDot extends StatefulWidget {
  const PulsingDot({Key? key}) : super(key: key);

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
```

### Progress Bar Animation

```dart
AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  width: MediaQuery.of(context).size.width * _progress, // 0.0 to 1.0
  height: 4,
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(2),
  ),
)
```

## Gesture-Driven Patterns

### Draggable with Spring

```dart
class DraggableSpring extends StatefulWidget {
  final Widget child;

  const DraggableSpring({Key? key, required this.child}) : super(key: key);

  @override
  State<DraggableSpring> createState() => _DraggableSpringState();
}

class _DraggableSpringState extends State<DraggableSpring>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Offset _offset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSpringAnimation(Offset velocity) {
    _controller.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 500, damping: 30),
        _offset.dy,
        0,
        velocity.dy,
      ),
    );

    _controller.addListener(() {
      setState(() {
        _offset = Offset(_offset.dx, _controller.value);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _offset += details.delta;
        });
      },
      onPanEnd: (details) {
        _runSpringAnimation(details.velocity.pixelsPerSecond);
      },
      child: Transform.translate(
        offset: _offset,
        child: widget.child,
      ),
    );
  }
}
```

### Swipe to Dismiss

```dart
Dismissible(
  key: Key(item.id),
  direction: DismissDirection.endToStart,
  background: Container(
    alignment: Alignment.centerRight,
    color: Colors.red,
    child: const Padding(
      padding: EdgeInsets.only(right: 16),
      child: Icon(Icons.delete, color: Colors.white),
    ),
  ),
  onDismissed: (direction) {
    // Remove item
  },
  child: ListTile(title: Text(item.title)),
)
```

## Advanced Patterns

### Custom Curve Animation

```dart
// Define custom curve
class CustomElasticCurve extends Curve {
  const CustomElasticCurve();

  @override
  double transform(double t) {
    return math.pow(2, -10 * t) * math.sin((t - 0.075) * (2 * math.pi) / 0.3) + 1;
  }
}

// Use it
CurvedAnimation(
  parent: _controller,
  curve: const CustomElasticCurve(),
)
```

### Animated List

```dart
final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

// Add item with animation
void _addItem() {
  final index = _items.length;
  _items.add(newItem);
  _listKey.currentState?.insertItem(index);
}

// Build
AnimatedList(
  key: _listKey,
  initialItemCount: _items.length,
  itemBuilder: (context, index, animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: ListTile(title: Text(_items[index])),
    );
  },
)
```

### Animated Switcher

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 300),
  transitionBuilder: (child, animation) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation,
        child: child,
      ),
    );
  },
  child: _showFirst
    ? Container(key: const ValueKey('first'), child: Widget1())
    : Container(key: const ValueKey('second'), child: Widget2()),
)
```

## Tips

- **Reuse animations**: Create factory methods for common patterns
- **Extract widgets**: Make animation components reusable
- **Use const**: For animation parameters that don't change
- **Test timing**: Use `timeDilation` to slow down and verify
- **Profile performance**: Always test on real devices

## Common Durations by Use Case

- **Micro-interactions** (button press, toggle): 100-150ms
- **Fade/opacity changes**: 200-300ms
- **Slide transitions**: 250-350ms
- **Scale animations**: 200-400ms
- **Page transitions**: 300-500ms
- **Complex staggered**: 400-800ms
- **Loaders/spinners**: 1000-2000ms
