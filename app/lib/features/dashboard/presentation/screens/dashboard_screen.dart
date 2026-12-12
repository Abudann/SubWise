import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/constants/app_colors.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/date_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:subwise/features/dashboard/presentation/widgets/billing_calendar_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/category_spend_bar.dart';
import 'package:subwise/features/dashboard/presentation/widgets/dashboard_backdrop.dart';
import 'package:subwise/features/dashboard/presentation/widgets/export_csv_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/hero_burn_card.dart';
import 'package:subwise/features/dashboard/presentation/widgets/reminder_overview_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/savings_simulator_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/upcoming_bills_section.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/shared/widgets/expressive_shapes.dart';
import 'package:subwise/shared/widgets/subwise_logo.dart';

/// Primary dashboard screen summarizing monthly subscription burn, expressive
/// quick actions (Schedule, Savings, Reminders, Export), soonest upcoming
/// bills, and wavy category allocations.
class DashboardScreen extends ConsumerWidget {
  /// Creates a [DashboardScreen].
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final dashboardAsync = ref.watch(dashboardViewStateProvider);
    final dateSubtitle =
        DateTime.now().toHeaderDate(locale: context.dateLocale);

    final appBarBg = DashboardBackdrop.appBarColor(isDark: isDark);
    final headerTitleColor =
        isDark ? colors.textPrimary : const Color(0xFFFDFBF7);
    final headerDateColor =
        isDark ? colors.textSecondary : const Color(0xFFBFE09E);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: appBarBg,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  border: isDark
                      ? Border.all(
                          color: const Color(0xFFBFE09E).withValues(
                            alpha: 0.28,
                          ),
                          width: 1.2,
                        )
                      : null,
                ),
                child: SubWiseLogo(
                  size: 38,
                  lightSurface: !isDark,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    dateSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: headerDateColor,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'SubWise',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.screenTitle.copyWith(
                      color: headerTitleColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark
                    ? colors.card.withValues(alpha: 0.88)
                    : const Color(0xFFFDFBF7).withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? colors.border
                      : const Color(0xFFFDFBF7).withValues(alpha: 0.24),
                ),
              ),
              child: IconButton(
                onPressed: () {
                  unawaited(HapticFeedback.selectionClick());
                  unawaited(
                    ref.read(themeModeProvider.notifier).setThemeMode(
                          isDark ? ThemeMode.light : ThemeMode.dark,
                        ),
                  );
                },
                tooltip: isDark
                    ? l10n.themeLightTooltip
                    : l10n.themeDarkTooltip,
                style: IconButton.styleFrom(
                  foregroundColor:
                      isDark ? colors.primary : const Color(0xFFFDFBF7),
                ),
                icon: Icon(
                  isDark ? LucideIcons.sun : LucideIcons.moon,
                  size: 19,
                ),
              ),
            ),
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => Stack(
          children: <Widget>[
            DashboardBackdrop(isDark: isDark, compact: true),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: const _DashboardLoadingView(),
              ),
            ),
          ],
        ),
        error: (error, _) => Stack(
          children: <Widget>[
            DashboardBackdrop(isDark: isDark, compact: true),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: _DashboardErrorView(
                  onRetry: () {
                    ref
                      ..invalidate(subscriptionsStreamProvider)
                      ..invalidate(categoriesStreamProvider);
                  },
                ),
              ),
            ),
          ],
        ),
        data: (state) {
          if (state.isEmpty) {
            return Stack(
              children: <Widget>[
                DashboardBackdrop(isDark: isDark, compact: true),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _DashboardEmptyState(
                      onAddTap: () {
                        final router = GoRouter.maybeOf(context);
                        if (router != null) {
                          unawaited(router.push('/subscription/add'));
                        }
                      },
                    ),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            child: Stack(
              children: <Widget>[
                DashboardBackdrop(isDark: isDark),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          HeroBurnCard(state: state),
                          const SizedBox(height: 18),
                          _ExpressiveQuickActionsRow(
                            onScheduleTap: () {
                              unawaited(HapticFeedback.selectionClick());
                              unawaited(BillingCalendarSheet.show(context));
                            },
                            onSavingsTap: () {
                              unawaited(HapticFeedback.selectionClick());
                              unawaited(SavingsSimulatorSheet.show(context));
                            },
                            onRemindersTap: () {
                              unawaited(HapticFeedback.selectionClick());
                              unawaited(ReminderOverviewSheet.show(context));
                            },
                            onExportTap: () {
                              unawaited(HapticFeedback.selectionClick());
                              unawaited(ExportCsvSheet.show(context));
                            },
                          ),
                          const SizedBox(height: 22),
                          UpcomingBillsSection(
                            upcomingBills: state.upcomingBills,
                          ),
                          if (state.categoryBreakdowns.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 24),
                            CategorySpendBar(
                              items: state.categoryBreakdowns,
                              currencyCode: state.primaryCurrency,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ExpressiveQuickActionsRow extends StatelessWidget {
  const _ExpressiveQuickActionsRow({
    required this.onScheduleTap,
    required this.onSavingsTap,
    required this.onRemindersTap,
    required this.onExportTap,
  });

  final VoidCallback onScheduleTap;
  final VoidCallback onSavingsTap;
  final VoidCallback onRemindersTap;
  final VoidCallback onExportTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    return Row(
      children: <Widget>[
        Expanded(
          child: _QuickActionItem(
            label: l10n.dashboardQuickSchedule,
            semanticLabel: l10n.dashboardQuickScheduleSemantic,
            shape: ExpressiveShapeKind.squircle,
            backgroundColor: colors.primary,
            icon: Icon(
              LucideIcons.calendarDays,
              size: 21,
              color: colors.onPrimary,
            ),
            onTap: onScheduleTap,
          ),
        ),
        Expanded(
          child: _QuickActionItem(
            label: l10n.dashboardQuickSavings,
            semanticLabel: l10n.dashboardQuickSavingsSemantic,
            shape: ExpressiveShapeKind.circle,
            backgroundColor: colors.primaryContainer,
            icon: Icon(
              LucideIcons.piggyBank,
              size: 21,
              color: colors.primary,
            ),
            onTap: onSavingsTap,
          ),
        ),
        Expanded(
          child: _QuickActionItem(
            label: l10n.dashboardQuickReminders,
            semanticLabel: l10n.dashboardQuickRemindersSemantic,
            shape: ExpressiveShapeKind.leaf,
            backgroundColor:
                isDark ? AppColors.darkSkyTint : AppColors.lightSkyTint,
            icon: Icon(
              LucideIcons.bellRing,
              size: 20,
              color: isDark ? AppColors.darkSkyFg : AppColors.lightSkyFg,
            ),
            onTap: onRemindersTap,
          ),
        ),
        Expanded(
          child: _QuickActionItem(
            label: l10n.dashboardQuickExport,
            semanticLabel: l10n.dashboardQuickExportSemantic,
            shape: ExpressiveShapeKind.scallop,
            backgroundColor:
                isDark ? AppColors.darkCoralTint : AppColors.lightCoralBadge,
            icon: Icon(
              LucideIcons.download,
              size: 20,
              color: colors.urgent,
            ),
            onTap: onExportTap,
          ),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.label,
    required this.semanticLabel,
    required this.shape,
    required this.backgroundColor,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final ExpressiveShapeKind shape;
  final Color backgroundColor;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExpressiveShapeBadge(
                shape: shape,
                backgroundColor: backgroundColor,
                child: icon,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardEmptyState extends StatelessWidget {
  const _DashboardEmptyState({
    required this.onAddTap,
  });

  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
            ),
            boxShadow: colors.softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(
                          alpha: isDark ? 0.65 : 0.8,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: colors.accentCoral.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Container(
                      width: 58,
                      height: 66,
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.primary, width: 2),
                      ),
                      child: Icon(
                        LucideIcons.receiptText,
                        size: 28,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.l10n.dashboardEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.screenTitle.copyWith(
                  color: colors.textPrimary,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.dashboardEmptyBody,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: colors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: onAddTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: Text(context.l10n.addSubscription),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardLoadingView extends StatelessWidget {
  const _DashboardLoadingView();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        _SkeletonBlock(
          height: 204,
          color: colors.primaryContainer.withValues(alpha: 0.45),
          borderColor: colors.border,
          radius: 28,
        ),
        const SizedBox(height: 20),
        _SkeletonBlock(
          height: 168,
          color: colors.card,
          borderColor: colors.border,
        ),
        const SizedBox(height: 20),
        _SkeletonBlock(
          height: 190,
          color: colors.card,
          borderColor: colors.border,
        ),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    required this.color,
    required this.borderColor,
    this.radius = 22,
  });

  final double height;
  final Color color;
  final Color borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor.withValues(alpha: 0.7)),
      ),
    );
  }
}

class _DashboardErrorView extends StatelessWidget {
  const _DashboardErrorView({
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
            ),
            boxShadow: colors.softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                LucideIcons.circleAlert,
                size: 34,
                color: colors.urgent,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.dashboardErrorTitle,
                textAlign: TextAlign.center,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.dashboardErrorBody,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
