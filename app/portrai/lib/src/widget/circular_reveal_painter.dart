import 'dart:math';

import 'package:flutter/material.dart';

/// Paints a circle that grows from [origin] until it covers the canvas.
class CircularRevealPainter extends CustomPainter {
  const CircularRevealPainter({
    required this.color,
    required this.progress,
    this.origin,
  });

  final Color color;

  /// 0 draws nothing, 1 covers the whole canvas.
  final double progress;

  /// The center of the circle, or the center of the canvas when null.
  final Offset? origin;

  @override
  void paint(Canvas canvas, Size size) {
    final center = origin ?? size.center(Offset.zero);
    final farthestCorner = Offset(
      max(center.dx, size.width - center.dx),
      max(center.dy, size.height - center.dy),
    );
    canvas.drawCircle(
      center,
      farthestCorner.distance * progress,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant CircularRevealPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.progress != progress ||
        oldDelegate.origin != origin;
  }
}
