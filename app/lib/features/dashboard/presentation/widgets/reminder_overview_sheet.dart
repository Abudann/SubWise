import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/date_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';
import 'package:subwise/shared/widgets/expressive_shapes.dart';

/// Quick reminder overview bottom sheet letting users update the default
/// reminder lead time and toggle notifications per active subscription.
class ReminderOverviewSheet extends ConsumerWidget {
  /// Creates a [ReminderOverviewSheet].
  const ReminderOverviewSheet({super.key});

  /// Presents [ReminderOverviewSheet] as a modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ReminderOverviewSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final dateLocale = context.dateLocale;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultDays = ref.watch(defaultReminderDaysProvider);
    final allSubs = ref.watch(subscriptionsStreamProvider).valueOrNull ??
        const <Subscription>[];
    final activeSubs = allSubs.where((s) => s.isActive).toList()
      ..sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
    final enabledCount = activeSubs.where((s) => s.notifyEnabled).length;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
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
                  Row(
                    children: <Widget>[
                      ExpressiveShapeBadge(
                        shape: ExpressiveShapeKind.scallop,
                        backgroundColor: colors.accentCoralTint,
                        size: 46,
                        child: Icon(
                          LucideIcons.bellRing,
                          size: 20,
                          color: colors.accentCoral,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.remindersTitle,
                              style: AppTypography.screenTitle.copyWith(
                                color: colors.textPrimary,
                                fontSize: 19,
                              ),
                            ),
                            Text(
                              l10n.remindersActiveSummary(
                                enabledCount,
                                activeSubs.length,
                              ),
                              style: AppTypography.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Default Reminder Lead Time Selector
                  Text(
                    l10n.remindersDefaultLabel,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: DefaultReminderDaysNotifier.allowedDays
                        .map((days) {
                      final isSelected = days == defaultDays;
                      return ChoiceChip(
                        label: Text(L10nHelpers.reminderChip(days, l10n)),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: colors.primary,
                        backgroundColor: colors.surfaceSubtle,
                        labelStyle: AppTypography.monoBadge.copyWith(
                          color: isSelected
                              ? colors.onPrimary
                              : colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                          side: BorderSide(
                            color: isSelected
                                ? colors.primary
                                : colors.border,
                          ),
                        ),
                        onSelected: (_) {
                          unawaited(HapticFeedback.selectionClick());
                          unawaited(
                            ref
                                .read(defaultReminderDaysProvider.notifier)
                                .setDays(days),
                          );
                        },
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.remindersStatusSection,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Per-Subscription Reminder Switches
            Flexible(
              child: activeSubs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.remindersEmpty,
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: activeSubs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final sub = activeSubs[index];
                        final leadLabel = L10nHelpers.reminderChip(
                          sub.notifyDaysBefore,
                          l10n,
                        );
                        final dueText = sub.nextBillingDate
                            .toShortDate(locale: dateLocale);

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle.withValues(
                              alpha: isDark ? 0.50 : 0.42,
                            ),
                            borderRadius: BorderRadius.circular(16),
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
                                      sub.notifyEnabled
                                          ? l10n.remindersDueMeta(
                                              leadLabel,
                                              dueText,
                                            )
                                          : l10n.remindersOff,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption.copyWith(
                                        color: sub.notifyEnabled
                                            ? colors.textSecondary
                                            : colors.textMuted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: sub.notifyEnabled,
                                onChanged: (enabled) {
                                  unawaited(HapticFeedback.selectionClick());
                                  unawaited(
                                    ref
                                        .read(
                                          subscriptionActionControllerProvider
                                              .notifier,
                                        )
                                        .updateSubscription(
                                          sub.copyWith(notifyEnabled: enabled),
                                        ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
