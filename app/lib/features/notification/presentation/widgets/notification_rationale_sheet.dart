import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/constants/app_colors.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/shared/widgets/expressive_shapes.dart';

class NotificationRationaleSheet extends StatelessWidget {
  const NotificationRationaleSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (BuildContext sheetContext) {
        return const NotificationRationaleSheet();
      },
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
          border: Border(
            top: BorderSide(color: colors.border),
            left: BorderSide(color: colors.border),
            right: BorderSide(color: colors.border),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: ExpressiveShapeBadge(
                  shape: ExpressiveShapeKind.scallop,
                  backgroundColor: Theme.of(context).brightness ==
                          Brightness.dark
                      ? AppColors.darkCoralTint
                      : AppColors.lightCoralBadge,
                  size: 48,
                  child: Icon(
                    LucideIcons.bellRing,
                    color: colors.urgent,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.rationaleTitle,
                style: AppTypography.screenTitle.copyWith(
                  color: colors.textPrimary,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.rationaleBody,
                style: AppTypography.body.copyWith(
                  color: colors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    _RationaleFeatureRow(
                      icon: LucideIcons.clock,
                      iconColor: colors.primary,
                      title: l10n.rationaleFeature1Title,
                      description: l10n.rationaleFeature1Desc,
                      primaryInk: colors.textPrimary,
                      secondaryInk: colors.textSecondary,
                      useTabularTitle: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: colors.border,
                      ),
                    ),
                    _RationaleFeatureRow(
                      icon: LucideIcons.lock,
                      iconColor: colors.primary,
                      title: l10n.rationaleFeature2Title,
                      description: l10n.rationaleFeature2Desc,
                      primaryInk: colors.textPrimary,
                      secondaryInk: colors.textSecondary,
                      useTabularTitle: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: colors.border,
                      ),
                    ),
                    _RationaleFeatureRow(
                      icon: LucideIcons.slidersHorizontal,
                      iconColor: colors.primary,
                      title: l10n.rationaleFeature3Title,
                      description: l10n.rationaleFeature3Desc,
                      primaryInk: colors.textPrimary,
                      secondaryInk: colors.textSecondary,
                      useTabularTitle: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTypography.cardTitle.copyWith(fontSize: 15),
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.rationaleAllow),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textSecondary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTypography.cardTitle.copyWith(fontSize: 14),
                  ),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.rationaleLater),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RationaleFeatureRow extends StatelessWidget {
  const _RationaleFeatureRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.primaryInk,
    required this.secondaryInk,
    required this.useTabularTitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Color primaryInk;
  final Color secondaryInk;
  final bool useTabularTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 20,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.body.copyWith(
                  color: primaryInk,
                  fontWeight: FontWeight.w600,
                  fontFeatures:
                      useTabularTitle ? AppTypography.tabularFeatures : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTypography.caption.copyWith(
                  color: secondaryInk,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
