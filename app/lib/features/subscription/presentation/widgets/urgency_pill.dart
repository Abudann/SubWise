import 'package:flutter/material.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';

/// A compact monospace badge indicating upcoming billing urgency or inactive
/// subscription status.
class UrgencyPill extends StatelessWidget {
  /// Creates an [UrgencyPill] based on the remaining [daysUntilDue].
  ///
  /// Renders nothing when [daysUntilDue] is greater than 3.
  const UrgencyPill({
    required int daysUntilDue,
    super.key,
  })  : _daysUntilDue = daysUntilDue,
        _isInactive = false;

  /// Creates an [UrgencyPill] representing an inactive subscription.
  const UrgencyPill.inactive({super.key})
      : _daysUntilDue = null,
        _isInactive = true;

  final int? _daysUntilDue;
  final bool _isInactive;

  /// Returns `true` when an active subscription with [daysUntilDue] should
  /// display an urgency pill.
  static bool shouldShowForDays(int daysUntilDue) => daysUntilDue <= 3;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    if (_isInactive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
        ),
        child: Text(
          l10n.inactiveBadge,
          maxLines: 1,
          style: AppTypography.monoBadge.copyWith(
            color: colors.textMuted,
          ),
        ),
      );
    }

    final days = _daysUntilDue;
    if (days == null || days > 3) {
      return const SizedBox.shrink();
    }

    final isUrgent = days <= 1;
    final backgroundColor = isUrgent ? colors.urgentTint : colors.warningTint;
    final foregroundColor = isUrgent ? colors.urgent : colors.warning;

    final String label;
    if (days < 0) {
      label = l10n.urgencyOverdue;
    } else if (days == 0) {
      label = l10n.urgencyToday;
    } else if (days == 1) {
      label = l10n.urgencyTomorrow;
    } else {
      label = l10n.urgencyInDays(days);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foregroundColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.monoBadge.copyWith(
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
