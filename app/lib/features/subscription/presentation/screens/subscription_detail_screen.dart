import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/date_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';
import 'package:subwise/features/subscription/presentation/widgets/urgency_pill.dart';

/// Detail screen displaying full billing equivalents, status controls,
/// metadata, and edit/delete actions for a single subscription (US-03, US-04, US-15).
class SubscriptionDetailScreen extends ConsumerWidget {
  const SubscriptionDetailScreen({
    required this.subscriptionId,
    super.key,
  });

  final int subscriptionId;

  Future<void> _handleToggleActive(
    BuildContext context,
    WidgetRef ref,
    Subscription subscription,
    bool isActive,
  ) async {
    unawaited(HapticFeedback.selectionClick());
    final controller = ref.read(subscriptionActionControllerProvider.notifier);
    final result = await controller.toggleActive(
      subscription.id!,
      isActive: isActive,
    );

    if (!context.mounted) return;
    final l10n = context.l10n;

    result.fold(
      (failure) => context.showSnackBar(
        l10n.toggleStatusError(failure.message),
        isError: true,
      ),
      (_) => context.showSnackBar(
        isActive ? l10n.subscriptionActivated : l10n.subscriptionPaused,
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    Subscription subscription,
  ) async {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border),
        ),
        title: Text(
          l10n.deleteTitle,
          style: AppTypography.screenTitle.copyWith(
            color: colors.textPrimary,
            fontSize: 18,
          ),
        ),
        content: Text(
          l10n.deleteConfirmMessage(subscription.name),
          style: AppTypography.body.copyWith(
            color: colors.textSecondary,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l10n.cancel,
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              elevation: 0,
              backgroundColor: colors.urgent,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n.deleteAction,
              style: AppTypography.caption.copyWith(
                color: Theme.of(ctx).colorScheme.onError,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;

    unawaited(HapticFeedback.mediumImpact());
    final controller = ref.read(subscriptionActionControllerProvider.notifier);
    final result = await controller.deleteSubscription(subscription.id!);

    if (!context.mounted) return;
    final currentL10n = context.l10n;

    result.fold(
      (failure) => context.showSnackBar(
        currentL10n.deleteError(failure.message),
        isError: true,
      ),
      (_) {
        context
          ..showSnackBar(currentL10n.deletedSuccess)
          ..pop();
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final dateLocale = context.dateLocale;
    final subscription = ref.watch(subscriptionDetailProvider(subscriptionId));

    if (subscription == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.subscriptionNotFound,
                style: AppTypography.body.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.pop(),
                child: Text(l10n.goBack),
              ),
            ],
          ),
        ),
      );
    }

    final isUrgent = subscription.isUrgent;
    final displayCategory = subscription.categoryName != null
        ? L10nHelpers.categoryName(subscription.categoryName!, l10n)
        : l10n.uncategorized;

    return Scaffold(
      appBar: AppBar(
        title: Text(subscription.name),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.pencil, size: 20),
            tooltip: l10n.editSubscription,
            onPressed: () {
              context.push('/subscription/edit/$subscriptionId');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: <Widget>[
            // 1. Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colors.border.withValues(alpha: isDark ? 1.0 : 0.65),
                ),
                boxShadow: colors.softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SquircleBadge(
                        brandKey: subscription.brandKey,
                        categoryIcon: subscription.categoryIcon,
                        categoryColor: subscription.categoryColor,
                        customIconPath: subscription.categoryCustomIconPath,
                        size: 48,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subscription.name,
                              style: AppTypography.screenTitle.copyWith(
                                color: colors.textPrimary,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              displayCategory,
                              style: AppTypography.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!subscription.isActive)
                        const UrgencyPill.inactive()
                      else if (isUrgent)
                        UrgencyPill(daysUntilDue: subscription.daysUntilDue),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            subscription.amount.toCurrencyString(
                              currencyCode: subscription.currencyCode,
                            ),
                            style: AppTypography.heroAmount.copyWith(
                              color: colors.textPrimary,
                              fontSize: 28,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        L10nHelpers.billingCycleUnit(
                          subscription.billingCycle,
                          l10n,
                        ),
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Active Status Switch Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colors.border.withValues(alpha: isDark ? 1.0 : 0.65),
                ),
                boxShadow: colors.softShadow,
              ),
              child: Row(
                children: [
                  Icon(
                    subscription.isActive
                        ? LucideIcons.circlePause
                        : LucideIcons.circlePlay,
                    size: 20,
                    color: subscription.isActive
                        ? colors.textSecondary
                        : colors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subscription.isActive
                              ? l10n.statusActiveTitle
                              : l10n.statusPausedTitle,
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          subscription.isActive
                              ? l10n.statusActiveSubtitle
                              : l10n.statusPausedSubtitle,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: subscription.isActive,
                    activeColor: colors.primary,
                    onChanged: (val) => _handleToggleActive(
                      context,
                      ref,
                      subscription,
                      val,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Normalized Monthly / Yearly Cost Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colors.border.withValues(alpha: isDark ? 1.0 : 0.65),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.monthlyEquivalent,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subscription.monthlyAmount.toCurrencyString(
                            currencyCode: subscription.currencyCode,
                          ),
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: colors.border,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yearlyEquivalent,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subscription.yearlyAmount.toCurrencyString(
                            currencyCode: subscription.currencyCode,
                          ),
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Details Metadata Card
            Container(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colors.border.withValues(alpha: isDark ? 1.0 : 0.65),
                ),
                boxShadow: colors.softShadow,
              ),
              child: Column(
                children: [
                  _DetailRow(
                    label: l10n.categoryLabel,
                    value: displayCategory,
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colors.border.withValues(alpha: 0.7),
                  ),
                  _DetailRow(
                    label: l10n.billingCycle,
                    value: L10nHelpers.billingCycle(
                      subscription.billingCycle,
                      l10n,
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colors.border.withValues(alpha: 0.7),
                  ),
                  _DetailRow(
                    label: l10n.startDate,
                    value: subscription.startDate.toFormattedDate(
                      locale: dateLocale,
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colors.border.withValues(alpha: 0.7),
                  ),
                  _DetailRow(
                    label: l10n.billingDate,
                    value: '${subscription.nextBillingDate.toFormattedDate(
                      locale: dateLocale,
                    )} '
                        '(${L10nHelpers.countdownText(
                      subscription.daysUntilDue,
                      l10n,
                    )})',
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colors.border.withValues(alpha: 0.7),
                  ),
                  _DetailRow(
                    label: l10n.reminderLabel,
                    value: subscription.notifyEnabled
                        ? (subscription.notifyDaysBefore == 0
                            ? l10n.reminderActiveSameDay
                            : l10n.reminderActiveDaysBefore(
                                subscription.notifyDaysBefore,
                              ))
                        : l10n.reminderOff,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Notes Card (if present)
            if (subscription.notes != null &&
                subscription.notes!.trim().isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.border.withValues(alpha: isDark ? 1.0 : 0.65),
                  ),
                  boxShadow: colors.softShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notesLabel,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subscription.notes!,
                      style: AppTypography.body.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 6. Delete Destructive Button
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _confirmAndDelete(context, ref, subscription),
              style: OutlinedButton.styleFrom(
                elevation: 0,
                side: BorderSide(color: colors.urgent.withValues(alpha: 0.30)),
                backgroundColor: colors.urgentTint,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(
                LucideIcons.trash2,
                color: colors.urgent,
                size: 18,
              ),
              label: Text(
                l10n.deleteSubscription,
                style: AppTypography.cardTitle.copyWith(
                  color: colors.urgent,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.caption.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
