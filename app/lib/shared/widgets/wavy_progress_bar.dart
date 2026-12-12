import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Material 3 Expressive sinusoidal wavy progress indicator.
///
/// Renders a smoothly flowing sinusoidal wave for the completed portion
/// ([value] in `0.0..1.0`) followed by a calm straight rounded track for the
/// remaining portion. Uses a GPU-isolated [RepaintBoundary] and painter-level
/// repaint listener (zero per-frame widget rebuilds) while honoring
/// `MediaQuery.disableAnimationsOf(context)`.
class WavyProgressBar extends StatefulWidget {
  /// Creates a [WavyProgressBar].
  const WavyProgressBar({
    required this.value,
    required this.color,
    this.trackColor,
    this.height = 14,
    this.strokeWidth = 2.8,
    this.wavelength = 18,
    this.amplitude = 3.2,
    this.animateWave = true,
    this.wavePeriod = const Duration(milliseconds: 1900),
    this.forceAnimateInTests = false,
    super.key,
  });

  /// Normalized progress in the range `0.0` to `1.0`.
  final double value;

  /// Stroke color of the active sinusoidal wave.
  final Color color;

  /// Optional color of the inactive track segment.
  final Color? trackColor;

  /// Total vertical height reserved for the wave canvas.
  final double height;

  /// Stroke width of the wave and track lines.
  final double strokeWidth;

  /// Horizontal length of one full crest-trough wave cycle in logical pixels.
  final double wavelength;

  /// Half peak-to-peak vertical excursion of the wave.
  final double amplitude;

  /// Whether the sinusoidal wave continuously glides along the active segment.
  final bool animateWave;

  /// Duration for one full wavelength phase shift (`0..2π`).
  final Duration wavePeriod;

  /// Enables continuous ticker execution under widget test bindings when
  /// explicitly testing wave motion with `tester.pump(duration)`.
  final bool forceAnimateInTests;

  @override
  State<WavyProgressBar> createState() => _WavyProgressBarState();
}

class _WavyProgressBarState extends State<WavyProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  bool get _isWidgetTestBinding {
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    return bindingName.contains('Test');
  }

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: widget.wavePeriod,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncWaveMotion();
  }

  @override
  void didUpdateWidget(covariant WavyProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wavePeriod != widget.wavePeriod) {
      _waveController.duration = widget.wavePeriod;
    }
    _syncWaveMotion();
  }

  void _syncWaveMotion() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final shouldRun = widget.animateWave &&
        !reduceMotion &&
        widget.value.clamp(0.0, 1.0) > 0.01 &&
        (!_isWidgetTestBinding || widget.forceAnimateInTests);

    if (shouldRun) {
      if (!_waveController.isAnimating) {
        _waveController.repeat();
      }
    } else if (_waveController.isAnimating) {
      _waveController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clamped = widget.value.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final effectiveTrackColor =
        widget.trackColor ?? widget.color.withValues(alpha: 0.18);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double animatedValue, Widget? _) {
        return RepaintBoundary(
          child: SizedBox(
            width: double.infinity,
            height: widget.height,
            child: CustomPaint(
              painter: _WavyProgressPainter(
                progress: animatedValue,
                phaseAnimation: _waveController,
                color: widget.color,
                trackColor: effectiveTrackColor,
                strokeWidth: widget.strokeWidth,
                wavelength: widget.wavelength,
                amplitude: widget.amplitude,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WavyProgressPainter extends CustomPainter {
  const _WavyProgressPainter({
    required this.progress,
    required this.phaseAnimation,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.wavelength,
    required this.amplitude,
  }) : super(repaint: phaseAnimation);

  final double progress;
  final Animation<double> phaseAnimation;
  final Color color;
  final Color trackColor;
  final double strokeWidth;
  final double wavelength;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    final pad = strokeWidth / 2 + 1;
    final usableWidth = math.max(0, size.width - pad * 2);
    final centerY = size.height / 2;
    final maxAmp = math.min(amplitude, (size.height - strokeWidth) / 2);

    final activeEndX = pad + usableWidth * progress;
    const gap = 5.0;
    final phaseRadians = phaseAnimation.value * 2 * math.pi;

    // 1. Active flowing sinusoidal wave
    if (progress > 0.01) {
      final wavePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final wavePath = Path();
      final span = activeEndX - pad;
      final steps = math.max(12, (span / 1.8).ceil());
      for (var i = 0; i <= steps; i++) {
        final dx = span * (i / steps);
        final x = pad + dx;
        final radians = (dx / wavelength) * 2 * math.pi - phaseRadians;
        final y = centerY - math.sin(radians) * maxAmp;
        if (i == 0) {
          wavePath.moveTo(x, y);
        } else {
          wavePath.lineTo(x, y);
        }
      }
      canvas.drawPath(wavePath, wavePaint);
    }

    // 2. Remaining calm straight track
    final trackStartX = progress > 0.01 ? activeEndX + gap : pad;
    final trackEndX = size.width - pad;
    if (trackEndX > trackStartX + 2) {
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.4, strokeWidth * 1.1)
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(trackStartX, centerY),
        Offset(trackEndX, centerY),
        trackPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavyProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phaseAnimation != phaseAnimation ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.wavelength != wavelength ||
        oldDelegate.amplitude != amplitude;
  }
}
