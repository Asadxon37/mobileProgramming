import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  // Spring card (drag and release)
  late final AnimationController _controller = AnimationController.unbounded(vsync: this);
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(Alignment.center);

  // Falling ball: gravity on a bounded controller, then a spring bounce
  late final AnimationController _drop = AnimationController(vsync: this);
  late final AnimationController _bounce = AnimationController.unbounded(vsync: this);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));
    _drop.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        const spring = SpringDescription(mass: 1, stiffness: 200, damping: 6);
        // starts at 0 (the floor), pushed upwards, springs back to 0
        _bounce.animateWith(SpringSimulation(spring, 0, 0, -2.5));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    _bounce.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bounce.stop();
    _bounce.value = 0;
    _drop.value = 0;
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) => _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(padding: EdgeInsets.all(24), child: FlutterLogo(size: 96)),
              ),
            ),
          ),
          Positioned(
            right: 24,
            top: 8,
            bottom: 96,
            width: 40,
            child: AnimatedBuilder(
              animation: Listenable.merge([_drop, _bounce]),
              builder: (context, _) {
                final y = (_drop.value + _bounce.value).clamp(0.0, 1.0).toDouble();
                return Align(
                  alignment: Alignment(0, y * 2 - 1),
                  child: const CircleAvatar(radius: 16, backgroundColor: Colors.deepOrange),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}
