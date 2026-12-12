import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/constants/app_colors.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/features/settings/domain/services/subscription_csv_exporter.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/shared/widgets/expressive_shapes.dart';

/// Destination picker bottom sheet shown when tapping the Dashboard "Ekspor"
/// quick action, letting the user choose whether to share the CSV file, save
/// it to a device folder, or copy CSV text directly to the clipboard.
class ExportCsvSheet extends ConsumerStatefulWidget {
  /// Creates an [ExportCsvSheet].
  const ExportCsvSheet({super.key});

  /// Presents [ExportCsvSheet] as a modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ExportCsvSheet(),
    );
  }

  @override
  ConsumerState<ExportCsvSheet> createState() => _ExportCsvSheetState();
}

class _ExportCsvSheetState extends ConsumerState<ExportCsvSheet> {
  bool _isBusy = false;

  Future<void> _runShare(List<Subscription> subscriptions) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    unawaited(HapticFeedback.selectionClick());

    try {
      final outcome = await SubscriptionCsvExporter.exportAndShare(
        subscriptions: subscriptions,
        sharePlus: ref.read(sharePlusProvider),
        languageCode: ref.read(appLanguageProvider),
      );
      if (!mounted) return;
      final l10n = context.l10n;
      Navigator.of(context).pop();
      if (outcome.status == CsvExportStatus.saved &&
          outcome.savedPath != null) {
        context.showSnackBar(l10n.exportSavedSnackBar(outcome.savedPath!));
      }
    } catch (_) {
      if (!mounted) return;
      context.showSnackBar(
        context.l10n.exportShareError,
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _runSave(List<Subscription> subscriptions) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    unawaited(HapticFeedback.selectionClick());

    try {
      final outcome = await SubscriptionCsvExporter.saveToDevice(
        subscriptions: subscriptions,
        languageCode: ref.read(appLanguageProvider),
      );
      if (!mounted) return;
      if (outcome.status == CsvExportStatus.cancelled) {
        return;
      }
      final l10n = context.l10n;
      Navigator.of(context).pop();
      if (outcome.savedPath != null) {
        context.showSnackBar(l10n.exportSavedSnackBar(outcome.savedPath!));
      }
    } catch (_) {
      if (!mounted) return;
      context.showSnackBar(
        context.l10n.exportSaveError,
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _runCopy(List<Subscription> subscriptions) async {
    if (_isBusy) return;
    unawaited(HapticFeedback.mediumImpact());
    final csv = SubscriptionCsvExporter.buildCsv(
      subscriptions,
      languageCode: ref.read(appLanguageProvider),
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    final l10n = context.l10n;
    Navigator.of(context).pop();
    context.showSnackBar(l10n.exportCopiedSnackBar(subscriptions.length));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subscriptions = ref.watch(subscriptionsStreamProvider).valueOrNull ??
        const <Subscription>[];
    final fileName = SubscriptionCsvExporter.defaultFileName();

    return Container(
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                      LucideIcons.download,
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
                          l10n.exportTitle,
                          style: AppTypography.screenTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: 19,
                          ),
                        ),
                        Text(
                          l10n.exportSubtitle(subscriptions.length, fileName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (subscriptions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.exportEmpty,
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                )
              else ...<Widget>[
                _ExportOptionTile(
                  icon: LucideIcons.share2,
                  iconBg: colors.primary,
                  iconFg: colors.onPrimary,
                  title: l10n.exportShareTitle,
                  subtitle: l10n.exportShareSubtitle,
                  isBusy: _isBusy,
                  onTap: () => unawaited(_runShare(subscriptions)),
                ),
                const SizedBox(height: 10),
                _ExportOptionTile(
                  icon: LucideIcons.folderDown,
                  iconBg: colors.primaryContainer,
                  iconFg: colors.primary,
                  title: l10n.exportSaveTitle,
                  subtitle: l10n.exportSaveSubtitle,
                  isBusy: _isBusy,
                  onTap: () => unawaited(_runSave(subscriptions)),
                ),
                const SizedBox(height: 10),
                _ExportOptionTile(
                  icon: LucideIcons.copy,
                  iconBg:
                      isDark ? AppColors.darkSkyTint : AppColors.lightSkyTint,
                  iconFg: isDark ? AppColors.darkSkyFg : AppColors.lightSkyFg,
                  title: l10n.exportCopyTitle,
                  subtitle: l10n.exportCopySubtitle,
                  isBusy: _isBusy,
                  onTap: () => unawaited(_runCopy(subscriptions)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportOptionTile extends StatelessWidget {
  const _ExportOptionTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.isBusy,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: colors.surfaceSubtle.withValues(alpha: isDark ? 0.55 : 0.45),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: isBusy ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 19, color: iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTypography.cardTitle.copyWith(
                        color: colors.textPrimary,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
