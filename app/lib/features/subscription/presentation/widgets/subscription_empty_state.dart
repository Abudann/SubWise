import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';

/// Clean editorial empty state widget for subscription list.
class SubscriptionEmptyState extends StatelessWidget {
  const SubscriptionEmptyState({
    this.isSearch = false,
    this.onActionPressed,
    super.key,
  });

  final bool isSearch;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.border),
              ),
              child: Icon(
                isSearch ? LucideIcons.searchX : LucideIcons.layers,
                size: 30,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isSearch ? l10n.notFoundTitle : l10n.emptyTitle,
              textAlign: TextAlign.center,
              style: AppTypography.screenTitle.copyWith(
                color: colors.textPrimary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isSearch ? l10n.notFoundSubtitle : l10n.emptySubtitle,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: colors.textSecondary,
                fontSize: 13.5,
              ),
            ),
            if (onActionPressed != null) ...<Widget>[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onActionPressed,
                style: OutlinedButton.styleFrom(
                  elevation: 0,
                  side: BorderSide(color: colors.primary),
                  backgroundColor: colors.card,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(
                  isSearch ? LucideIcons.rotateCcw : LucideIcons.plus,
                  size: 18,
                  color: colors.primary,
                ),
                label: Text(
                  isSearch ? l10n.resetSearch : l10n.addSubscription,
                  style: AppTypography.caption.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
