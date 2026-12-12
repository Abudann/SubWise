import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Organic Material 3 Expressive container shapes used across quick actions,
/// badges, and sheet icons.
enum ExpressiveShapeKind {
  squircle,
  circle,
  leaf,
  scallop,
}

/// Tactile Material 3 Expressive icon badge rendered in one of four organic
/// silhouettes ([ExpressiveShapeKind]).
class ExpressiveShapeBadge extends StatelessWidget {
  /// Creates an [ExpressiveShapeBadge].
  const ExpressiveShapeBadge({
    required this.shape,
    required this.backgroundColor,
    required this.child,
    this.size = 52,
    super.key,
  });

  /// Silhouette geometry for this badge.
  final ExpressiveShapeKind shape;

  /// Surface fill color of the shape.
  final Color backgroundColor;

  /// Centered foreground icon or glyph.
  final Widget child;

  /// Square dimension of the badge. Defaults to `52` (>= 48dp touch target).
  final double size;

  @override
  Widget build(BuildContext context) {
    if (shape == ExpressiveShapeKind.scallop) {
      return SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _ScallopPainter(color: backgroundColor),
          child: Center(child: child),
        ),
      );
    }

    final borderRadius = switch (shape) {
      ExpressiveShapeKind.squircle => BorderRadius.circular(size * 0.34),
      ExpressiveShapeKind.circle => BorderRadius.circular(size / 2),
      ExpressiveShapeKind.leaf => BorderRadius.only(
          topLeft: Radius.circular(size * 0.50),
          topRight: Radius.circular(size * 0.50),
          bottomRight: Radius.circular(size * 0.50),
          bottomLeft: Radius.circular(size * 0.16),
        ),
      ExpressiveShapeKind.scallop => BorderRadius.circular(size / 2),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _ScallopPainter extends CustomPainter {
  const _ScallopPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = math.min(cx, cy);
    const petals = 10;
    const waveDepth = 0.085;
    final baseR = outerR * (1 - waveDepth);
    final amp = outerR * waveDepth;

    final path = Path();
    const samples = 120;
    for (var i = 0; i <= samples; i++) {
      final theta = (i / samples) * 2 * math.pi;
      final r = baseR + amp * math.cos(petals * theta);
      final x = cx + r * math.cos(theta);
      final y = cy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ScallopPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
