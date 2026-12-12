import 'package:flutter/material.dart';

/// Decorative Botanical backdrop rendered behind the top portion of
/// [DashboardScreen]:
///
/// - **Light Mode (Opsi A — Botanical Curved Header):** Deep Forest Green
///   (`#2F4A3A -> #1E3327`) curved backdrop spanning seamlessly from the
///   Forest AppBar down behind the upper half of the Hero Card, creating
///   layered fintech depth while scrolling smoothly with content.
/// - **Dark Mode (Opsi B — Dark Subtle Organic Wash):** Calm Deep Moss mist
///   (`#1E3427 -> #15251C -> #111C16`) with soft canopy circles and delicate
///   Sage organic contour arcs (zero harsh neon glow).
class DashboardBackdrop extends StatelessWidget {
  /// Creates a [DashboardBackdrop].
  const DashboardBackdrop({
    required this.isDark,
    this.compact = false,
    super.key,
  });

  /// Whether the active theme is Dark Mode.
  final bool isDark;

  /// Uses a shorter curve height for Empty/Loading/Error states.
  final bool compact;

  /// Seamless top color shared with the Dashboard AppBar.
  static Color appBarColor({required bool isDark}) {
    return isDark ? const Color(0xFF1E3427) : const Color(0xFF2F4A3A);
  }

  @override
  Widget build(BuildContext context) {
    final height = isDark
        ? (compact ? 220.0 : 340.0)
        : (compact ? 72.0 : 152.0);

    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(
            painter: isDark
                ? const _DarkOrganicWashPainter()
                : _LightCurvedForestPainter(compact: compact),
          ),
        ),
      ),
    );
  }
}

class _LightCurvedForestPainter extends CustomPainter {
  const _LightCurvedForestPainter({required this.compact});

  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sideY = compact ? h * 0.56 : h * 0.72;
    final controlY = compact ? h * 1.10 : h * 1.14;

    final curvePath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, sideY)
      ..quadraticBezierTo(w * 0.5, controlY, 0, sideY)
      ..close();

    final gradientPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF2F4A3A),
          Color(0xFF1E3327),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas
      ..save()
      ..clipPath(curvePath)
      ..drawRect(Rect.fromLTWH(0, 0, w, h), gradientPaint)
      // Subtle botanical canopy circle top-right
      ..drawCircle(
        Offset(w * 0.90, -16),
        compact ? 72 : 108,
        Paint()..color = const Color(0xFF3D5E4A).withValues(alpha: 0.36),
      )
      // Soft sage ambient accent bottom-left
      ..drawCircle(
        Offset(w * 0.08, h * 0.84),
        compact ? 54 : 84,
        Paint()..color = const Color(0xFFBFE09E).withValues(alpha: 0.09),
      );

    // Delicate organic botanical contour arc
    final contour = Path()
      ..moveTo(-20, h * 0.62)
      ..quadraticBezierTo(w * 0.32, h * 0.30, w * 0.64, h * 0.68)
      ..quadraticBezierTo(w * 0.84, h * 0.90, w + 20, h * 0.50);

    canvas
      ..drawPath(
        contour,
        Paint()
          ..color = const Color(0xFFBFE09E).withValues(alpha: 0.13)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _LightCurvedForestPainter oldDelegate) {
    return oldDelegate.compact != compact;
  }
}

class _DarkOrganicWashPainter extends CustomPainter {
  const _DarkOrganicWashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final washPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: <double>[0, 0.55, 1],
        colors: <Color>[
          Color(0xFF1E3427),
          Color(0xFF15251C),
          Color(0x00111C16),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, w, h))
      ..drawRect(Rect.fromLTWH(0, 0, w, h), washPaint)
      // Calm deep-moss canopy silhouette top-right (non-neon)
      ..drawCircle(
        Offset(w * 0.90, 8),
        136,
        Paint()..color = const Color(0xFF2F4A3A).withValues(alpha: 0.36),
      )
      // Subtle warm terracotta undertone left-mid
      ..drawCircle(
        Offset(w * 0.06, h * 0.44),
        90,
        Paint()..color = const Color(0xFFF28C6B).withValues(alpha: 0.055),
      );

    // Two ultra-delicate botanical contour curves
    final arc1 = Path()
      ..moveTo(-12, h * 0.24)
      ..quadraticBezierTo(w * 0.36, h * 0.08, w * 0.68, h * 0.30)
      ..quadraticBezierTo(w * 0.88, h * 0.42, w + 18, h * 0.18);

    final arc2 = Path()
      ..moveTo(-12, h * 0.39)
      ..quadraticBezierTo(w * 0.40, h * 0.22, w * 0.72, h * 0.44)
      ..quadraticBezierTo(w * 0.90, h * 0.56, w + 18, h * 0.34);

    canvas
      ..drawPath(
        arc1,
        Paint()
          ..color = const Color(0xFFBFE09E).withValues(alpha: 0.075)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      )
      ..drawPath(
        arc2,
        Paint()
          ..color = const Color(0xFFBFE09E).withValues(alpha: 0.045)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _DarkOrganicWashPainter oldDelegate) => false;
}
