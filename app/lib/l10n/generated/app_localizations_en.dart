// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SubWise';

  @override
  String get appTagline => 'Know where your money goes, every month.';

  @override
  String get splashTagline => 'Private Subscription Ledger';

  @override
  String get navHome => 'Home';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get navCategories => 'Categories';

  @override
  String get navSettings => 'Settings';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingStart => 'Get Started';

  @override
  String get onboardingLanguageLabel => 'LANGUAGE · BAHASA';

  @override
  String get onboardingCurrencyLabel => 'PRIMARY CURRENCY';

  @override
  String get onboardingSlide1Title => 'Your private subscription ledger';

  @override
  String get onboardingSlide1Body => 'Keep every recurring bill in one calm place — 100% offline, zero ads, and no bank login required.';

  @override
  String get onboardingSlide2Title => 'Clear, calm breakdown';

  @override
  String get onboardingSlide2Body => 'See where your money goes by category with gentle progress waves and zero clutter.';

  @override
  String get onboardingSlide3Title => 'Reminders before you\'re charged';

  @override
  String get onboardingSlide3Body => 'Get local alerts ahead of renewal dates and pick your primary currency to get started.';

  @override
  String get onboardingLedgerHeader => 'Local Ledger';

  @override
  String get onboardingLedgerSubheader => 'No account, no tracking';

  @override
  String get onboardingLedgerBadge => 'OFFLINE';

  @override
  String get onboardingLedgerFooter => 'All your records stay safely on this device';

  @override
  String get onboardingSampleSpotifyMeta => 'Monthly · Streaming';

  @override
  String get onboardingSampleNetflixMeta => 'Monthly · Streaming';

  @override
  String get onboardingSampleGithubMeta => 'Monthly · Productivity';

  @override
  String get onboardingSampleSpotifyAmount => '\$16.99';

  @override
  String get onboardingSampleNetflixAmount => '\$15.49';

  @override
  String get onboardingSampleGithubAmount => '\$4.00';

  @override
  String get onboardingBreakdownTitle => 'Category Breakdown';

  @override
  String get onboardingBreakdownPeriod => 'Monthly';

  @override
  String get onboardingBreakdownStreamingSub => '3 services · 46% of total';

  @override
  String get onboardingBreakdownStreamingAmount => '\$36.48';

  @override
  String get onboardingBreakdownProductivitySub => '2 services · 34% of total';

  @override
  String get onboardingBreakdownProductivityAmount => '\$26.99';

  @override
  String get onboardingBreakdownTotalLabel => 'Total Monthly Spend';

  @override
  String get onboardingBreakdownTotalAmount => '\$79.47';

  @override
  String get onboardingReminderHeader => 'Local Reminders Ready';

  @override
  String get onboardingReminderSubheader => 'Alerts before auto-renewal';

  @override
  String get onboardingSampleDue1Sub => 'Streaming · Nov 25';

  @override
  String get onboardingSampleDue1Amount => '\$15.49';

  @override
  String get onboardingSampleDue2Sub => 'Productivity · Nov 27';

  @override
  String get onboardingSampleDue2Amount => '\$22.99';

  @override
  String get themeLightTooltip => 'Light Mode';

  @override
  String get themeDarkTooltip => 'Dark Mode';

  @override
  String get dashboardQuickSchedule => 'Schedule';

  @override
  String get dashboardQuickScheduleSemantic => 'Monthly Billing Schedule';

  @override
  String get dashboardQuickSavings => 'Savings';

  @override
  String get dashboardQuickSavingsSemantic => 'Subscription Savings Simulator';

  @override
  String get dashboardQuickReminders => 'Reminders';

  @override
  String get dashboardQuickRemindersSemantic => 'Manage Bill Reminders';

  @override
  String get dashboardQuickExport => 'Export';

  @override
  String get dashboardQuickExportSemantic => 'Export CSV Data';

  @override
  String get dashboardEmptyTitle => 'Your ledger is empty';

  @override
  String get dashboardEmptyBody => 'Add recurring bills like streaming, cloud tools, or utilities to keep your monthly total and renewal dates in one calm place.';

  @override
  String get dashboardErrorTitle => 'Couldn\'t load summary';

  @override
  String get dashboardErrorBody => 'Something went wrong while reading local data. Please try again.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get heroMonthlyTitle => 'This Month\'s Spend';

  @override
  String get heroYearlyTitle => 'Yearly Estimate';

  @override
  String heroActiveSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active subscriptions',
      one: '1 active subscription',
    );
    return '$_temp0';
  }

  @override
  String heroAvgPerMonth(String amount) {
    return 'Avg $amount/mo';
  }

  @override
  String heroEstPerYear(String amount) {
    return 'Est. $amount/yr';
  }

  @override
  String heroCycleDay(int day, int total) {
    return 'Day $day/$total';
  }

  @override
  String heroCycleSemantic(String cycleLabel) {
    return 'Current month cycle progress $cycleLabel';
  }

  @override
  String get heroPartialRatesUnavailable => 'Some rates unavailable';

  @override
  String get heroOfflineRates => 'Offline rates';

  @override
  String heroNextBill(String name, String relative) {
    return 'Next: $name · $relative';
  }

  @override
  String get heroNoUpcoming => 'No upcoming bills scheduled';

  @override
  String get heroToggleMonth => 'Mo';

  @override
  String get heroToggleYear => 'Yr';

  @override
  String get heroToggleMonthSemantic => 'Show monthly spend';

  @override
  String get heroToggleYearSemantic => 'Show yearly estimate';

  @override
  String get upcomingBillsTitle => 'Coming Up';

  @override
  String get seeAll => 'See all';

  @override
  String get upcomingBillsEmpty => 'No upcoming bills scheduled yet.';

  @override
  String get categoryAllocationTitle => 'Category Breakdown';

  @override
  String get manage => 'Manage';

  @override
  String get donutTapToReset => 'Tap again to view overall total';

  @override
  String get donutTapToFocus => 'Tap a slice or category to focus';

  @override
  String donutCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String donutServiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '1 service',
    );
    return '$_temp0';
  }

  @override
  String get categoryFallbackLabel => 'Category';

  @override
  String get calendarTitle => 'Billing Schedule';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarWeekdayMon => 'Mon';

  @override
  String get calendarWeekdayTue => 'Tue';

  @override
  String get calendarWeekdayWed => 'Wed';

  @override
  String get calendarWeekdayThu => 'Thu';

  @override
  String get calendarWeekdayFri => 'Fri';

  @override
  String get calendarWeekdaySat => 'Sat';

  @override
  String get calendarWeekdaySun => 'Sun';

  @override
  String calendarDaySemanticBills(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return 'Day $day, $_temp0';
  }

  @override
  String calendarDaySemantic(int day) {
    return 'Day $day';
  }

  @override
  String calendarSelectedDate(int day, String shortMonth) {
    return '$shortMonth $day';
  }

  @override
  String calendarMonthTotal(String monthLabel) {
    return 'Total $monthLabel';
  }

  @override
  String get calendarAll => 'All';

  @override
  String calendarBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String calendarEmptyDay(int day, String shortMonth) {
    return 'No bills due on $shortMonth $day.';
  }

  @override
  String get calendarEmptyMonth => 'No active bills this month.';

  @override
  String get savingsTitle => 'Savings Simulator';

  @override
  String get savingsSubtitle => 'Select services you\'re considering pausing to see your monthly and yearly savings.';

  @override
  String get savingsPotentialMonthly => 'Potential Savings / Mo';

  @override
  String savingsPercentSaved(int percent) {
    return '$percent% saved';
  }

  @override
  String savingsYearlyAndSelected(String amount, int count) {
    return 'Equals $amount/yr · $count selected';
  }

  @override
  String get savingsEmpty => 'No active subscriptions to simulate yet.';

  @override
  String get savingsReset => 'Reset';

  @override
  String get savingsSelectPrompt => 'Select to Simulate';

  @override
  String savingsPauseAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pause $count Subscriptions',
      one: 'Pause 1 Subscription',
    );
    return '$_temp0';
  }

  @override
  String savingsPausedSnackBar(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions paused',
      one: '1 subscription paused',
    );
    return '$_temp0 · Saving $amount/mo';
  }

  @override
  String get perMonthShort => '/mo';

  @override
  String get remindersTitle => 'Bill Reminders';

  @override
  String remindersActiveSummary(int enabled, int total) {
    return '$enabled of $total active subscriptions have reminders';
  }

  @override
  String get remindersDefaultLabel => 'Default for New Subscriptions';

  @override
  String get remindersStatusSection => 'Active Reminders';

  @override
  String get remindersEmpty => 'No active subscriptions yet.';

  @override
  String remindersDueMeta(String lead, String date) {
    return '$lead · Due $date';
  }

  @override
  String get remindersOff => 'Reminders off';

  @override
  String get exportTitle => 'Export Data (CSV)';

  @override
  String exportSubtitle(int count, String fileName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0 · $fileName';
  }

  @override
  String get exportEmpty => 'No subscription data to export yet.';

  @override
  String get exportShareTitle => 'Share CSV File';

  @override
  String get exportShareSubtitle => 'Send via WhatsApp, Gmail, Drive, or any app';

  @override
  String get exportSaveTitle => 'Save to Device';

  @override
  String get exportSaveSubtitle => 'Save to Download/SubWise or choose a folder';

  @override
  String get exportCopyTitle => 'Copy CSV Text';

  @override
  String get exportCopySubtitle => 'Copy to clipboard to paste into Excel or Sheets';

  @override
  String exportSavedSnackBar(String path) {
    return 'CSV saved to $path';
  }

  @override
  String get exportShareError => 'Couldn\'t share CSV file. Try Save or Copy instead.';

  @override
  String get exportSaveError => 'Couldn\'t save CSV file to device.';

  @override
  String exportCopiedSnackBar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return 'Copied CSV ($_temp0) to clipboard.';
  }

  @override
  String get mySubscriptions => 'My Subscriptions';

  @override
  String get addSubscription => 'Add Subscription';

  @override
  String get editSubscription => 'Edit Subscription';

  @override
  String get searchHint => 'Search subscriptions...';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get cancel => 'Cancel';

  @override
  String get searchTooltip => 'Search';

  @override
  String get sortTooltip => 'Sort';

  @override
  String filterAll(int count) {
    return 'All ($count)';
  }

  @override
  String get inactiveSectionHeader => 'PAUSED';

  @override
  String get inactiveBadge => 'Paused';

  @override
  String get emptyTitle => 'No subscriptions yet.';

  @override
  String get emptySubtitle => 'Track your streaming, utilities, or work tools to see your monthly spend here.';

  @override
  String get notFoundTitle => 'Nothing found';

  @override
  String get notFoundSubtitle => 'Try a different keyword or filter.';

  @override
  String get resetSearch => 'Reset Search';

  @override
  String get sortTitle => 'Sort Subscriptions';

  @override
  String get sortNearestDueTitle => 'Next due date';

  @override
  String get sortNearestDueSubtitle => 'Show bills coming up soonest';

  @override
  String get sortHighestPriceTitle => 'Highest price';

  @override
  String get sortHighestPriceSubtitle => 'From largest to smallest amount';

  @override
  String get sortLowestPriceTitle => 'Lowest price';

  @override
  String get sortLowestPriceSubtitle => 'From smallest to largest amount';

  @override
  String get sortNameAzTitle => 'Name A–Z';

  @override
  String get sortNameAzSubtitle => 'Sort services alphabetically';

  @override
  String get quickAddHeader => 'QUICK-ADD PRESETS';

  @override
  String get serviceName => 'Service Name';

  @override
  String get serviceNameHint => 'e.g. Netflix, Spotify, ChatGPT';

  @override
  String get priceAndCurrency => 'Price & Currency';

  @override
  String get billingCycle => 'Billing Cycle';

  @override
  String get cycleWeekly => 'Weekly';

  @override
  String get cycleMonthly => 'Monthly';

  @override
  String get cycleYearly => 'Yearly';

  @override
  String get cycleUnitWeekly => '/ week';

  @override
  String get cycleUnitMonthly => '/ month';

  @override
  String get cycleUnitYearly => '/ year';

  @override
  String get startDate => 'Start Date';

  @override
  String get pickStartDateHelp => 'Select Start Date';

  @override
  String get selectAction => 'Select';

  @override
  String nextDuePreview(String date) {
    return 'Next due: $date';
  }

  @override
  String get categoryLabel => 'Category';

  @override
  String get newCategoryAction => 'New Category';

  @override
  String get selectCategoryHint => 'Select category';

  @override
  String get categoryRequiredError => 'Please choose a category';

  @override
  String get enableReminder => 'Enable Reminder';

  @override
  String get remindBeforeLabel => 'Remind me before due date:';

  @override
  String get notesLabel => 'Notes';

  @override
  String get notesHint => 'Optional notes (e.g. plan tier or account email)';

  @override
  String get monthlyEquivalentColon => 'Monthly equivalent:';

  @override
  String get saveSubscription => 'Save Subscription';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidPrice => 'Enter a valid positive amount';

  @override
  String get savedSuccess => 'Saved!';

  @override
  String get deletedSuccess => 'Deleted.';

  @override
  String get subscriptionNotFound => 'Subscription not found.';

  @override
  String get goBack => 'Go Back';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get statusActiveTitle => 'Status: Active';

  @override
  String get statusPausedTitle => 'Status: Paused';

  @override
  String get statusActiveSubtitle => 'Included in monthly total & reminders';

  @override
  String get statusPausedSubtitle => 'Excluded from monthly total';

  @override
  String get monthlyEquivalent => 'Monthly Equivalent';

  @override
  String get yearlyEquivalent => 'Yearly Equivalent';

  @override
  String get billingDate => 'Next Billing Date';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get reminderActiveSameDay => 'On (Same day)';

  @override
  String reminderActiveDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return 'On ($_temp0)';
  }

  @override
  String get reminderOff => 'Off';

  @override
  String get deleteSubscription => 'Delete Subscription';

  @override
  String get deleteTitle => 'Delete Subscription?';

  @override
  String deleteConfirmMessage(String name) {
    return '\"$name\" will be removed from your list. This can\'t be undone.';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String toggleStatusError(String message) {
    return 'Couldn\'t update status: $message';
  }

  @override
  String get subscriptionActivated => 'Subscription resumed.';

  @override
  String get subscriptionPaused => 'Subscription paused.';

  @override
  String deleteError(String message) {
    return 'Couldn\'t delete: $message';
  }

  @override
  String get urgencyOverdue => 'Overdue';

  @override
  String get urgencyToday => 'Today';

  @override
  String get urgencyTomorrow => 'Tomorrow';

  @override
  String urgencyInDays(int days) {
    return 'In $days days';
  }

  @override
  String get relativeToday => 'Today';

  @override
  String get relativeTomorrow => 'Tomorrow';

  @override
  String get relativeYesterday => 'Yesterday';

  @override
  String relativeInDays(int days) {
    return 'in $days days';
  }

  @override
  String relativeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String countdownOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Overdue by $_temp0';
  }

  @override
  String get countdownDueToday => 'Due today';

  @override
  String get countdownDueTomorrow => 'Due tomorrow';

  @override
  String countdownInDays(int days) {
    return 'In $days days';
  }

  @override
  String get reminderChipSameDay => 'Same day';

  @override
  String reminderChipDaysBefore(int days) {
    return '${days}d';
  }

  @override
  String get reminderDetailSameDay => 'On billing day at 09:00';

  @override
  String reminderDetailDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before due date at 09:00',
      one: '1 day before due date at 09:00',
    );
    return '$_temp0';
  }

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get addCategoryTooltip => 'Add Category';

  @override
  String get newButton => 'New';

  @override
  String categoriesLoadError(String error) {
    return 'Couldn\'t load categories: $error';
  }

  @override
  String get categoryBuiltInBadge => 'Built-in';

  @override
  String get categoryCustomBadge => 'Custom';

  @override
  String get categoryCustomIconBadge => 'Custom Icon';

  @override
  String editItemTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String deleteItemTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get deleteCategoryTitle => 'Delete Category?';

  @override
  String deleteCategoryBody(String name) {
    return 'Category \"$name\" will be deleted. Subscriptions using it will stay safe.';
  }

  @override
  String categoryDeletedSnackBar(String name) {
    return 'Deleted \"$name\".';
  }

  @override
  String get categoryEditorEditTitle => 'Edit Category';

  @override
  String get categoryEditorCreateTitle => 'New Category';

  @override
  String get categoryEditorDefaultSubtitle => 'Customize the accent color or upload a custom icon.';

  @override
  String get categoryEditorCustomSubtitle => 'Create your own category with an optional custom icon.';

  @override
  String get categoryUploadIcon => 'Upload Icon';

  @override
  String get categoryChangeIcon => 'Change Icon';

  @override
  String get categoryRemoveIcon => 'Remove Icon';

  @override
  String get categoryIconHelperDefault => 'Optional. Removing it restores the built-in icon.';

  @override
  String get categoryIconHelperCustom => 'Optional. Without an icon, the default Other icon is used.';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get categoryNameHint => 'e.g. Gym & Fitness';

  @override
  String get categoryNameLockedHelper => 'Built-in category names can\'t be renamed.';

  @override
  String get categoryNameRequired => 'Please enter a category name';

  @override
  String get categoryAccentColor => 'Accent Color';

  @override
  String categoryPickColorSemantic(String hex) {
    return 'Choose color $hex';
  }

  @override
  String get categoryPickImageError => 'Couldn\'t pick image file. Please try again.';

  @override
  String get categorySaveButton => 'Save Category';

  @override
  String get catStreaming => 'Streaming';

  @override
  String get catProductivity => 'Productivity';

  @override
  String get catHousehold => 'Household';

  @override
  String get catHealth => 'Health';

  @override
  String get catGaming => 'Gaming';

  @override
  String get catEducation => 'Education';

  @override
  String get catCloudHosting => 'Cloud & Hosting';

  @override
  String get catOther => 'Other';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGeneral => 'GENERAL';

  @override
  String get settingsSectionData => 'DATA & BACKUP';

  @override
  String get settingsSectionPrivacy => 'PRIVACY & ABOUT';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose your preferred display language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsLanguageChanged => 'Language switched to English.';

  @override
  String get settingsPrimaryCurrency => 'Primary Currency';

  @override
  String get settingsCurrencySheetTitle => 'Choose Primary Currency';

  @override
  String get settingsCurrencySheetSubtitle => 'All spending summaries will be converted to this currency.';

  @override
  String settingsCurrencyChanged(String code) {
    return 'Primary currency updated to $code.';
  }

  @override
  String get settingsRatesLoading => 'Loading reference rates...';

  @override
  String get settingsRatesUnavailable => 'Offline rates not yet available';

  @override
  String settingsRatesOffline(String time) {
    return 'Offline mode (last updated $time)';
  }

  @override
  String settingsRatesUpdated(String time) {
    return 'Rates updated $time';
  }

  @override
  String get settingsRefreshRates => 'Refresh Rates';

  @override
  String get settingsRatesRefreshed => 'Exchange rates updated.';

  @override
  String get settingsRatesStale => 'You\'re offline. Using saved exchange rates.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDefaultReminder => 'Default Reminder';

  @override
  String get settingsDefaultReminderSubtitle => 'Default alert timing for new subscriptions';

  @override
  String get settingsReminderSheetTitle => 'Default Reminder';

  @override
  String get settingsReminderSheetSubtitle => 'Applied automatically whenever you add a new subscription.';

  @override
  String settingsDefaultReminderChanged(String label) {
    return 'Default reminder set to $label.';
  }

  @override
  String get settingsManageCategories => 'Manage Categories';

  @override
  String get settingsManageCategoriesSubtitle => 'Add custom categories & upload icons';

  @override
  String get settingsNotificationPermission => 'Notification Permission';

  @override
  String get settingsNotificationChecking => 'Checking permission status...';

  @override
  String get settingsNotificationActiveSubtitle => 'Active — Local reminders scheduled at 09:00';

  @override
  String get settingsNotificationDisabledSubtitle => 'Not allowed — Tap to enable';

  @override
  String get settingsStatusActive => 'Active';

  @override
  String get settingsStatusSetup => 'Enable';

  @override
  String get settingsNotificationSynced => 'Notifications are active. All reminders synced.';

  @override
  String get settingsNotificationEnabled => 'Bill reminders enabled.';

  @override
  String get settingsNotificationDenied => 'Notification permission denied. You can enable it in device settings.';

  @override
  String get settingsExportCsvTitle => 'Export Data (CSV)';

  @override
  String get settingsExportCsvSubtitle => 'Save or share your full subscription list';

  @override
  String get settingsExportCsvError => 'Couldn\'t export CSV data. Please try again.';

  @override
  String get settingsDeleteAllTitle => 'Erase All Data';

  @override
  String get settingsDeleteAllSubtitle => 'Permanently remove all subscriptions, cached rates, and reminders';

  @override
  String get settingsDeleteAllDialogTitle => 'Erase All Data?';

  @override
  String get settingsDeleteAllDialogBody => 'This permanently removes all subscriptions, cached exchange rates, and scheduled reminders.';

  @override
  String settingsDeleteAllConfirmPrompt(String keyword) {
    return 'Type $keyword to confirm:';
  }

  @override
  String get settingsDeleteAllKeyword => 'DELETE';

  @override
  String get settingsDeleteAllConfirmButton => 'Erase Permanently';

  @override
  String get settingsDeleteAllSuccess => 'All subscriptions and cached rates have been erased.';

  @override
  String get settingsDeleteAllError => 'Couldn\'t erase data. Please try again.';

  @override
  String get settingsLocalPrivacyTitle => 'Local Privacy';

  @override
  String get settingsLocalPrivacySubtitle => '100% stored locally in SQLite with zero tracking';

  @override
  String get settingsRateSourceTitle => 'Exchange Rate Source';

  @override
  String get settingsRateSourceSubtitle => 'European Central Bank via Frankfurter API v2';

  @override
  String get settingsSupportTitle => 'Support SubWise';

  @override
  String get settingsSupportSubtitle => 'Buy me a coffee or view creator links on Lynk.id';

  @override
  String get settingsSourceCodeTitle => 'Open Source (GPL-3.0)';

  @override
  String get settingsSourceCodeSubtitle => 'View & audit source code on GitHub';

  @override
  String settingsLinkCopied(String url) {
    return 'Link copied to clipboard: $url';
  }

  @override
  String get settingsAppVersion => 'App Version';

  @override
  String get privacySheetTitle => 'SubWise Local Privacy';

  @override
  String get privacySheetSubtitle => 'Built local-first so your financial records always belong to you.';

  @override
  String get privacyItem1Title => '100% Local SQLite Storage';

  @override
  String get privacyItem1Desc => 'All subscriptions, categories, and notes live directly in a private database on your device.';

  @override
  String get privacyItem2Title => 'No Account & Zero Tracking';

  @override
  String get privacyItem2Desc => 'SubWise collects no analytics, no personal data, and never syncs your records to external servers.';

  @override
  String get privacyItem3Title => 'Anonymous Exchange Rates';

  @override
  String get privacyItem3Desc => 'Internet access is only used to fetch public ECB reference rates via Frankfurter API v2 without identifiers.';

  @override
  String get privacyItem4Title => 'Private Category Icons';

  @override
  String get privacyItem4Desc => 'Custom icons use the system photo picker with no storage permission and stay private on your device.';

  @override
  String get gotIt => 'Got It';

  @override
  String get rationaleTitle => 'Never Miss a Renewal';

  @override
  String get rationaleBody => 'Turn on local reminders so you always have time to review or cancel before auto-renewal kicks in.';

  @override
  String get rationaleFeature1Title => 'Timely 09:00 Local Alerts';

  @override
  String get rationaleFeature1Desc => 'Delivered in your local time zone a few days before each due date.';

  @override
  String get rationaleFeature2Title => '100% On-Device Privacy';

  @override
  String get rationaleFeature2Desc => 'All reminders are scheduled locally — no cloud account or tracking servers.';

  @override
  String get rationaleFeature3Title => 'Always in Your Control';

  @override
  String get rationaleFeature3Desc => 'Customize lead times per subscription or turn reminders off anytime in Settings.';

  @override
  String get rationaleAllow => 'Allow Reminders';

  @override
  String get rationaleLater => 'Maybe Later';

  @override
  String get currencyNameIDR => 'Indonesian Rupiah';

  @override
  String get currencyNameUSD => 'US Dollar';

  @override
  String get currencyNameEUR => 'Euro';

  @override
  String get currencyNameSGD => 'Singapore Dollar';

  @override
  String get currencyNameGBP => 'British Pound';

  @override
  String get currencyNameJPY => 'Japanese Yen';

  @override
  String get currencyNameAUD => 'Australian Dollar';

  @override
  String get currencyNameMYR => 'Malaysian Ringgit';

  @override
  String get notifChannelName => 'Bill Reminders';

  @override
  String get notifChannelDesc => 'Automatic reminders before subscription renewal dates';

  @override
  String notifBillTitle(String name) {
    return '$name is renewing soon';
  }

  @override
  String notifBillBodyToday(String amount) {
    return 'Your $amount renewal is due today.';
  }

  @override
  String notifBillBodyInDays(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Your $amount renewal is coming up in $_temp0.';
  }
}
