import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Custom-painted **Botanical Loop S** brand logo for SubWise.
///
/// Renders the Deep Forest `#2F4A3A` squircle with warm Cream `#F5F0E6`
/// continuous organic S ribbon, Coral `#F28C6B` reminder seed, and Sage
/// `#BFE09E` bottom accent — matching `assets/icons/subwise_logo.svg` with
/// optional animated stroke reveal via [drawProgress].
class SubWiseLogo extends StatelessWidget {
  /// Creates a [SubWiseLogo].
  const SubWiseLogo({
    super.key,
    this.size = 36,
    this.showBackground = true,
    this.lightSurface = false,
    this.drawProgress = 1.0,
    this.borderRadius,
    this.semanticLabel,
  });

  /// Width and height of the square logo badge.
  final double size;

  /// Whether to render the squircle container behind the S ribbon.
  final bool showBackground;

  /// Renders an inverted Botanical Sage `#D8EBC3` squircle with a Deep Forest
  /// `#2F4A3A` ribbon so the mark stays crisp on dark Forest headers.
  final bool lightSurface;

  /// Normalized stroke draw progression (`0.0` .. `1.0`).
  final double drawProgress;

  /// Optional custom corner radius; defaults to squircle ratio (`size * 0.24`).
  final double? borderRadius;

  /// Optional accessibility label; when `null`, internal semantics are omitted.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * (122 / 512));

    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: semanticLabel == null,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _SubWiseLogoPainter(
              showBackground: showBackground,
              lightSurface: lightSurface,
              drawProgress: drawProgress.clamp(0.0, 1.0),
              cornerRadiusRatio: radius / (size > 0 ? size : 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubWiseLogoPainter extends CustomPainter {
  const _SubWiseLogoPainter({
    required this.showBackground,
    required this.lightSurface,
    required this.drawProgress,
    required this.cornerRadiusRatio,
  });

  final bool showBackground;
  final bool lightSurface;
  final double drawProgress;
  final double cornerRadiusRatio;

  static const double _designSize = 512;

  @override
  void paint(Canvas canvas, Size size) {
    final dimension = math.min(size.width, size.height);
    if (dimension <= 0) {
      return;
    }

    final scale = dimension / _designSize;
    canvas
      ..save()
      ..scale(scale, scale);

    final fullRect = Offset.zero & const Size(_designSize, _designSize);
    final outerRadius = _designSize * cornerRadiusRatio;
    final outerRRect = RRect.fromRectAndRadius(
      fullRect,
      Radius.circular(outerRadius),
    );

    if (showBackground) {
      final bgColor =
          lightSurface ? const Color(0xFFD8EBC3) : const Color(0xFF2F4A3A);
      final canopyColor = lightSurface
          ? const Color(0xFFEDF4E4).withValues(alpha: 0.65)
          : const Color(0xFF3D5E4A).withValues(alpha: 0.48);

      canvas
        ..clipRRect(outerRRect)
        ..drawRect(fullRect, Paint()..color = bgColor)
        ..drawCircle(
          const Offset(420, 102),
          160,
          Paint()..color = canopyColor,
        );
    }

    if (drawProgress > 0.001) {
      final sPath = _buildBotanicalSPath();
      final drawnPath = _trimPath(sPath, drawProgress);

      final ribbonPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 56
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color =
            lightSurface ? const Color(0xFF2F4A3A) : const Color(0xFFF5F0E6);
      canvas.drawPath(drawnPath, ribbonPaint);

      // Coral reminder seed (appears smoothly at start of stroke)
      final coralScale = (drawProgress * 2.2).clamp(0.0, 1.0);
      if (coralScale > 0.01) {
        canvas.drawCircle(
          const Offset(347, 159),
          37 * coralScale,
          Paint()
            ..color = lightSurface
                ? const Color(0xFFE06844)
                : const Color(0xFFF28C6B),
        );
      }

      // Sage / Moss accent dot (blooms as the ribbon completes)
      final sageScale = ((drawProgress - 0.65) / 0.35).clamp(0.0, 1.0);
      if (sageScale > 0.01) {
        canvas.drawCircle(
          const Offset(165, 410),
          26 * sageScale,
          Paint()
            ..color = lightSurface
                ? const Color(0xFF2F6B52)
                : const Color(0xFFBFE09E),
        );
      }
    }

    canvas.restore();
  }

  static Path _buildBotanicalSPath() {
    // Scaled cleanly from the approved 180x180 Botanical Loop S geometry
    const k = 512.0 / 180.0;
    return Path()
      ..moveTo(120 * k, 56 * k)
      ..lineTo(76 * k, 56 * k)
      ..cubicTo(58 * k, 56 * k, 48 * k, 66 * k, 48 * k, 79 * k)
      ..cubicTo(48 * k, 92 * k, 58 * k, 100 * k, 76 * k, 100 * k)
      ..lineTo(104 * k, 100 * k)
      ..cubicTo(122 * k, 100 * k, 132 * k, 109 * k, 132 * k, 122 * k)
      ..cubicTo(132 * k, 135 * k, 122 * k, 144 * k, 104 * k, 144 * k)
      ..lineTo(60 * k, 144 * k);
  }

  static Path _trimPath(Path source, double progress) {
    if (progress >= 0.999) {
      return source;
    }
    final result = Path();
    for (final metric in source.computeMetrics()) {
      final length = metric.length * progress;
      if (length > 0) {
        result.addPath(metric.extractPath(0, length), Offset.zero);
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _SubWiseLogoPainter oldDelegate) {
    return oldDelegate.showBackground != showBackground ||
        oldDelegate.lightSurface != lightSurface ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.cornerRadiusRatio != cornerRadiusRatio;
  }
}
