import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';

/// Metadata describing a single sort option row in [SubscriptionSortSheet].
class _SortOptionItem {
  const _SortOptionItem({
    required this.option,
    required this.title,
    required this.subtitle,
  });

  final SubscriptionSortOption option;
  final String title;
  final String subtitle;
}

/// Modal bottom sheet allowing users to sort subscriptions by due date, price,
/// or alphabetical order (US-13).
class SubscriptionSortSheet extends ConsumerWidget {
  /// Creates a [SubscriptionSortSheet].
  const SubscriptionSortSheet({
    this.selectedOption,
    this.onSelected,
    super.key,
  });

  /// Optional controlled sort value. Falls back to [subscriptionSortProvider].
  final SubscriptionSortOption? selectedOption;

  /// Optional callback invoked when a sort option is selected.
  final ValueChanged<SubscriptionSortOption>? onSelected;

  /// Presents [SubscriptionSortSheet] as a zero-elevation modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      isScrollControlled: true,
      builder: (_) => const SubscriptionSortSheet(),
    );
  }

  void _handleSelect(
    BuildContext context,
    WidgetRef ref,
    SubscriptionSortOption option,
  ) {
    unawaited(HapticFeedback.selectionClick());
    if (onSelected != null) {
      onSelected!(option);
    } else {
      ref.read(subscriptionSortProvider.notifier).state = option;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final currentOption = selectedOption ?? ref.watch(subscriptionSortProvider);
    final options = <_SortOptionItem>[
      _SortOptionItem(
        option: SubscriptionSortOption.nearestDue,
        title: l10n.sortNearestDueTitle,
        subtitle: l10n.sortNearestDueSubtitle,
      ),
      _SortOptionItem(
        option: SubscriptionSortOption.highestPrice,
        title: l10n.sortHighestPriceTitle,
        subtitle: l10n.sortHighestPriceSubtitle,
      ),
      _SortOptionItem(
        option: SubscriptionSortOption.lowestPrice,
        title: l10n.sortLowestPriceTitle,
        subtitle: l10n.sortLowestPriceSubtitle,
      ),
      _SortOptionItem(
        option: SubscriptionSortOption.nameAz,
        title: l10n.sortNameAzTitle,
        subtitle: l10n.sortNameAzSubtitle,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: colors.border),
          left: BorderSide(color: colors.border),
          right: BorderSide(color: colors.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
                l10n.sortTitle,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              for (int index = 0; index < options.length; index++) ...<Widget>[
                _SortRadioTile(
                  item: options[index],
                  isSelected: currentOption == options[index].option,
                  onTap: () => _handleSelect(
                    context,
                    ref,
                    options[index].option,
                  ),
                ),
                if (index < options.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SortRadioTile extends StatelessWidget {
  const _SortRadioTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _SortOptionItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primaryContainer.withValues(alpha: 0.4)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colors.primary : colors.border,
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                LucideIcons.circleCheck,
                color: colors.primary,
                size: 20,
              )
            else
              Icon(
                LucideIcons.circle,
                color: colors.border,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
