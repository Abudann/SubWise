import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/date_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';
import 'package:subwise/features/subscription/presentation/widgets/urgency_pill.dart';

/// Editorial list section displaying up to 5 soonest upcoming subscription
/// bills.
class UpcomingBillsSection extends StatelessWidget {
  /// Creates an [UpcomingBillsSection].
  const UpcomingBillsSection({
    required this.upcomingBills,
    super.key,
  });

  /// Upcoming active subscriptions ordered by next billing date ascending.
  final List<Subscription> upcomingBills;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final visibleBills = upcomingBills.take(5).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.upcomingBillsTitle,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                GoRouter.maybeOf(context)?.go('/subscriptions');
              },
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
                l10n.seeAll,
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
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
            ),
            boxShadow: colors.softShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: visibleBills.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: Text(
                      l10n.upcomingBillsEmpty,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  )
                : Column(
                    children: _buildBillRows(context, visibleBills, colors),
                  ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBillRows(
    BuildContext context,
    List<Subscription> bills,
    SubWiseColors colors,
  ) {
    final children = <Widget>[];
    for (var index = 0; index < bills.length; index++) {
      if (index > 0) {
        children.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 68,
            endIndent: 16,
            color: colors.border.withValues(alpha: 0.75),
          ),
        );
      }

      final subscription = bills[index];
      children.add(
        _UpcomingBillRow(
          subscription: subscription,
          onTap: () {
            final router = GoRouter.maybeOf(context);
            if (router != null) {
              unawaited(
                router.push('/subscription/detail/${subscription.id}'),
              );
            }
          },
        ),
      );
    }
    return children;
  }
}

class _UpcomingBillRow extends StatelessWidget {
  const _UpcomingBillRow({
    required this.subscription,
    required this.onTap,
  });

  final Subscription subscription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: <Widget>[
            SquircleBadge(
              brandKey: subscription.brandKey,
              categoryIcon: subscription.categoryIcon,
              categoryColor: subscription.categoryColor,
              customIconPath: subscription.categoryCustomIconPath,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    subscription.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _formatSubtitle(
                      context,
                      subscription.categoryName,
                      subscription.nextBillingDate,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      subscription.amount.toCurrencyString(
                        currencyCode: subscription.currencyCode,
                      ),
                      style: AppTypography.amountRow.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (UrgencyPill.shouldShowForDays(
                    subscription.daysUntilDue,
                  )) ...<Widget>[
                    const SizedBox(height: 4),
                    UrgencyPill(daysUntilDue: subscription.daysUntilDue),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSubtitle(
    BuildContext context,
    String? categoryName,
    DateTime nextBillingDate,
  ) {
    final formattedDate =
        nextBillingDate.toShortDate(locale: context.dateLocale);
    if (categoryName != null && categoryName.isNotEmpty) {
      final displayCategory = L10nHelpers.categoryName(
        categoryName,
        context.l10n,
      );
      return '$displayCategory · $formattedDate';
    }
    return formattedDate;
  }
}
