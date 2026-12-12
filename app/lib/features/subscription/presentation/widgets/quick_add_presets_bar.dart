import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/subscription/domain/entities/subscription_preset.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

/// A horizontal scrollable strip of popular Indonesian and global subscription
/// presets for rapid one-tap form pre-filling.
class QuickAddPresetsBar extends StatelessWidget {
  /// Creates a [QuickAddPresetsBar].
  const QuickAddPresetsBar({
    required this.onPresetSelected,
    this.selectedBrandKey,
    this.presets = SubscriptionPreset.popular,
    super.key,
  });

  /// Callback invoked when the user taps a preset chip.
  final ValueChanged<SubscriptionPreset> onPresetSelected;

  /// Optional active brand key used to visually highlight the selected preset.
  final String? selectedBrandKey;

  /// List of presets displayed in the bar. Defaults to
  /// [SubscriptionPreset.popular].
  final List<SubscriptionPreset> presets;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            context.l10n.quickAddHeader,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              final preset = presets[index];
              final isSelected = selectedBrandKey != null &&
                  selectedBrandKey == preset.brandKey;

              return _PresetChip(
                preset: preset,
                isSelected: isSelected,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  onPresetSelected(preset);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  final SubscriptionPreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Material(
      color: isSelected
          ? colors.primaryContainer.withValues(alpha: 0.6)
          : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? colors.primary : colors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SquircleBadge(
                brandKey: preset.brandKey,
                monogram: preset.monogram,
                size: 32,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    preset.name,
                    maxLines: 1,
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preset.defaultAmount.toCurrencyString(
                      currencyCode: preset.currencyCode,
                    ),
                    maxLines: 1,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
