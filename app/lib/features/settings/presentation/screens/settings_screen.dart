import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/utils/external_link_launcher.dart';
import 'package:subwise/features/currency/domain/repositories/currency_repository.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/notification/presentation/widgets/notification_rationale_sheet.dart';
import 'package:subwise/features/settings/domain/services/subscription_csv_exporter.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/l10n/generated/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const String _supportUrl = 'https://lynk.id/abudan';
  static const String _sourceCodeUrl = 'https://github.com/Abudann/SubWise';

  bool _notificationGranted = false;
  bool _isCheckingPermission = true;
  bool _isExporting = false;
  bool _isDeletingAll = false;

  Future<void> _openExternalLink(String url) async {
    unawaited(HapticFeedback.selectionClick());
    final opened = await ExternalLinkLauncher.openUrl(url);
    if (!opened && mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        _showEditorialSnackBar(context.l10n.settingsLinkCopied(url));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadNotificationPermission();
  }

  Future<void> _loadNotificationPermission() async {
    final granted = await ref.read(notificationServiceProvider).hasPermission();
    if (!mounted) return;
    setState(() {
      _notificationGranted = granted;
      _isCheckingPermission = false;
    });
  }

  void _showEditorialSnackBar(
    String message, {
    bool isDestructive = false,
  }) {
    if (!mounted) return;
    final colors = context.subwiseColors;
    final onErrorColor = Theme.of(context).colorScheme.onError;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: Duration(milliseconds: isDestructive ? 3200 : 2200),
          dismissDirection: DismissDirection.horizontal,
          elevation: 0,
          backgroundColor: isDestructive ? colors.urgent : colors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isDestructive ? colors.urgent : colors.border,
            ),
          ),
          content: Text(
            message,
            style: AppTypography.caption.copyWith(
              color: isDestructive ? onErrorColor : colors.canvas,
              fontSize: 13,
            ),
          ),
        ),
      );
  }

  Future<void> _handleRefreshRates() async {
    final result = await ref
        .read(currencyRefreshControllerProvider.notifier)
        .forceRefresh();

    if (!mounted) return;
    final l10n = context.l10n;
    result.fold(
      (failure) => _showEditorialSnackBar(
        failure.message,
        isDestructive: true,
      ),
      (ratesResult) {
        if (ratesResult.isStale) {
          _showEditorialSnackBar(l10n.settingsRatesStale);
        } else {
          _showEditorialSnackBar(l10n.settingsRatesRefreshed);
        }
      },
    );
  }

  Future<void> _handleLanguageChange(String code) async {
    await ref.read(appLanguageProvider.notifier).setLanguage(code);
    final notif = ref.read(notificationServiceProvider);
    if (await notif.hasPermission()) {
      final subs =
          ref.read(subscriptionsStreamProvider).valueOrNull ?? const [];
      await notif.rescheduleAll(subs);
    }
    if (!mounted) return;
    final nextL10n = lookupAppLocalizations(Locale(code));
    _showEditorialSnackBar(nextL10n.settingsLanguageChanged);
  }

  Future<void> _showCurrencyPickerSheet(String currentCurrency) async {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: l10n.settingsCurrencySheetTitle,
          subtitle: l10n.settingsCurrencySheetSubtitle,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: supportedCurrencies.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              thickness: 1,
              color: colors.border,
            ),
            itemBuilder: (BuildContext context, int index) {
              final code = supportedCurrencies[index];
              final name = L10nHelpers.currencyName(code, l10n);
              final isSelected = code == currentCurrency;
              return InkWell(
                onTap: () => Navigator.of(sheetContext).pop(code),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primaryContainer
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? colors.primary : colors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          code,
                          style: AppTypography.monoBadge.copyWith(
                            color: isSelected
                                ? colors.primary
                                : colors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          name,
                          style: AppTypography.body.copyWith(
                            color: colors.textPrimary,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          LucideIcons.check,
                          size: 18,
                          color: colors.primary,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (selected != null && selected != currentCurrency) {
      await ref.read(primaryCurrencyProvider.notifier).setCurrency(selected);
      if (mounted) {
        _showEditorialSnackBar(context.l10n.settingsCurrencyChanged(selected));
      }
    }
  }

  Future<void> _showReminderDaysSheet(int currentDays) async {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: l10n.settingsReminderSheetTitle,
          subtitle: l10n.settingsReminderSheetSubtitle,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: DefaultReminderDaysNotifier.allowedDays.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              thickness: 1,
              color: colors.border,
            ),
            itemBuilder: (BuildContext context, int index) {
              final days = DefaultReminderDaysNotifier.allowedDays[index];
              final isSelected = days == currentDays;
              final label = L10nHelpers.reminderChip(days, l10n);
              final detail = L10nHelpers.reminderDetail(days, l10n);

              return InkWell(
                onTap: () => Navigator.of(sheetContext).pop(days),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              label,
                              style: AppTypography.body.copyWith(
                                color: colors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontFeatures: AppTypography.tabularFeatures,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              detail,
                              style: AppTypography.caption.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          LucideIcons.check,
                          size: 18,
                          color: colors.primary,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (selected != null && selected != currentDays) {
      await ref.read(defaultReminderDaysProvider.notifier).setDays(selected);
      if (mounted) {
        _showEditorialSnackBar(
          context.l10n.settingsDefaultReminderChanged(
            L10nHelpers.reminderChip(selected, context.l10n),
          ),
        );
      }
    }
  }

  Future<void> _handleNotificationPermissionTap() async {
    final notificationService = ref.read(notificationServiceProvider);
    final currentGranted = await notificationService.hasPermission();

    if (currentGranted) {
      final subs =
          ref.read(subscriptionsStreamProvider).valueOrNull ?? const [];
      await notificationService.rescheduleAll(subs);
      if (!mounted) return;
      setState(() => _notificationGranted = true);
      _showEditorialSnackBar(context.l10n.settingsNotificationSynced);
      return;
    }

    if (!mounted) return;
    final userAgreed = await NotificationRationaleSheet.show(context);
    await ref.read(notificationRationaleShownProvider.notifier).markShown();

    if (!userAgreed || !mounted) {
      return;
    }

    final granted = await notificationService.requestPermission();
    if (!mounted) return;

    setState(() => _notificationGranted = granted);

    if (granted) {
      final subs =
          ref.read(subscriptionsStreamProvider).valueOrNull ?? const [];
      await notificationService.rescheduleAll(subs);
      if (mounted) {
        _showEditorialSnackBar(context.l10n.settingsNotificationEnabled);
      }
    } else {
      _showEditorialSnackBar(
        context.l10n.settingsNotificationDenied,
        isDestructive: true,
      );
    }
  }

  Future<void> _handleExportCsv() async {
    if (_isExporting) return;
    final l10n = context.l10n;

    final subscriptions =
        ref.read(subscriptionsStreamProvider).valueOrNull ??
            const <Subscription>[];
    if (subscriptions.isEmpty) {
      _showEditorialSnackBar(l10n.exportEmpty);
      return;
    }

    setState(() => _isExporting = true);
    try {
      final outcome = await SubscriptionCsvExporter.exportAndShare(
        subscriptions: subscriptions,
        sharePlus: ref.read(sharePlusProvider),
        languageCode: ref.read(appLanguageProvider),
      );
      if (mounted &&
          outcome.status == CsvExportStatus.saved &&
          outcome.savedPath != null) {
        _showEditorialSnackBar(
          context.l10n.exportSavedSnackBar(outcome.savedPath!),
        );
      }
    } catch (_) {
      if (mounted) {
        _showEditorialSnackBar(
          context.l10n.settingsExportCsvError,
          isDestructive: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _showDeleteAllConfirmationDialog() async {
    if (_isDeletingAll) return;
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final confirmKeyword = l10n.settingsDeleteAllKeyword;
    final onErrorColor = Theme.of(context).colorScheme.onError;
    final controller = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            final canDelete = controller.text.trim() == confirmKeyword;
            return AlertDialog(
              elevation: 0,
              shadowColor: Colors.transparent,
              backgroundColor: colors.card,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colors.border),
              ),
              title: Row(
                children: <Widget>[
                  Icon(
                    LucideIcons.triangleAlert,
                    color: colors.urgent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.settingsDeleteAllDialogTitle,
                      style: AppTypography.sectionTitle.copyWith(
                        color: colors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.settingsDeleteAllDialogBody,
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.settingsDeleteAllConfirmPrompt(confirmKeyword),
                    style: AppTypography.caption.copyWith(
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    style: AppTypography.body.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                    decoration: InputDecoration(
                      hintText: confirmKeyword,
                      hintStyle: AppTypography.body.copyWith(
                        color: colors.textSecondary.withValues(alpha: 0.6),
                      ),
                      filled: true,
                      fillColor: colors.canvas,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.urgent),
                      ),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              actions: <Widget>[
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textSecondary,
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.urgent,
                    foregroundColor: onErrorColor,
                    disabledBackgroundColor: colors.border,
                    disabledForegroundColor: colors.textSecondary,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: canDelete
                      ? () => Navigator.of(dialogContext).pop(true)
                      : null,
                  child: Text(l10n.settingsDeleteAllConfirmButton),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isDeletingAll = true);
    try {
      await ref.read(subscriptionRepositoryProvider).deleteAll();
      await ref.read(currencyLocalDataSourceProvider).clearAllRates();
      await ref.read(notificationServiceProvider).cancelAll();

      ref
        ..invalidate(subscriptionsStreamProvider)
        ..invalidate(exchangeRatesResultProvider);
      ref.read(exchangeRatesRefreshTriggerProvider.notifier).state++;

      if (mounted) {
        _showEditorialSnackBar(context.l10n.settingsDeleteAllSuccess);
      }
    } catch (_) {
      if (mounted) {
        _showEditorialSnackBar(
          context.l10n.settingsDeleteAllError,
          isDestructive: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDeletingAll = false);
      }
    }
  }

  Future<void> _showLocalPrivacySheet() async {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: l10n.privacySheetTitle,
          subtitle: l10n.privacySheetSubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PrivacyInfoItem(
                icon: LucideIcons.database,
                title: l10n.privacyItem1Title,
                description: l10n.privacyItem1Desc,
              ),
              const SizedBox(height: 14),
              PrivacyInfoItem(
                icon: LucideIcons.userX,
                title: l10n.privacyItem2Title,
                description: l10n.privacyItem2Desc,
              ),
              const SizedBox(height: 14),
              PrivacyInfoItem(
                icon: LucideIcons.arrowLeftRight,
                title: l10n.privacyItem3Title,
                description: l10n.privacyItem3Desc,
              ),
              const SizedBox(height: 14),
              PrivacyInfoItem(
                icon: LucideIcons.image,
                title: l10n.privacyItem4Title,
                description: l10n.privacyItem4Desc,
              ),
              const SizedBox(height: 20),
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
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.gotIt),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _ratesStatusLabel(
    AsyncValue<ExchangeRatesResult> ratesAsync,
    AppLocalizations l10n,
  ) {
    return ratesAsync.when(
      loading: () => l10n.settingsRatesLoading,
      error: (_, __) => l10n.settingsRatesUnavailable,
      data: (result) {
        final timestamp = result.lastUpdatedAt?.toLocal();
        final formattedTime = timestamp != null
            ? DateFormat('dd/MM/yyyy HH:mm').format(timestamp)
            : '-';
        if (result.isStale) {
          return l10n.settingsRatesOffline(formattedTime);
        }
        return l10n.settingsRatesUpdated(formattedTime);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final appLanguage = ref.watch(appLanguageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final primaryCurrency = ref.watch(primaryCurrencyProvider);
    final defaultReminderDays = ref.watch(defaultReminderDaysProvider);
    final ratesAsync = ref.watch(exchangeRatesResultProvider);
    final isRefreshingRates = ref.watch(currencyRefreshControllerProvider);

    final currencyDisplayName = L10nHelpers.currencyName(primaryCurrency, l10n);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          l10n.settingsTitle,
          style: AppTypography.screenTitle.copyWith(
            color: colors.textPrimary,
            fontSize: 22,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
            children: <Widget>[
              SettingsSectionHeader(label: l10n.settingsSectionGeneral),
              const SizedBox(height: 8),
              SettingsEditorialCard(
                children: <Widget>[
                  InkWell(
                    onTap: () => _showCurrencyPickerSheet(primaryCurrency),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            LucideIcons.creditCard,
                            size: 19,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.settingsPrimaryCurrency,
                                  style: AppTypography.cardTitle.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$primaryCurrency - $currencyDisplayName',
                                  style: AppTypography.caption.copyWith(
                                    color: colors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.canvas,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: colors.border,
                          ),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  ratesAsync.valueOrNull?.isStale ?? false
                                      ? LucideIcons.cloudOff
                                      : LucideIcons.clock,
                                  size: 14,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _ratesStatusLabel(ratesAsync, l10n),
                                    style: AppTypography.caption.copyWith(
                                      color: colors.textSecondary,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: isRefreshingRates
                                  ? null
                                  : _handleRefreshRates,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    if (isRefreshingRates)
                                      SizedBox(
                                        width: 13,
                                        height: 13,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.8,
                                          color: colors.primary,
                                        ),
                                      )
                                    else
                                      Icon(
                                        LucideIcons.refreshCw,
                                        size: 14,
                                        color: colors.primary,
                                      ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        l10n.settingsRefreshRates,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          LucideIcons.globe,
                          size: 19,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.settingsLanguageTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.cardTitle.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LanguageSegmentedControl(
                      selectedLanguage: appLanguage,
                      onChanged: (code) =>
                          unawaited(_handleLanguageChange(code)),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          LucideIcons.moon,
                          size: 19,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.settingsAppearance,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.cardTitle.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ThemeModeSegmentedControl(
                      selectedMode: themeMode,
                      onChanged: (ThemeMode mode) {
                        ref.read(themeModeProvider.notifier).setThemeMode(mode);
                      },
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.alarmClock,
                title: l10n.settingsDefaultReminder,
                subtitle: l10n.settingsDefaultReminderSubtitle,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colors.border,
                        ),
                      ),
                      child: Text(
                        L10nHelpers.reminderChip(defaultReminderDays, l10n),
                        style: AppTypography.caption.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
                onTap: () => _showReminderDaysSheet(defaultReminderDays),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.layoutGrid,
                title: l10n.settingsManageCategories,
                subtitle: l10n.settingsManageCategoriesSubtitle,
                trailing: Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: colors.textSecondary,
                ),
                onTap: () => context.go('/categories'),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.bell,
                title: l10n.settingsNotificationPermission,
                subtitle: _isCheckingPermission
                    ? l10n.settingsNotificationChecking
                    : (_notificationGranted
                        ? l10n.settingsNotificationActiveSubtitle
                        : l10n.settingsNotificationDisabledSubtitle),
                useTabularSubtitle: true,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _notificationGranted
                        ? colors.primaryContainer
                        : colors.canvas,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          _notificationGranted ? colors.primary : colors.border,
                    ),
                  ),
                  child: Text(
                    _notificationGranted
                        ? l10n.settingsStatusActive
                        : l10n.settingsStatusSetup,
                    style: AppTypography.caption.copyWith(
                      color: _notificationGranted
                          ? colors.primary
                          : colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                onTap: _handleNotificationPermissionTap,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SettingsSectionHeader(label: l10n.settingsSectionData),
          const SizedBox(height: 8),
          SettingsEditorialCard(
            children: <Widget>[
              SettingsRow(
                icon: LucideIcons.download,
                title: l10n.settingsExportCsvTitle,
                subtitle: l10n.settingsExportCsvSubtitle,
                trailing: _isExporting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      )
                    : Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                onTap: _isExporting ? null : _handleExportCsv,
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.trash2,
                iconColor: colors.urgent,
                title: l10n.settingsDeleteAllTitle,
                titleColor: colors.urgent,
                subtitle: l10n.settingsDeleteAllSubtitle,
                trailing: _isDeletingAll
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.urgent,
                        ),
                      )
                    : Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: colors.urgent,
                      ),
                onTap: _isDeletingAll ? null : _showDeleteAllConfirmationDialog,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SettingsSectionHeader(label: l10n.settingsSectionPrivacy),
          const SizedBox(height: 8),
          SettingsEditorialCard(
            children: <Widget>[
              SettingsRow(
                icon: LucideIcons.shieldCheck,
                title: l10n.settingsLocalPrivacyTitle,
                subtitle: l10n.settingsLocalPrivacySubtitle,
                useTabularSubtitle: true,
                trailing: Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: colors.textSecondary,
                ),
                onTap: _showLocalPrivacySheet,
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.globe,
                title: l10n.settingsRateSourceTitle,
                subtitle: l10n.settingsRateSourceSubtitle,
                useTabularSubtitle: true,
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.heart,
                iconColor: colors.accentCoral,
                title: l10n.settingsSupportTitle,
                subtitle: l10n.settingsSupportSubtitle,
                trailing: Icon(
                  LucideIcons.externalLink,
                  size: 16,
                  color: colors.textSecondary,
                ),
                onTap: () => unawaited(_openExternalLink(_supportUrl)),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.codeXml,
                title: l10n.settingsSourceCodeTitle,
                subtitle: l10n.settingsSourceCodeSubtitle,
                trailing: Icon(
                  LucideIcons.externalLink,
                  size: 16,
                  color: colors.textSecondary,
                ),
                onTap: () => unawaited(_openExternalLink(_sourceCodeUrl)),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              SettingsRow(
                icon: LucideIcons.info,
                title: l10n.settingsAppVersion,
                trailing: Text(
                  '1.0.0',
                  style: AppTypography.body.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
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
