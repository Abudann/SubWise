import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/services/billing_calculator.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';
import 'package:subwise/shared/widgets/wavy_progress_bar.dart';

/// Interactive "Simulasi Hemat" bottom sheet allowing users to select active
/// subscriptions they might pause or cancel, immediately viewing monthly and
/// annual savings with an optional one-tap pause action.
class SavingsSimulatorSheet extends ConsumerStatefulWidget {
  /// Creates a [SavingsSimulatorSheet].
  const SavingsSimulatorSheet({super.key});

  /// Presents [SavingsSimulatorSheet] as a modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SavingsSimulatorSheet(),
    );
  }

  @override
  ConsumerState<SavingsSimulatorSheet> createState() =>
      _SavingsSimulatorSheetState();
}

class _SavingsSimulatorSheetState extends ConsumerState<SavingsSimulatorSheet> {
  final Set<int> _selectedIds = <int>{};
  bool _isApplying = false;

  Future<void> _pauseSelected(
    BuildContext context, {
    required double savedMonthly,
    required String currencyCode,
  }) async {
    if (_selectedIds.isEmpty || _isApplying) return;
    setState(() => _isApplying = true);
    unawaited(HapticFeedback.mediumImpact());

    final ids = _selectedIds.toList(growable: false);
    final controller =
        ref.read(subscriptionActionControllerProvider.notifier);
    var pausedCount = 0;

    for (final id in ids) {
      final result = await controller.toggleActive(id, isActive: false);
      if (result.isRight()) {
        pausedCount++;
      }
    }

    if (!context.mounted) return;
    final l10n = context.l10n;
    Navigator.of(context).pop();
    if (pausedCount > 0) {
      context.showSnackBar(
        l10n.savingsPausedSnackBar(
          pausedCount,
          savedMonthly.toCurrency(currencyCode: currencyCode),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allSubs = ref.watch(subscriptionsStreamProvider).valueOrNull ??
        const <Subscription>[];
    final primaryCurrency = ref.watch(primaryCurrencyProvider);
    final ratesMap = ref.watch(exchangeRatesMapProvider);

    final activeSubs = allSubs
        .where((s) => s.isActive && s.id != null)
        .map((sub) {
      final monthlyOriginal = BillingCalculator.toMonthlyAmount(
        sub.amount,
        sub.billingCycle,
      );
      final monthlyConverted = convertCurrency(
            amount: monthlyOriginal,
            fromCurrency: sub.currencyCode,
            toCurrency: primaryCurrency,
            ratesToTarget: ratesMap,
          ) ??
          monthlyOriginal;
      return (sub: sub, monthlyConverted: monthlyConverted);
    }).toList()
      ..sort((a, b) => b.monthlyConverted.compareTo(a.monthlyConverted));

    var totalMonthly = 0.0;
    var savedMonthly = 0.0;
    for (final entry in activeSubs) {
      totalMonthly += entry.monthlyConverted;
      if (_selectedIds.contains(entry.sub.id)) {
        savedMonthly += entry.monthlyConverted;
      }
    }
    final savedYearly = savedMonthly * 12;
    final savingsRatio =
        totalMonthly > 0 ? (savedMonthly / totalMonthly).clamp(0.0, 1.0) : 0.0;
    final savingsPct = (savingsRatio * 100).round();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  Text(
                    l10n.savingsTitle,
                    style: AppTypography.screenTitle.copyWith(
                      color: colors.textPrimary,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.savingsSubtitle,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Live Botanical Sage Savings Highlight Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          colors.heroBackground,
                          colors.heroBackgroundEnd,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: colors.heroBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                l10n.savingsPotentialMonthly,
                                style: AppTypography.caption.copyWith(
                                  color: colors.heroForeground
                                      .withValues(alpha: 0.78),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.heroFooter,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.savingsPercentSaved(savingsPct),
                                style: AppTypography.monoBadge.copyWith(
                                  color: colors.heroForeground,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: savedMonthly),
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                value.toCurrency(currencyCode: primaryCurrency),
                                style: AppTypography.heroAmount.copyWith(
                                  color: colors.heroForeground,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.savingsYearlyAndSelected(
                            savedYearly.toCurrency(
                              currencyCode: primaryCurrency,
                            ),
                            _selectedIds.length,
                          ),
                          style: AppTypography.caption.copyWith(
                            color: colors.heroForeground
                                .withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 10),
                        WavyProgressBar(
                          value: savingsRatio,
                          color: colors.primary,
                          trackColor: colors.heroForeground
                              .withValues(alpha: isDark ? 0.22 : 0.14),
                          height: 12,
                          strokeWidth: 2.6,
                          amplitude: 2.6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Selectable Subscriptions List
            Flexible(
              child: activeSubs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.savingsEmpty,
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      itemCount: activeSubs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final entry = activeSubs[index];
                        final sub = entry.sub;
                        final id = sub.id!;
                        final isSelected = _selectedIds.contains(id);

                        return Material(
                          color: isSelected
                              ? colors.primaryContainer.withValues(
                                  alpha: isDark ? 0.55 : 0.65,
                                )
                              : colors.surfaceSubtle.withValues(
                                  alpha: isDark ? 0.50 : 0.42,
                                ),
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () {
                              unawaited(HapticFeedback.selectionClick());
                              setState(() {
                                if (isSelected) {
                                  _selectedIds.remove(id);
                                } else {
                                  _selectedIds.add(id);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? colors.primary
                                      : Colors.transparent,
                                  width: 1.4,
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  SquircleBadge(
                                    brandKey: sub.brandKey,
                                    categoryIcon: sub.categoryIcon,
                                    categoryColor: sub.categoryColor,
                                    customIconPath:
                                        sub.categoryCustomIconPath,
                                    size: 38,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          sub.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.cardTitle
                                              .copyWith(
                                            color: colors.textPrimary,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          '${entry.monthlyConverted.toCurrency(
                                            currencyCode: primaryCurrency,
                                          )}${l10n.perMonthShort}',
                                          style: AppTypography.caption.copyWith(
                                            color: colors.textSecondary,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? colors.primary
                                          : colors.card,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? colors.primary
                                            : colors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: isSelected
                                        ? Icon(
                                            LucideIcons.check,
                                            size: 14,
                                            color: colors.onPrimary,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Sticky Footer Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: <Widget>[
                  if (_selectedIds.isNotEmpty) ...<Widget>[
                    OutlinedButton(
                      onPressed: _isApplying
                          ? null
                          : () {
                              unawaited(HapticFeedback.selectionClick());
                              setState(_selectedIds.clear);
                            },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(80, 48),
                        foregroundColor: colors.textSecondary,
                        side: BorderSide(color: colors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(l10n.savingsReset),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _selectedIds.isEmpty || _isApplying
                          ? null
                          : () => _pauseSelected(
                                context,
                                savedMonthly: savedMonthly,
                                currencyCode: primaryCurrency,
                              ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(LucideIcons.pauseCircle, size: 18),
                      label: Text(
                        _selectedIds.isEmpty
                            ? l10n.savingsSelectPrompt
                            : l10n.savingsPauseAction(_selectedIds.length),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
