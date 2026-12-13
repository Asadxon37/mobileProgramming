import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: Stack(
          children: [
            CustomPaint(
              painter: WavePainter(_controller, Colors.teal),
              child: const SizedBox.expand(),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 0.75),
                      duration: const Duration(milliseconds: 1500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => SizedBox(
                        width: 120,
                        height: 120,
                        child: CustomPaint(
                          painter: RingPainter(value),
                          child: Center(
                            child: Text(
                              '${(value * 100).round()}%',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 120,
                      height: 32,
                      child: CustomPaint(painter: DotsPainter(_controller, Colors.teal)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
