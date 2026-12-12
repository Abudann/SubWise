import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/dashboard/domain/models/dashboard_view_state.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

/// Interactive Botanical Donut Chart & structured icon legend displaying
/// overall category spend composition on the Dashboard.
///
/// Every slice displays its percentage directly around the ring so the full
/// 100% breakdown is readable at a glance. Tapping any slice or legend row
/// smoothly highlights that category, zooms its stats into the center, and
/// dims other categories; tapping again returns to the overall total.
class CategorySpendBar extends StatefulWidget {
  /// Creates a [CategorySpendBar].
  const CategorySpendBar({
    required this.items,
    this.currencyCode = 'IDR',
    this.onManageCategories,
    super.key,
  });

  /// Ordered list of category spend breakdowns.
  final List<CategorySpendItem> items;

  /// Currency code used to format compact monthly amounts.
  final String currencyCode;

  /// Optional callback when tapping the "Atur" button.
  final VoidCallback? onManageCategories;

  @override
  State<CategorySpendBar> createState() => _CategorySpendBarState();
}

class _CategorySpendBarState extends State<CategorySpendBar> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant CategorySpendBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.items.length) {
      _selectedIndex = null;
    }
  }

  void _toggleSelection(int? index) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      if (index == null || _selectedIndex == index) {
        _selectedIndex = null;
      } else {
        _selectedIndex = index;
      }
    });
  }

  String _formatPercentage(double percentage) {
    if (percentage > 0 && percentage < 1) {
      return '<1%';
    }
    return '${percentage.round()}%';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final router = GoRouter.maybeOf(context);
    final items = widget.items;

    final totalMonthly = items.fold<double>(
      0,
      (sum, item) => sum + item.monthlyAmount,
    );

    final slices = items.map((item) {
      final raw = SquircleBadge.resolveColor(item.colorHex, colors.primary);
      final fg = SquircleBadge.readableForegroundFor(raw, brightness);
      final tint = SquircleBadge.softTintFor(raw, brightness);
      return _DonutSliceData(
        item: item,
        color: fg,
        tint: tint,
        pctLabel: _formatPercentage(item.percentage),
      );
    }).toList(growable: false);

    final activeIdx =
        _selectedIndex != null && _selectedIndex! < slices.length
            ? _selectedIndex
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.categoryAllocationTitle,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: widget.onManageCategories ??
                  (router != null ? () => router.go('/categories') : null),
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                minimumSize: const Size(48, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.manage,
                style: AppTypography.caption.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.border.withValues(alpha: isDark ? 1.0 : 0.85),
            ),
            boxShadow: colors.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _InteractiveBotanicalDonut(
                slices: slices,
                selectedIndex: activeIdx,
                totalMonthly: totalMonthly,
                currencyCode: widget.currencyCode,
                onSelectIndex: _toggleSelection,
              ),
              const SizedBox(height: 4),
              Text(
                activeIdx != null
                    ? l10n.donutTapToReset
                    : l10n.donutTapToFocus,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: colors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                thickness: 1,
                color: colors.border.withValues(alpha: isDark ? 0.7 : 0.6),
              ),
              const SizedBox(height: 10),
              ...slices.asMap().entries.map((entry) {
                final idx = entry.key;
                final slice = entry.value;
                final isSelected = activeIdx == idx;
                final isDimmed = activeIdx != null && !isSelected;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: idx == slices.length - 1 ? 0 : 6,
                  ),
                  child: _CategoryLegendRow(
                    slice: slice,
                    currencyCode: widget.currencyCode,
                    isSelected: isSelected,
                    isDimmed: isDimmed,
                    onTap: () => _toggleSelection(idx),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutSliceData {
  const _DonutSliceData({
    required this.item,
    required this.color,
    required this.tint,
    required this.pctLabel,
  });

  final CategorySpendItem item;
  final Color color;
  final Color tint;
  final String pctLabel;
}

class _SliceArcGeometry {
  const _SliceArcGeometry({
    required this.index,
    required this.startAngle,
    required this.sweepAngle,
    required this.midAngle,
  });

  final int index;
  final double startAngle;
  final double sweepAngle;
  final double midAngle;
}

class _InteractiveBotanicalDonut extends StatelessWidget {
  const _InteractiveBotanicalDonut({
    required this.slices,
    required this.selectedIndex,
    required this.totalMonthly,
    required this.currencyCode,
    required this.onSelectIndex,
  });

  final List<_DonutSliceData> slices;
  final int? selectedIndex;
  final double totalMonthly;
  final String currencyCode;
  final ValueChanged<int?> onSelectIndex;

  static const double _stageHeight = 204;
  static const double _ringRadius = 56;
  static const double _strokeWidth = 18;

  List<_SliceArcGeometry> _computeGeometry() {
    final totalPct = slices.fold<double>(
      0,
      (sum, s) => sum + math.max(0, s.item.percentage),
    );
    final safeTotal = totalPct > 0 ? totalPct : 100.0;
    const fullCircle = 2 * math.pi;

    var cursor = -math.pi / 2;
    final geometries = <_SliceArcGeometry>[];
    for (var i = 0; i < slices.length; i++) {
      final fraction = (math.max(0, slices[i].item.percentage)) / safeTotal;
      final sweep = fraction * fullCircle;
      geometries.add(
        _SliceArcGeometry(
          index: i,
          startAngle: cursor,
          sweepAngle: sweep,
          midAngle: cursor + sweep / 2,
        ),
      );
      cursor += sweep;
    }
    return geometries;
  }

  /// Gently separates callout badge angles when adjacent tiny slices are too
  /// close together so floating percentage pills never collide.
  List<double> _computePillAngles(List<_SliceArcGeometry> geometries) {
    if (geometries.length <= 1) {
      return <double>[-math.pi / 4];
    }
    final angles = geometries.map((g) => g.midAngle).toList();
    const minSeparation = 0.44; // ~25 degrees
    for (var pass = 0; pass < 4; pass++) {
      for (var i = 0; i < angles.length; i++) {
        final next = (i + 1) % angles.length;
        var diff = angles[next] - angles[i];
        if (next == 0) diff += 2 * math.pi;
        if (diff < minSeparation) {
          final nudge = (minSeparation - diff) / 2;
          angles[i] -= nudge;
          angles[next] += nudge;
        }
      }
    }
    return angles;
  }

  void _handleTap(
    TapUpDetails details,
    Size stageSize,
    List<_SliceArcGeometry> geometries,
  ) {
    final cx = stageSize.width / 2;
    final cy = stageSize.height / 2;
    final dx = details.localPosition.dx - cx;
    final dy = details.localPosition.dy - cy;
    final dist = math.sqrt(dx * dx + dy * dy);

    // Tapping inside center hole resets selection back to overall view.
    if (dist < _ringRadius - 18) {
      if (selectedIndex != null) {
        onSelectIndex(null);
      }
      return;
    }

    // Outside interactive ring area.
    if (dist > _ringRadius + 34) {
      return;
    }

    var angle = math.atan2(dy, dx);
    if (angle < -math.pi / 2) {
      angle += 2 * math.pi;
    }

    for (final geo in geometries) {
      if (angle >= geo.startAngle && angle <= geo.startAngle + geo.sweepAngle) {
        onSelectIndex(geo.index);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final geometries = _computeGeometry();
    final pillAngles = _computePillAngles(geometries);

    return SizedBox(
      width: double.infinity,
      height: _stageHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stageWidth = constraints.maxWidth;
          final cx = stageWidth / 2;
          const cy = _stageHeight / 2;
          final stageSize = Size(stageWidth, _stageHeight);

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (details) => _handleTap(details, stageSize, geometries),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                // 1. Animated Rounded-Gap Donut Ring
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, reveal, _) {
                    return RepaintBoundary(
                      child: CustomPaint(
                        size: stageSize,
                        painter: _BotanicalDonutPainter(
                          slices: slices,
                          geometries: geometries,
                          selectedIndex: selectedIndex,
                          revealProgress: reveal,
                          radius: _ringRadius,
                          strokeWidth: _strokeWidth,
                          isDark: isDark,
                        ),
                      ),
                    );
                  },
                ),

                // 2. Center Summary (Overall Total OR Focused Slice)
                SizedBox(
                  width: 88,
                  child: AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: selectedIndex != null
                        ? _FocusedDonutCenter(
                            key: ValueKey<int>(selectedIndex!),
                            slice: slices[selectedIndex!],
                            currencyCode: currencyCode,
                          )
                        : _DefaultDonutCenter(
                            key: const ValueKey<String>('overall'),
                            totalMonthly: totalMonthly,
                            categoryCount: slices.length,
                            currencyCode: currencyCode,
                          ),
                  ),
                ),

                // 3. Floating % Callout Pills on EVERY Slice
                ...List<Widget>.generate(slices.length, (index) {
                  final slice = slices[index];
                  final angle = pillAngles[index];
                  final isSel = selectedIndex == index;
                  final isDimmed = selectedIndex != null && !isSel;
                  final pillRadius =
                      isSel ? _ringRadius + 24.0 : _ringRadius + 21.0;
                  final px = cx + pillRadius * math.cos(angle);
                  final py = cy + pillRadius * math.sin(angle);
                  const pillW = 44.0;
                  const pillH = 22.0;
                  final maxLeft = math.max<double>(2, stageWidth - pillW - 2);
                  final clampedLeft = (px - pillW / 2).clamp(2.0, maxLeft);
                  final clampedTop =
                      (py - pillH / 2).clamp(2.0, _stageHeight - pillH - 2);

                  return AnimatedPositioned(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    left: clampedLeft,
                    top: clampedTop,
                    child: GestureDetector(
                      onTap: () => onSelectIndex(index),
                      child: AnimatedOpacity(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        opacity: isDimmed ? (isDark ? 0.72 : 0.56) : 1.0,
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          constraints: const BoxConstraints(
                            minWidth: pillW,
                            minHeight: pillH,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSel
                                ? slice.color
                                : (isDark
                                    ? Color.alphaBlend(
                                        slice.color.withValues(alpha: 0.24),
                                        colors.surfaceSubtle,
                                      )
                                    : slice.tint),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSel
                                  ? colors.card
                                  : (isDark
                                      ? Color.alphaBlend(
                                          slice.color.withValues(alpha: 0.45),
                                          colors.card,
                                        )
                                      : colors.card),
                              width: isDark && !isSel ? 1.5 : 2,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: colors.cardShadow.withValues(
                                  alpha: isDark ? 0.45 : 0.14,
                                ),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            slice.pctLabel,
                            maxLines: 1,
                            style: AppTypography.monoBadge.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isSel
                                  ? (isDark
                                      ? colors.canvas
                                      : colors.onPrimary)
                                  : slice.color,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DefaultDonutCenter extends StatelessWidget {
  const _DefaultDonutCenter({
    required this.totalMonthly,
    required this.categoryCount,
    required this.currencyCode,
    super.key,
  });

  final double totalMonthly;
  final int categoryCount;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            totalMonthly.toCompactCurrency(currencyCode: currencyCode),
            maxLines: 1,
            style: AppTypography.amountRow.copyWith(
              color: colors.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          context.l10n.donutCategoryCount(categoryCount),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(
            color: colors.textSecondary,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}

class _FocusedDonutCenter extends StatelessWidget {
  const _FocusedDonutCenter({
    required this.slice,
    required this.currencyCode,
    super.key,
  });

  final _DonutSliceData slice;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            slice.pctLabel,
            maxLines: 1,
            style: AppTypography.heroAmount.copyWith(
              color: slice.color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          L10nHelpers.categoryName(slice.item.name, context.l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            color: colors.textPrimary,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            slice.item.monthlyAmount.toCompactCurrency(
              currencyCode: currencyCode,
            ),
            maxLines: 1,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 9.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _BotanicalDonutPainter extends CustomPainter {
  const _BotanicalDonutPainter({
    required this.slices,
    required this.geometries,
    required this.selectedIndex,
    required this.revealProgress,
    required this.radius,
    required this.strokeWidth,
    required this.isDark,
  });

  final List<_DonutSliceData> slices;
  final List<_SliceArcGeometry> geometries;
  final int? selectedIndex;
  final double revealProgress;
  final double radius;
  final double strokeWidth;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Single 100% category -> clean continuous circle without gap clipping.
    if (slices.length == 1) {
      final isSel = selectedIndex == 0;
      final r = isSel ? radius + 3.0 : radius;
      final sw = isSel ? strokeWidth + 2.5 : strokeWidth;
      final paint = Paint()
        ..color = slices.first.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round;

      final sweep = 2 * math.pi * revealProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2,
        sweep,
        false,
        paint,
      );
      return;
    }

    final capAngle = math.asin((strokeWidth / 2) / radius);
    final halfGap = capAngle + 0.045;

    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final geo = geometries[i];
      final isSel = selectedIndex == i;
      final isDimmed = selectedIndex != null && !isSel;

      final r = isSel ? radius + 3.5 : radius;
      final sw = isSel ? strokeWidth + 2.5 : strokeWidth;

      final paint = Paint()
        ..color = isDimmed
            ? slice.color.withValues(alpha: isDark ? 0.38 : 0.28)
            : slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round;

      final scaledSweep = geo.sweepAngle * revealProgress;
      if (scaledSweep <= 0.01) continue;

      final effectiveGap = math.min(halfGap, scaledSweep * 0.42);
      final drawStart = geo.startAngle + effectiveGap;
      final drawSweep = math.max(0.015, scaledSweep - effectiveGap * 2);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        drawStart,
        drawSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BotanicalDonutPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.revealProgress != revealProgress ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.isDark != isDark;
  }
}

class _CategoryLegendRow extends StatelessWidget {
  const _CategoryLegendRow({
    required this.slice,
    required this.currencyCode,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  final _DonutSliceData slice;
  final String currencyCode;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final item = slice.item;
    final subtitle = item.subscriptionCount > 0
        ? l10n.donutServiceCount(item.subscriptionCount)
        : l10n.categoryFallbackLabel;
    final amountLabel =
        item.monthlyAmount.toCompactCurrency(currencyCode: currencyCode);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: isDimmed ? (isDark ? 0.62 : 0.52) : 1.0,
      child: Material(
        color: isSelected
            ? slice.tint.withValues(alpha: isDark ? 0.65 : 0.85)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: <Widget>[
                  SquircleBadge(
                    categoryIcon: item.iconName ?? item.name,
                    categoryColor: item.colorHex,
                    customIconPath: item.customIconPath,
                    isCircular: true,
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          L10nHelpers.categoryName(item.name, l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: colors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? slice.color : slice.tint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      slice.pctLabel,
                      style: AppTypography.monoBadge.copyWith(
                        fontSize: 10.5,
                        color: isSelected
                            ? (isDark ? colors.canvas : colors.onPrimary)
                            : slice.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 92),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        amountLabel,
                        maxLines: 1,
                        style: AppTypography.amountRow.copyWith(
                          color: colors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
