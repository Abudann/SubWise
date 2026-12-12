import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/l10n/generated/app_localizations.dart';

/// Shared localization helpers for domain enums, built-in categories,
/// currency labels, reminders, and relative due dates.
abstract final class L10nHelpers {
  /// Translates the 8 seeded built-in category names while preserving custom
  /// user-created category names verbatim.
  static String categoryName(String rawName, AppLocalizations l10n) {
    return switch (rawName.trim()) {
      'Streaming' => l10n.catStreaming,
      'Produktivitas' || 'Productivity' => l10n.catProductivity,
      'Rumah Tangga' || 'Household' => l10n.catHousehold,
      'Kesehatan' || 'Health' => l10n.catHealth,
      'Gaming' => l10n.catGaming,
      'Pendidikan' || 'Education' => l10n.catEducation,
      'Cloud & Hosting' => l10n.catCloudHosting,
      'Lainnya' || 'Other' => l10n.catOther,
      _ => rawName,
    };
  }

  /// Localized billing cycle label (`Weekly` / `Mingguan`, etc.).
  static String billingCycle(BillingCycle cycle, AppLocalizations l10n) {
    return switch (cycle) {
      BillingCycle.weekly => l10n.cycleWeekly,
      BillingCycle.monthly => l10n.cycleMonthly,
      BillingCycle.yearly => l10n.cycleYearly,
    };
  }

  /// Localized billing cycle unit suffix (`/ month` vs `/ bulan`, etc.).
  static String billingCycleUnit(BillingCycle cycle, AppLocalizations l10n) {
    return switch (cycle) {
      BillingCycle.weekly => l10n.cycleUnitWeekly,
      BillingCycle.monthly => l10n.cycleUnitMonthly,
      BillingCycle.yearly => l10n.cycleUnitYearly,
    };
  }

  /// Localized currency display name for ISO 4217 [code].
  static String currencyName(String code, AppLocalizations l10n) {
    return switch (code.trim().toUpperCase()) {
      'IDR' => l10n.currencyNameIDR,
      'USD' => l10n.currencyNameUSD,
      'EUR' => l10n.currencyNameEUR,
      'SGD' => l10n.currencyNameSGD,
      'GBP' => l10n.currencyNameGBP,
      'JPY' => l10n.currencyNameJPY,
      'AUD' => l10n.currencyNameAUD,
      'MYR' => l10n.currencyNameMYR,
      _ => code,
    };
  }

  /// Short reminder lead-time chip label (`Same day` / `3d` vs `Hari H` / `H-3`).
  static String reminderChip(int days, AppLocalizations l10n) {
    if (days == 0) return l10n.reminderChipSameDay;
    return l10n.reminderChipDaysBefore(days);
  }

  /// Full reminder schedule subtitle (`3 days before due date at 09:00`).
  static String reminderDetail(int days, AppLocalizations l10n) {
    if (days == 0) return l10n.reminderDetailSameDay;
    return l10n.reminderDetailDaysBefore(days);
  }

  /// Localized relative day label (`Today`, `Tomorrow`, `in 3 days`).
  static String relativeDays(int days, AppLocalizations l10n) {
    if (days == 0) return l10n.relativeToday;
    if (days == 1) return l10n.relativeTomorrow;
    if (days == -1) return l10n.relativeYesterday;
    if (days > 1) return l10n.relativeInDays(days);
    return l10n.relativeDaysAgo(days.abs());
  }

  /// Detailed countdown phrase shown in subscription detail metadata.
  static String countdownText(int days, AppLocalizations l10n) {
    if (days < 0) return l10n.countdownOverdue(days.abs());
    if (days == 0) return l10n.countdownDueToday;
    if (days == 1) return l10n.countdownDueTomorrow;
    return l10n.countdownInDays(days);
  }

  /// Returns `intl` locale tag (`id_ID` or `en_US`) matching [l10n].
  static String dateLocale(AppLocalizations l10n) {
    return l10n.localeName == 'id' ? 'id_ID' : 'en_US';
  }
}
