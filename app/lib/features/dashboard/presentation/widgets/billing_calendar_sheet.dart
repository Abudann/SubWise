import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/services/billing_calculator.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

/// Computes a map of day-of-month (`1..31`) to active [Subscription]s billed
/// on that day within the specified [year] and [month].
Map<int, List<Subscription>> billingScheduleForMonth(
  List<Subscription> subscriptions, {
  required int year,
  required int month,
}) {
  final monthStart = DateTime(year, month);
  final monthEnd = DateTime(year, month + 1, 0);
  final result = <int, List<Subscription>>{};

  for (final sub in subscriptions) {
    if (!sub.isActive) continue;
    final startDay = DateTime(
      sub.startDate.year,
      sub.startDate.month,
      sub.startDate.day,
    );
    if (startDay.isAfter(monthEnd)) continue;

    switch (sub.billingCycle) {
      case BillingCycle.monthly:
        final due = BillingCalculator.clampedDate(
          year,
          month,
          sub.billingAnchor,
        );
        if (!due.isBefore(startDay)) {
          result.putIfAbsent(due.day, () => <Subscription>[]).add(sub);
        }
      case BillingCycle.yearly:
        if (month == sub.startDate.month) {
          final due = BillingCalculator.clampedDate(
            year,
            month,
            sub.billingAnchor,
          );
          if (!due.isBefore(startDay)) {
            result.putIfAbsent(due.day, () => <Subscription>[]).add(sub);
          }
        }
      case BillingCycle.weekly:
        var cursor = DateTime(
          sub.nextBillingDate.year,
          sub.nextBillingDate.month,
          sub.nextBillingDate.day,
        );
        while (cursor.isAfter(monthStart)) {
          cursor = cursor.subtract(const Duration(days: 7));
        }
        while (cursor.isBefore(monthStart)) {
          cursor = cursor.add(const Duration(days: 7));
        }
        while (!cursor.isAfter(monthEnd)) {
          if (!cursor.isBefore(startDay)) {
            result.putIfAbsent(cursor.day, () => <Subscription>[]).add(sub);
          }
          cursor = cursor.add(const Duration(days: 7));
        }
    }
  }

  return result;
}

/// Interactive monthly billing calendar bottom sheet marking every subscription
/// due date and summarizing daily/monthly cash outflow.
class BillingCalendarSheet extends ConsumerStatefulWidget {
  /// Creates a [BillingCalendarSheet].
  const BillingCalendarSheet({super.key});

  /// Presents [BillingCalendarSheet] as a modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BillingCalendarSheet(),
    );
  }

  @override
  ConsumerState<BillingCalendarSheet> createState() =>
      _BillingCalendarSheetState();
}

