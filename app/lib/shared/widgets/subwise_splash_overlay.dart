import 'dart:async';

import 'package:flutter/material.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/shared/widgets/subwise_logo.dart';

/// Branded Botanical Forest launch intro overlay displaying the animated
/// **Botanical Loop S** mark and fading smoothly into the underlying app.
///
/// Uses a single finite [AnimationController] with zero pending timers so
/// accessibility reduced-motion preferences and widget tests settle cleanly.
class SubWiseSplashOverlay extends StatefulWidget {
  /// Creates a [SubWiseSplashOverlay].
  const SubWiseSplashOverlay({
    required this.child,
    super.key,
    this.enabled = true,
  });

  /// Underlying application tree revealed after the splash sequence completes.
  final Widget child;

  /// Enables or disables the startup splash transition.
  final bool enabled;

  @override
  State<SubWiseSplashOverlay> createState() => _SubWiseSplashOverlayState();
}

class _SubWiseSplashOverlayState extends State<SubWiseSplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _badgeOpacity;
  late final Animation<double> _badgeScale;
  late final Animation<double> _strokeProgress;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _exitScale;

  bool _started = false;
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _badgeOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.24, curve: Curves.easeOutCubic),
    );
    _badgeScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.28, curve: Curves.easeOutCubic),
      ),
    );
    _strokeProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.56, curve: Curves.easeInOutCubic),
    );
    _wordmarkOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.64, curve: Curves.easeOutCubic),
    );
    _wordmarkSlide = Tween<Offset>(
      begin: const Offset(0, 10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.38, 0.64, curve: Curves.easeOutCubic),
      ),
    );
    _exitOpacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.76, 1, curve: Curves.easeInOutCubic),
      ),
    );
    _exitScale = Tween<double>(begin: 1, end: 1.03).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.76, 1, curve: Curves.easeOutCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _isDone = true;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!widget.enabled || disableAnimations) {
      _isDone = true;
      return;
    }
    unawaited(_controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDone || !widget.enabled) {
      return widget.child;
    }

    return Stack(
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final isExiting = _controller.value >= 0.76;
              return IgnorePointer(
                ignoring: isExiting,
                child: Opacity(
                  opacity: _exitOpacity.value.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: _exitScale.value,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Color(0xFF2F4A3A),
                      ),
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            top: -80,
                            right: -60,
                            child: Container(
                              width: 240,
                              height: 240,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF3D5E4A)
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -90,
                            left: -70,
                            child: Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF28C6B)
                                    .withValues(alpha: 0.14),
                              ),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Opacity(
                                  opacity: _badgeOpacity.value,
                                  child: Transform.scale(
                                    scale: _badgeScale.value,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F0E6)
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(28),
                                      ),
                                      child: SubWiseLogo(
                                        size: 92,
                                        drawProgress: _strokeProgress.value,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Opacity(
                                  opacity: _wordmarkOpacity.value,
                                  child: Transform.translate(
                                    offset: _wordmarkSlide.value,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          'SubWise',
                                          style: AppTypography.screenTitle
                                              .copyWith(
                                            fontSize: 27,
                                            color: const Color(0xFFF5F0E6),
                                            letterSpacing: -0.6,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          context.l10n.splashTagline,
                                          style:
                                              AppTypography.caption.copyWith(
                                            color: const Color(0xFFD8EBC3),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
