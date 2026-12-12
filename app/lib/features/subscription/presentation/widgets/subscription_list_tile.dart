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

/// A hairline-bordered card displaying a single [Subscription] summary row.
class SubscriptionListTile extends StatelessWidget {
  /// Creates a [SubscriptionListTile].
  const SubscriptionListTile({
    required this.subscription,
    this.onTap,
    super.key,
  });

  /// The subscription rendered by this tile.
  final Subscription subscription;

  /// Optional tap callback. When omitted, navigates to the subscription detail
  /// screen at `/subscription/detail/<id>`.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final showUrgency = !subscription.isActive ||
        UrgencyPill.shouldShowForDays(subscription.daysUntilDue);

    final subtitle =
        '${L10nHelpers.billingCycle(subscription.billingCycle, l10n)}'
        ' · ${subscription.nextBillingDate.toFormattedDate(
          locale: context.dateLocale,
        )}';

    final card = Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.border.withValues(alpha: isDark ? 1.0 : 0.65),
        ),
        boxShadow: colors.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ??
              () {
                unawaited(
                  context.push('/subscription/detail/${subscription.id}'),
                );
              },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      mainAxisSize: MainAxisSize.min,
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
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        subscription.amount.toCurrencyString(
                          currencyCode: subscription.currencyCode,
                        ),
                        maxLines: 1,
                        style: AppTypography.amountRow.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (showUrgency) ...<Widget>[
                        const SizedBox(height: 4),
                        if (!subscription.isActive)
                          const UrgencyPill.inactive()
                        else
                          UrgencyPill(daysUntilDue: subscription.daysUntilDue),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!subscription.isActive) {
      return Opacity(opacity: 0.55, child: card);
    }

    return card;
  }
}