class _BillingCalendarSheetState extends ConsumerState<BillingCalendarSheet> {
  late DateTime _displayedMonth;
  int? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month);
  }

  void _shiftMonth(int delta) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
      _selectedDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final dateLocale = context.dateLocale;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dayHeaders = <String>[
      l10n.calendarWeekdayMon,
      l10n.calendarWeekdayTue,
      l10n.calendarWeekdayWed,
      l10n.calendarWeekdayThu,
      l10n.calendarWeekdayFri,
      l10n.calendarWeekdaySat,
      l10n.calendarWeekdaySun,
    ];
    final allSubs = ref.watch(subscriptionsStreamProvider).valueOrNull ??
        const <Subscription>[];
    final primaryCurrency = ref.watch(primaryCurrencyProvider);
    final ratesMap = ref.watch(exchangeRatesMapProvider);

    final schedule = billingScheduleForMonth(
      allSubs,
      year: _displayedMonth.year,
      month: _displayedMonth.month,
    );

    final now = DateTime.now();
    final isCurrentMonth =
        _displayedMonth.year == now.year && _displayedMonth.month == now.month;
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final firstWeekdayOffset =
        DateTime(_displayedMonth.year, _displayedMonth.month).weekday - 1;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final monthLabel =
        DateFormat('MMMM yyyy', dateLocale).format(_displayedMonth);
    final shortMonth = DateFormat('MMM', dateLocale).format(_displayedMonth);

    // Flatten bills for selected day or entire displayed month.
    final visibleEntries = <({int day, Subscription sub})>[];
    final sortedDays = schedule.keys.toList()..sort();
    for (final day in sortedDays) {
      if (_selectedDay != null && day != _selectedDay) continue;
      for (final sub in schedule[day]!) {
        visibleEntries.add((day: day, sub: sub));
      }
    }

    var visibleTotal = 0.0;
    for (final item in visibleEntries) {
      final converted = convertCurrency(
            amount: item.sub.amount,
            fromCurrency: item.sub.currencyCode,
            toCurrency: primaryCurrency,
            ratesToTarget: ratesMap,
          ) ??
          item.sub.amount;
      visibleTotal += converted;
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Sheet Header + Month Switcher
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.calendarTitle,
                          style: AppTypography.screenTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          monthLabel,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _shiftMonth(-1),
                    tooltip: l10n.calendarPrevMonth,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surfaceSubtle,
                      foregroundColor: colors.textPrimary,
                    ),
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _shiftMonth(1),
                    tooltip: l10n.calendarNextMonth,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surfaceSubtle,
                      foregroundColor: colors.textPrimary,
                    ),
                    icon: const Icon(LucideIcons.chevronRight, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Weekday Headers
              Row(
                children: dayHeaders
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: AppTypography.caption.copyWith(
                              color: colors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
              const SizedBox(height: 8),

              // Calendar Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalCells,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemBuilder: (context, index) {
                  if (index < firstWeekdayOffset) {
                    return const SizedBox.shrink();
                  }
                  final day = index - firstWeekdayOffset + 1;
                  final billsOnDay = schedule[day];
                  final hasBills =
                      billsOnDay != null && billsOnDay.isNotEmpty;
                  final isToday = isCurrentMonth && day == now.day;
                  final isSelected = _selectedDay == day;

                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: hasBills
                        ? l10n.calendarDaySemanticBills(day, billsOnDay.length)
                        : l10n.calendarDaySemantic(day),
                    child: InkWell(
                      onTap: () {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() {
                          _selectedDay = isSelected ? null : day;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary
                              : hasBills
                                  ? colors.accentCoralTint
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: isToday && !isSelected
                              ? Border.all(
                                  color: colors.primary,
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              '$day',
                              style: AppTypography.caption.copyWith(
                                color: isSelected
                                    ? colors.onPrimary
                                    : hasBills
                                        ? colors.accentCoral
                                        : colors.textPrimary,
                                fontWeight: isSelected || hasBills || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 12.5,
                              ),
                            ),
                            if (hasBills) ...<Widget>[
                              const SizedBox(height: 2),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List<Widget>.generate(
                                  billsOnDay.length.clamp(1, 3),
                                  (_) => Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? colors.onPrimary
                                          : colors.accentCoral,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Summary Strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.heroBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _selectedDay != null
                                ? l10n.calendarSelectedDate(
                                    _selectedDay!,
                                    shortMonth,
                                  )
                                : l10n.calendarMonthTotal(monthLabel),
                            style: AppTypography.caption.copyWith(
                              color: colors.heroForeground
                                  .withValues(alpha: 0.78),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            visibleTotal.toCurrency(
                              currencyCode: primaryCurrency,
                            ),
                            style: AppTypography.amountRow.copyWith(
                              color: colors.heroForeground,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_selectedDay != null)
                      TextButton(
                        onPressed: () {
                          unawaited(HapticFeedback.selectionClick());
                          setState(() => _selectedDay = null);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: colors.primary,
                          backgroundColor: colors.card,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Text(
                          l10n.calendarAll,
                          style: AppTypography.caption.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.heroFooter,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.calendarBillCount(visibleEntries.length),
                          style: AppTypography.caption.copyWith(
                            color: colors.heroForeground,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Bills List
              if (visibleEntries.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    _selectedDay != null
                        ? l10n.calendarEmptyDay(_selectedDay!, shortMonth)
                        : l10n.calendarEmptyMonth,
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                )
              else
                ...visibleEntries.map((item) {
                  final sub = item.sub;
                  final router = GoRouter.maybeOf(context);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: colors.surfaceSubtle.withValues(
                        alpha: isDark ? 0.55 : 0.45,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: sub.id != null && router != null
                            ? () {
                                Navigator.of(context).pop();
                                unawaited(
                                  router.push('/subscription/detail/${sub.id}'),
                                );
                              }
                            : null,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: <Widget>[
                              SquircleBadge(
                                brandKey: sub.brandKey,
                                categoryIcon: sub.categoryIcon,
                                categoryColor: sub.categoryColor,
                                customIconPath: sub.categoryCustomIconPath,
                                size: 38,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      sub.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.cardTitle.copyWith(
                                        color: colors.textPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${item.day} $shortMonth · '
                                      '${L10nHelpers.billingCycle(
                                        sub.billingCycle,
                                        l10n,
                                      )}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption.copyWith(
                                        color: colors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                sub.amount.toCurrency(
                                  currencyCode: sub.currencyCode,
                                ),
                                style: AppTypography.amountRow.copyWith(
                                  color: colors.textPrimary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
