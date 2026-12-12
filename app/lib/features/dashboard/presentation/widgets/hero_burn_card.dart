import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/date_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/dashboard/domain/models/dashboard_view_state.dart';
import 'package:subwise/shared/widgets/wavy_progress_bar.dart';

/// Material 3 Expressive Botanical Hero card highlighting monthly or yearly
/// subscription burn, real-time month cycle wavy progression, and the soonest
/// upcoming bill footer strip.
class HeroBurnCard extends StatefulWidget {
  /// Creates a [HeroBurnCard].
  const HeroBurnCard({
    required this.state,
    super.key,
  });

  /// Current computed dashboard view state.
  final DashboardViewState state;

  @override
  State<HeroBurnCard> createState() => _HeroBurnCardState();
}

class _HeroBurnCardState extends State<HeroBurnCard> {
  bool _showYearly = false;

  void _setShowYearly({required bool yearly}) {
    if (_showYearly == yearly) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() => _showYearly = yearly);
  }

  double _monthCycleProgress(DateTime now) {
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    if (daysInMonth <= 0) return 0.5;
    return (now.day / daysInMonth).clamp(0.08, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final state = widget.state;
    final nextBill = state.nextImmediateBill;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final cycleProgress = _monthCycleProgress(now);

    final monthlyFormatted = state.totalMonthlyBurn.toCurrencyString(
      currencyCode: state.primaryCurrency,
    );
    final yearlyFormatted = state.totalYearlyBurn.toCurrencyString(
      currencyCode: state.primaryCurrency,
    );
    final targetAmount =
        _showYearly ? state.totalYearlyBurn : state.totalMonthlyBurn;
    final activeCountLabel = l10n.heroActiveSubscriptions(state.activeCount);
    final cycleLabel = l10n.heroCycleDay(now.day, daysInMonth);
    final nextBillLabel = nextBill != null
        ? l10n.heroNextBill(
            nextBill.name,
            L10nHelpers.relativeDays(
              nextBill.nextBillingDate.daysFromNow,
              l10n,
            ),
          )
        : l10n.heroNoUpcoming;

    final subtleInk = isDark
        ? colors.heroForeground.withValues(alpha: 0.78)
        : colors.primary.withValues(alpha: 0.85);
    final waveColor = isDark ? colors.primary : colors.primary;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.heroBackground,
            colors.heroBackgroundEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.heroBorder),
        boxShadow: colors.heroShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: Material(
          color: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _showYearly
                                    ? l10n.heroYearlyTitle
                                    : l10n.heroMonthlyTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: subtleInk,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: <Widget>[
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: colors.accentCoral,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      activeCountLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.monoBadge.copyWith(
                                        color: subtleInk,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _PeriodTogglePill(
                          showYearly: _showYearly,
                          reduceMotion: reduceMotion,
                          isDark: isDark,
                          colors: colors,
                          onSelectMonthly: () => _setShowYearly(yearly: false),
                          onSelectYearly: () => _setShowYearly(yearly: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: targetAmount),
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        double animatedValue,
                        Widget? _,
                      ) {
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            animatedValue.toCurrencyString(
                              currencyCode: state.primaryCurrency,
                            ),
                            style: AppTypography.heroAmount.copyWith(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: colors.heroForeground,
                              letterSpacing: -0.8,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _showYearly
                                ? l10n.heroAvgPerMonth(monthlyFormatted)
                                : l10n.heroEstPerYear(yearlyFormatted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: subtleInk,
                              fontFeatures: AppTypography.tabularFeatures,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          cycleLabel,
                          style: AppTypography.monoBadge.copyWith(
                            color: waveColor,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      label: l10n.heroCycleSemantic(cycleLabel),
                      child: WavyProgressBar(
                        value: cycleProgress,
                        color: waveColor,
                        trackColor: waveColor.withValues(alpha: 0.18),
                      ),
                    ),
                    if (state.hasForeignCurrency &&
                        (state.isStaleRates ||
                            state.hasUnconvertedCurrency)) ...<Widget>[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(
                            alpha: isDark ? 0.16 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              LucideIcons.cloudOff,
                              size: 13,
                              color: colors.heroForeground,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                state.hasUnconvertedCurrency
                                    ? l10n.heroPartialRatesUnavailable
                                    : l10n.heroOfflineRates,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.monoBadge.copyWith(
                                  color: colors.heroForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.heroFooter,
                ),
                child: InkWell(
                  onTap: nextBill != null
                      ? () => unawaited(
                            context.push(
                              '/subscription/detail/${nextBill.id}',
                            ),
                          )
                      : null,
                  splashColor: colors.primary.withValues(alpha: 0.10),
                  highlightColor: colors.primary.withValues(alpha: 0.06),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: colors.accentCoral,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            nextBillLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: colors.heroForeground,
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTypography.tabularFeatures,
                            ),
                          ),
                        ),
                        if (nextBill != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 17,
                            color: subtleInk,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodTogglePill extends StatelessWidget {
  const _PeriodTogglePill({
    required this.showYearly,
    required this.reduceMotion,
    required this.isDark,
    required this.colors,
    required this.onSelectMonthly,
    required this.onSelectYearly,
  });

  final bool showYearly;
  final bool reduceMotion;
  final bool isDark;
  final SubWiseColors colors;
  final VoidCallback onSelectMonthly;
  final VoidCallback onSelectYearly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trackColor = isDark
        ? colors.canvas.withValues(alpha: 0.45)
        : colors.primary.withValues(alpha: 0.12);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ToggleSegment(
            label: l10n.heroToggleMonth,
            semanticLabel: l10n.heroToggleMonthSemantic,
            isSelected: !showYearly,
            reduceMotion: reduceMotion,
            colors: colors,
            onTap: onSelectMonthly,
          ),
          _ToggleSegment(
            label: l10n.heroToggleYear,
            semanticLabel: l10n.heroToggleYearSemantic,
            isSelected: showYearly,
            reduceMotion: reduceMotion,
            colors: colors,
            onTap: onSelectYearly,
          ),
        ],
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.semanticLabel,
    required this.isSelected,
    required this.reduceMotion,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool isSelected;
  final bool reduceMotion;
  final SubWiseColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: AppTypography.monoBadge.copyWith(
              color: isSelected
                  ? colors.onPrimary
                  : colors.heroForeground.withValues(alpha: 0.78),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
