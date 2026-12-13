import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Three dots that grow and shrink one after another.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final radius =
          6 + 4 * math.sin((progress.value + i / 3) * 2 * math.pi); // 2..10
      final center = Offset(size.width / 4 * (i + 1), size.height / 2);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
