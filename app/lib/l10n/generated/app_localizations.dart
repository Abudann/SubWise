import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SubWise'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Know where your money goes, every month.'**
  String get appTagline;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Private Subscription Ledger'**
  String get splashTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get navSubscriptions;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingStart;

  /// No description provided for @onboardingLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE · BAHASA'**
  String get onboardingLanguageLabel;

  /// No description provided for @onboardingCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'PRIMARY CURRENCY'**
  String get onboardingCurrencyLabel;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Your private subscription ledger'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Keep every recurring bill in one calm place — 100% offline, zero ads, and no bank login required.'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Clear, calm breakdown'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'See where your money goes by category with gentle progress waves and zero clutter.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Reminders before you\'re charged'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Get local alerts ahead of renewal dates and pick your primary currency to get started.'**
  String get onboardingSlide3Body;

  /// No description provided for @onboardingLedgerHeader.
  ///
  /// In en, this message translates to:
  /// **'Local Ledger'**
  String get onboardingLedgerHeader;

  /// No description provided for @onboardingLedgerSubheader.
  ///
  /// In en, this message translates to:
  /// **'No account, no tracking'**
  String get onboardingLedgerSubheader;

  /// No description provided for @onboardingLedgerBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE'**
  String get onboardingLedgerBadge;

  /// No description provided for @onboardingLedgerFooter.
  ///
  /// In en, this message translates to:
  /// **'All your records stay safely on this device'**
  String get onboardingLedgerFooter;

  /// No description provided for @onboardingSampleSpotifyMeta.
  ///
  /// In en, this message translates to:
  /// **'Monthly · Streaming'**
  String get onboardingSampleSpotifyMeta;

  /// No description provided for @onboardingSampleNetflixMeta.
  ///
  /// In en, this message translates to:
  /// **'Monthly · Streaming'**
  String get onboardingSampleNetflixMeta;

  /// No description provided for @onboardingSampleGithubMeta.
  ///
  /// In en, this message translates to:
  /// **'Monthly · Productivity'**
  String get onboardingSampleGithubMeta;

  /// No description provided for @onboardingSampleSpotifyAmount.
  ///
  /// In en, this message translates to:
  /// **'\$16.99'**
  String get onboardingSampleSpotifyAmount;

  /// No description provided for @onboardingSampleNetflixAmount.
  ///
  /// In en, this message translates to:
  /// **'\$15.49'**
  String get onboardingSampleNetflixAmount;

  /// No description provided for @onboardingSampleGithubAmount.
  ///
  /// In en, this message translates to:
  /// **'\$4.00'**
  String get onboardingSampleGithubAmount;

  /// No description provided for @onboardingBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get onboardingBreakdownTitle;

  /// No description provided for @onboardingBreakdownPeriod.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get onboardingBreakdownPeriod;

  /// No description provided for @onboardingBreakdownStreamingSub.
  ///
  /// In en, this message translates to:
  /// **'3 services · 46% of total'**
  String get onboardingBreakdownStreamingSub;

  /// No description provided for @onboardingBreakdownStreamingAmount.
  ///
  /// In en, this message translates to:
  /// **'\$36.48'**
  String get onboardingBreakdownStreamingAmount;

  /// No description provided for @onboardingBreakdownProductivitySub.
  ///
  /// In en, this message translates to:
  /// **'2 services · 34% of total'**
  String get onboardingBreakdownProductivitySub;

  /// No description provided for @onboardingBreakdownProductivityAmount.
  ///
  /// In en, this message translates to:
  /// **'\$26.99'**
  String get onboardingBreakdownProductivityAmount;

  /// No description provided for @onboardingBreakdownTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Monthly Spend'**
  String get onboardingBreakdownTotalLabel;

  /// No description provided for @onboardingBreakdownTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'\$79.47'**
  String get onboardingBreakdownTotalAmount;

  /// No description provided for @onboardingReminderHeader.
  ///
  /// In en, this message translates to:
  /// **'Local Reminders Ready'**
  String get onboardingReminderHeader;

  /// No description provided for @onboardingReminderSubheader.
  ///
  /// In en, this message translates to:
  /// **'Alerts before auto-renewal'**
  String get onboardingReminderSubheader;

  /// No description provided for @onboardingSampleDue1Sub.
  ///
  /// In en, this message translates to:
  /// **'Streaming · Nov 25'**
  String get onboardingSampleDue1Sub;

  /// No description provided for @onboardingSampleDue1Amount.
  ///
  /// In en, this message translates to:
  /// **'\$15.49'**
  String get onboardingSampleDue1Amount;

  /// No description provided for @onboardingSampleDue2Sub.
  ///
  /// In en, this message translates to:
  /// **'Productivity · Nov 27'**
  String get onboardingSampleDue2Sub;

  /// No description provided for @onboardingSampleDue2Amount.
  ///
  /// In en, this message translates to:
  /// **'\$22.99'**
  String get onboardingSampleDue2Amount;

  /// No description provided for @themeLightTooltip.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get themeLightTooltip;

  /// No description provided for @themeDarkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get themeDarkTooltip;

  /// No description provided for @dashboardQuickSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get dashboardQuickSchedule;

  /// No description provided for @dashboardQuickScheduleSemantic.
  ///
  /// In en, this message translates to:
  /// **'Monthly Billing Schedule'**
  String get dashboardQuickScheduleSemantic;

  /// No description provided for @dashboardQuickSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get dashboardQuickSavings;

  /// No description provided for @dashboardQuickSavingsSemantic.
  ///
  /// In en, this message translates to:
  /// **'Subscription Savings Simulator'**
  String get dashboardQuickSavingsSemantic;

  /// No description provided for @dashboardQuickReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get dashboardQuickReminders;

  /// No description provided for @dashboardQuickRemindersSemantic.
  ///
  /// In en, this message translates to:
  /// **'Manage Bill Reminders'**
  String get dashboardQuickRemindersSemantic;

  /// No description provided for @dashboardQuickExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get dashboardQuickExport;

  /// No description provided for @dashboardQuickExportSemantic.
  ///
  /// In en, this message translates to:
  /// **'Export CSV Data'**
  String get dashboardQuickExportSemantic;

  /// No description provided for @dashboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ledger is empty'**
  String get dashboardEmptyTitle;

  /// No description provided for @dashboardEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add recurring bills like streaming, cloud tools, or utilities to keep your monthly total and renewal dates in one calm place.'**
  String get dashboardEmptyBody;

  /// No description provided for @dashboardErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load summary'**
  String get dashboardErrorTitle;

  /// No description provided for @dashboardErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading local data. Please try again.'**
  String get dashboardErrorBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @heroMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'This Month\'s Spend'**
  String get heroMonthlyTitle;

  /// No description provided for @heroYearlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Yearly Estimate'**
  String get heroYearlyTitle;

  /// No description provided for @heroActiveSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active subscription} other{{count} active subscriptions}}'**
  String heroActiveSubscriptions(int count);

  /// No description provided for @heroAvgPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Avg {amount}/mo'**
  String heroAvgPerMonth(String amount);

  /// No description provided for @heroEstPerYear.
  ///
  /// In en, this message translates to:
  /// **'Est. {amount}/yr'**
  String heroEstPerYear(String amount);

  /// No description provided for @heroCycleDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}/{total}'**
  String heroCycleDay(int day, int total);

  /// No description provided for @heroCycleSemantic.
  ///
  /// In en, this message translates to:
  /// **'Current month cycle progress {cycleLabel}'**
  String heroCycleSemantic(String cycleLabel);

  /// No description provided for @heroPartialRatesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some rates unavailable'**
  String get heroPartialRatesUnavailable;

  /// No description provided for @heroOfflineRates.
  ///
  /// In en, this message translates to:
  /// **'Offline rates'**
  String get heroOfflineRates;

  /// No description provided for @heroNextBill.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} · {relative}'**
  String heroNextBill(String name, String relative);

  /// No description provided for @heroNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bills scheduled'**
  String get heroNoUpcoming;

  /// No description provided for @heroToggleMonth.
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get heroToggleMonth;

  /// No description provided for @heroToggleYear.
  ///
  /// In en, this message translates to:
  /// **'Yr'**
  String get heroToggleYear;

  /// No description provided for @heroToggleMonthSemantic.
  ///
  /// In en, this message translates to:
  /// **'Show monthly spend'**
  String get heroToggleMonthSemantic;

  /// No description provided for @heroToggleYearSemantic.
  ///
  /// In en, this message translates to:
  /// **'Show yearly estimate'**
  String get heroToggleYearSemantic;

  /// No description provided for @upcomingBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Up'**
  String get upcomingBillsTitle;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @upcomingBillsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bills scheduled yet.'**
  String get upcomingBillsEmpty;

  /// No description provided for @categoryAllocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get categoryAllocationTitle;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @donutTapToReset.
  ///
  /// In en, this message translates to:
  /// **'Tap again to view overall total'**
  String get donutTapToReset;

  /// No description provided for @donutTapToFocus.
  ///
  /// In en, this message translates to:
  /// **'Tap a slice or category to focus'**
  String get donutTapToFocus;

  /// No description provided for @donutCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String donutCategoryCount(int count);

  /// No description provided for @donutServiceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 service} other{{count} services}}'**
  String donutServiceCount(int count);

  /// No description provided for @categoryFallbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryFallbackLabel;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing Schedule'**
  String get calendarTitle;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get calendarWeekdayMon;

  /// No description provided for @calendarWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get calendarWeekdayTue;

  /// No description provided for @calendarWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get calendarWeekdayWed;

  /// No description provided for @calendarWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get calendarWeekdayThu;

  /// No description provided for @calendarWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get calendarWeekdayFri;

  /// No description provided for @calendarWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get calendarWeekdaySat;

  /// No description provided for @calendarWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get calendarWeekdaySun;

  /// No description provided for @calendarDaySemanticBills.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, {count, plural, =1{1 bill} other{{count} bills}}'**
  String calendarDaySemanticBills(int day, int count);

  /// No description provided for @calendarDaySemantic.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String calendarDaySemantic(int day);

  /// No description provided for @calendarSelectedDate.
  ///
  /// In en, this message translates to:
  /// **'{shortMonth} {day}'**
  String calendarSelectedDate(int day, String shortMonth);

  /// No description provided for @calendarMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {monthLabel}'**
  String calendarMonthTotal(String monthLabel);

  /// No description provided for @calendarAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get calendarAll;

  /// No description provided for @calendarBillCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String calendarBillCount(int count);

  /// No description provided for @calendarEmptyDay.
  ///
  /// In en, this message translates to:
  /// **'No bills due on {shortMonth} {day}.'**
  String calendarEmptyDay(int day, String shortMonth);

  /// No description provided for @calendarEmptyMonth.
  ///
  /// In en, this message translates to:
  /// **'No active bills this month.'**
  String get calendarEmptyMonth;

  /// No description provided for @savingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings Simulator'**
  String get savingsTitle;

  /// No description provided for @savingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select services you\'re considering pausing to see your monthly and yearly savings.'**
  String get savingsSubtitle;

  /// No description provided for @savingsPotentialMonthly.
  ///
  /// In en, this message translates to:
  /// **'Potential Savings / Mo'**
  String get savingsPotentialMonthly;

  /// No description provided for @savingsPercentSaved.
  ///
  /// In en, this message translates to:
  /// **'{percent}% saved'**
  String savingsPercentSaved(int percent);

  /// No description provided for @savingsYearlyAndSelected.
  ///
  /// In en, this message translates to:
  /// **'Equals {amount}/yr · {count} selected'**
  String savingsYearlyAndSelected(String amount, int count);

  /// No description provided for @savingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active subscriptions to simulate yet.'**
  String get savingsEmpty;

  /// No description provided for @savingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get savingsReset;

  /// No description provided for @savingsSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select to Simulate'**
  String get savingsSelectPrompt;

  /// No description provided for @savingsPauseAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pause 1 Subscription} other{Pause {count} Subscriptions}}'**
  String savingsPauseAction(int count);

  /// No description provided for @savingsPausedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription paused} other{{count} subscriptions paused}} · Saving {amount}/mo'**
  String savingsPausedSnackBar(int count, String amount);

  /// No description provided for @perMonthShort.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get perMonthShort;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersActiveSummary.
  ///
  /// In en, this message translates to:
  /// **'{enabled} of {total} active subscriptions have reminders'**
  String remindersActiveSummary(int enabled, int total);

  /// No description provided for @remindersDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default for New Subscriptions'**
  String get remindersDefaultLabel;

  /// No description provided for @remindersStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Active Reminders'**
  String get remindersStatusSection;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active subscriptions yet.'**
  String get remindersEmpty;

  /// No description provided for @remindersDueMeta.
  ///
  /// In en, this message translates to:
  /// **'{lead} · Due {date}'**
  String remindersDueMeta(String lead, String date);

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders off'**
  String get remindersOff;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data (CSV)'**
  String get exportTitle;

  /// No description provided for @exportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}} · {fileName}'**
  String exportSubtitle(int count, String fileName);

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subscription data to export yet.'**
  String get exportEmpty;

  /// No description provided for @exportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share CSV File'**
  String get exportShareTitle;

  /// No description provided for @exportShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send via WhatsApp, Gmail, Drive, or any app'**
  String get exportShareSubtitle;

  /// No description provided for @exportSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save to Device'**
  String get exportSaveTitle;

  /// No description provided for @exportSaveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save to Download/SubWise or choose a folder'**
  String get exportSaveSubtitle;

  /// No description provided for @exportCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy CSV Text'**
  String get exportCopyTitle;

  /// No description provided for @exportCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard to paste into Excel or Sheets'**
  String get exportCopySubtitle;

  /// No description provided for @exportSavedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'CSV saved to {path}'**
  String exportSavedSnackBar(String path);

  /// No description provided for @exportShareError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share CSV file. Try Save or Copy instead.'**
  String get exportShareError;

  /// No description provided for @exportSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save CSV file to device.'**
  String get exportSaveError;

  /// No description provided for @exportCopiedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'Copied CSV ({count, plural, =1{1 subscription} other{{count} subscriptions}}) to clipboard.'**
  String exportCopiedSnackBar(int count);

  /// No description provided for @mySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'My Subscriptions'**
  String get mySubscriptions;

  /// No description provided for @addSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add Subscription'**
  String get addSubscription;

  /// No description provided for @editSubscription.
  ///
  /// In en, this message translates to:
  /// **'Edit Subscription'**
  String get editSubscription;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search subscriptions...'**
  String get searchHint;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchTooltip;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @searchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTooltip;

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String filterAll(int count);

  /// No description provided for @inactiveSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get inactiveSectionHeader;

  /// No description provided for @inactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get inactiveBadge;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet.'**
  String get emptyTitle;

  /// No description provided for @emptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track your streaming, utilities, or work tools to see your monthly spend here.'**
  String get emptySubtitle;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get notFoundTitle;

  /// No description provided for @notFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword or filter.'**
  String get notFoundSubtitle;

  /// No description provided for @resetSearch.
  ///
  /// In en, this message translates to:
  /// **'Reset Search'**
  String get resetSearch;

  /// No description provided for @sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort Subscriptions'**
  String get sortTitle;

  /// No description provided for @sortNearestDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get sortNearestDueTitle;

  /// No description provided for @sortNearestDueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show bills coming up soonest'**
  String get sortNearestDueSubtitle;

  /// No description provided for @sortHighestPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Highest price'**
  String get sortHighestPriceTitle;

  /// No description provided for @sortHighestPriceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From largest to smallest amount'**
  String get sortHighestPriceSubtitle;

  /// No description provided for @sortLowestPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get sortLowestPriceTitle;

  /// No description provided for @sortLowestPriceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From smallest to largest amount'**
  String get sortLowestPriceSubtitle;

  /// No description provided for @sortNameAzTitle.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAzTitle;

  /// No description provided for @sortNameAzSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sort services alphabetically'**
  String get sortNameAzSubtitle;

  /// No description provided for @quickAddHeader.
  ///
  /// In en, this message translates to:
  /// **'QUICK-ADD PRESETS'**
  String get quickAddHeader;

  /// No description provided for @serviceName.
  ///
  /// In en, this message translates to:
  /// **'Service Name'**
  String get serviceName;

  /// No description provided for @serviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Netflix, Spotify, ChatGPT'**
  String get serviceNameHint;

  /// No description provided for @priceAndCurrency.
  ///
  /// In en, this message translates to:
  /// **'Price & Currency'**
  String get priceAndCurrency;

  /// No description provided for @billingCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing Cycle'**
  String get billingCycle;

  /// No description provided for @cycleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get cycleWeekly;

  /// No description provided for @cycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get cycleMonthly;

  /// No description provided for @cycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get cycleYearly;

  /// No description provided for @cycleUnitWeekly.
  ///
  /// In en, this message translates to:
  /// **'/ week'**
  String get cycleUnitWeekly;

  /// No description provided for @cycleUnitMonthly.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get cycleUnitMonthly;

  /// No description provided for @cycleUnitYearly.
  ///
  /// In en, this message translates to:
  /// **'/ year'**
  String get cycleUnitYearly;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @pickStartDateHelp.
  ///
  /// In en, this message translates to:
  /// **'Select Start Date'**
  String get pickStartDateHelp;

  /// No description provided for @selectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAction;

  /// No description provided for @nextDuePreview.
  ///
  /// In en, this message translates to:
  /// **'Next due: {date}'**
  String nextDuePreview(String date);

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @newCategoryAction.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategoryAction;

  /// No description provided for @selectCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategoryHint;

  /// No description provided for @categoryRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please choose a category'**
  String get categoryRequiredError;

  /// No description provided for @enableReminder.
  ///
  /// In en, this message translates to:
  /// **'Enable Reminder'**
  String get enableReminder;

  /// No description provided for @remindBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me before due date:'**
  String get remindBeforeLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional notes (e.g. plan tier or account email)'**
  String get notesHint;

  /// No description provided for @monthlyEquivalentColon.
  ///
  /// In en, this message translates to:
  /// **'Monthly equivalent:'**
  String get monthlyEquivalentColon;

  /// No description provided for @saveSubscription.
  ///
  /// In en, this message translates to:
  /// **'Save Subscription'**
  String get saveSubscription;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive amount'**
  String get invalidPrice;

  /// No description provided for @savedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved!'**
  String get savedSuccess;

  /// No description provided for @deletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get deletedSuccess;

  /// No description provided for @subscriptionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Subscription not found.'**
  String get subscriptionNotFound;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @statusActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Status: Active'**
  String get statusActiveTitle;

  /// No description provided for @statusPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Status: Paused'**
  String get statusPausedTitle;

  /// No description provided for @statusActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Included in monthly total & reminders'**
  String get statusActiveSubtitle;

  /// No description provided for @statusPausedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Excluded from monthly total'**
  String get statusPausedSubtitle;

  /// No description provided for @monthlyEquivalent.
  ///
  /// In en, this message translates to:
  /// **'Monthly Equivalent'**
  String get monthlyEquivalent;

  /// No description provided for @yearlyEquivalent.
  ///
  /// In en, this message translates to:
  /// **'Yearly Equivalent'**
  String get yearlyEquivalent;

  /// No description provided for @billingDate.
  ///
  /// In en, this message translates to:
  /// **'Next Billing Date'**
  String get billingDate;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderActiveSameDay.
  ///
  /// In en, this message translates to:
  /// **'On (Same day)'**
  String get reminderActiveSameDay;

  /// No description provided for @reminderActiveDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'On ({days, plural, =1{1 day before} other{{days} days before}})'**
  String reminderActiveDaysBefore(int days);

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @deleteSubscription.
  ///
  /// In en, this message translates to:
  /// **'Delete Subscription'**
  String get deleteSubscription;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Subscription?'**
  String get deleteTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your list. This can\'t be undone.'**
  String deleteConfirmMessage(String name);

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @toggleStatusError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update status: {message}'**
  String toggleStatusError(String message);

  /// No description provided for @subscriptionActivated.
  ///
  /// In en, this message translates to:
  /// **'Subscription resumed.'**
  String get subscriptionActivated;

  /// No description provided for @subscriptionPaused.
  ///
  /// In en, this message translates to:
  /// **'Subscription paused.'**
  String get subscriptionPaused;

  /// No description provided for @deleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {message}'**
  String deleteError(String message);

  /// No description provided for @urgencyOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get urgencyOverdue;

  /// No description provided for @urgencyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get urgencyToday;

  /// No description provided for @urgencyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get urgencyTomorrow;

  /// No description provided for @urgencyInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String urgencyInDays(int days);

  /// No description provided for @relativeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get relativeToday;

  /// No description provided for @relativeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get relativeTomorrow;

  /// No description provided for @relativeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get relativeYesterday;

  /// No description provided for @relativeInDays.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String relativeInDays(int days);

  /// No description provided for @relativeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String relativeDaysAgo(int days);

  /// No description provided for @countdownOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {days, plural, =1{1 day} other{{days} days}}'**
  String countdownOverdue(int days);

  /// No description provided for @countdownDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get countdownDueToday;

  /// No description provided for @countdownDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get countdownDueTomorrow;

  /// No description provided for @countdownInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String countdownInDays(int days);

  /// No description provided for @reminderChipSameDay.
  ///
  /// In en, this message translates to:
  /// **'Same day'**
  String get reminderChipSameDay;

  /// No description provided for @reminderChipDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String reminderChipDaysBefore(int days);

  /// No description provided for @reminderDetailSameDay.
  ///
  /// In en, this message translates to:
  /// **'On billing day at 09:00'**
  String get reminderDetailSameDay;

  /// No description provided for @reminderDetailDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before due date at 09:00} other{{days} days before due date at 09:00}}'**
  String reminderDetailDaysBefore(int days);

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @addCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategoryTooltip;

  /// No description provided for @newButton.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newButton;

  /// No description provided for @categoriesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load categories: {error}'**
  String categoriesLoadError(String error);

  /// No description provided for @categoryBuiltInBadge.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get categoryBuiltInBadge;

  /// No description provided for @categoryCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get categoryCustomBadge;

  /// No description provided for @categoryCustomIconBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom Icon'**
  String get categoryCustomIconBadge;

  /// No description provided for @editItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editItemTooltip(String name);

  /// No description provided for @deleteItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteItemTooltip(String name);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" will be deleted. Subscriptions using it will stay safe.'**
  String deleteCategoryBody(String name);

  /// No description provided for @categoryDeletedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\".'**
  String categoryDeletedSnackBar(String name);

  /// No description provided for @categoryEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categoryEditorEditTitle;

  /// No description provided for @categoryEditorCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoryEditorCreateTitle;

  /// No description provided for @categoryEditorDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize the accent color or upload a custom icon.'**
  String get categoryEditorDefaultSubtitle;

  /// No description provided for @categoryEditorCustomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your own category with an optional custom icon.'**
  String get categoryEditorCustomSubtitle;

  /// No description provided for @categoryUploadIcon.
  ///
  /// In en, this message translates to:
  /// **'Upload Icon'**
  String get categoryUploadIcon;

  /// No description provided for @categoryChangeIcon.
  ///
  /// In en, this message translates to:
  /// **'Change Icon'**
  String get categoryChangeIcon;

  /// No description provided for @categoryRemoveIcon.
  ///
  /// In en, this message translates to:
  /// **'Remove Icon'**
  String get categoryRemoveIcon;

  /// No description provided for @categoryIconHelperDefault.
  ///
  /// In en, this message translates to:
  /// **'Optional. Removing it restores the built-in icon.'**
  String get categoryIconHelperDefault;

  /// No description provided for @categoryIconHelperCustom.
  ///
  /// In en, this message translates to:
  /// **'Optional. Without an icon, the default Other icon is used.'**
  String get categoryIconHelperCustom;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gym & Fitness'**
  String get categoryNameHint;

  /// No description provided for @categoryNameLockedHelper.
  ///
  /// In en, this message translates to:
  /// **'Built-in category names can\'t be renamed.'**
  String get categoryNameLockedHelper;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a category name'**
  String get categoryNameRequired;

  /// No description provided for @categoryAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get categoryAccentColor;

  /// No description provided for @categoryPickColorSemantic.
  ///
  /// In en, this message translates to:
  /// **'Choose color {hex}'**
  String categoryPickColorSemantic(String hex);

  /// No description provided for @categoryPickImageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t pick image file. Please try again.'**
  String get categoryPickImageError;

  /// No description provided for @categorySaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Category'**
  String get categorySaveButton;

  /// No description provided for @catStreaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get catStreaming;

  /// No description provided for @catProductivity.
  ///
  /// In en, this message translates to:
  /// **'Productivity'**
  String get catProductivity;

  /// No description provided for @catHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get catHousehold;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get catGaming;

  /// No description provided for @catEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get catEducation;

  /// No description provided for @catCloudHosting.
  ///
  /// In en, this message translates to:
  /// **'Cloud & Hosting'**
  String get catCloudHosting;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'GENERAL'**
  String get settingsSectionGeneral;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'DATA & BACKUP'**
  String get settingsSectionData;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY & ABOUT'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred display language'**
  String get settingsLanguageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @settingsLanguageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language switched to English.'**
  String get settingsLanguageChanged;

  /// No description provided for @settingsPrimaryCurrency.
  ///
  /// In en, this message translates to:
  /// **'Primary Currency'**
  String get settingsPrimaryCurrency;

  /// No description provided for @settingsCurrencySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Primary Currency'**
  String get settingsCurrencySheetTitle;

  /// No description provided for @settingsCurrencySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All spending summaries will be converted to this currency.'**
  String get settingsCurrencySheetSubtitle;

  /// No description provided for @settingsCurrencyChanged.
  ///
  /// In en, this message translates to:
  /// **'Primary currency updated to {code}.'**
  String settingsCurrencyChanged(String code);

  /// No description provided for @settingsRatesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading reference rates...'**
  String get settingsRatesLoading;

  /// No description provided for @settingsRatesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Offline rates not yet available'**
  String get settingsRatesUnavailable;

  /// No description provided for @settingsRatesOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline mode (last updated {time})'**
  String settingsRatesOffline(String time);

  /// No description provided for @settingsRatesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Rates updated {time}'**
  String settingsRatesUpdated(String time);

  /// No description provided for @settingsRefreshRates.
  ///
  /// In en, this message translates to:
  /// **'Refresh Rates'**
  String get settingsRefreshRates;

  /// No description provided for @settingsRatesRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates updated.'**
  String get settingsRatesRefreshed;

  /// No description provided for @settingsRatesStale.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Using saved exchange rates.'**
  String get settingsRatesStale;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsDefaultReminder.
  ///
  /// In en, this message translates to:
  /// **'Default Reminder'**
  String get settingsDefaultReminder;

  /// No description provided for @settingsDefaultReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default alert timing for new subscriptions'**
  String get settingsDefaultReminderSubtitle;

  /// No description provided for @settingsReminderSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Reminder'**
  String get settingsReminderSheetTitle;

  /// No description provided for @settingsReminderSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applied automatically whenever you add a new subscription.'**
  String get settingsReminderSheetSubtitle;

  /// No description provided for @settingsDefaultReminderChanged.
  ///
  /// In en, this message translates to:
  /// **'Default reminder set to {label}.'**
  String settingsDefaultReminderChanged(String label);

  /// No description provided for @settingsManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get settingsManageCategories;

  /// No description provided for @settingsManageCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add custom categories & upload icons'**
  String get settingsManageCategoriesSubtitle;

  /// No description provided for @settingsNotificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Notification Permission'**
  String get settingsNotificationPermission;

  /// No description provided for @settingsNotificationChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking permission status...'**
  String get settingsNotificationChecking;

  /// No description provided for @settingsNotificationActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active — Local reminders scheduled at 09:00'**
  String get settingsNotificationActiveSubtitle;

  /// No description provided for @settingsNotificationDisabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Not allowed — Tap to enable'**
  String get settingsNotificationDisabledSubtitle;

  /// No description provided for @settingsStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get settingsStatusActive;

  /// No description provided for @settingsStatusSetup.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get settingsStatusSetup;

  /// No description provided for @settingsNotificationSynced.
  ///
  /// In en, this message translates to:
  /// **'Notifications are active. All reminders synced.'**
  String get settingsNotificationSynced;

  /// No description provided for @settingsNotificationEnabled.
  ///
  /// In en, this message translates to:
  /// **'Bill reminders enabled.'**
  String get settingsNotificationEnabled;

  /// No description provided for @settingsNotificationDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. You can enable it in device settings.'**
  String get settingsNotificationDenied;

  /// No description provided for @settingsExportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data (CSV)'**
  String get settingsExportCsvTitle;

  /// No description provided for @settingsExportCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or share your full subscription list'**
  String get settingsExportCsvSubtitle;

  /// No description provided for @settingsExportCsvError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export CSV data. Please try again.'**
  String get settingsExportCsvError;

  /// No description provided for @settingsDeleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase All Data'**
  String get settingsDeleteAllTitle;

  /// No description provided for @settingsDeleteAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove all subscriptions, cached rates, and reminders'**
  String get settingsDeleteAllSubtitle;

  /// No description provided for @settingsDeleteAllDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase All Data?'**
  String get settingsDeleteAllDialogTitle;

  /// No description provided for @settingsDeleteAllDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes all subscriptions, cached exchange rates, and scheduled reminders.'**
  String get settingsDeleteAllDialogBody;

  /// No description provided for @settingsDeleteAllConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type {keyword} to confirm:'**
  String settingsDeleteAllConfirmPrompt(String keyword);

  /// No description provided for @settingsDeleteAllKeyword.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get settingsDeleteAllKeyword;

  /// No description provided for @settingsDeleteAllConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Erase Permanently'**
  String get settingsDeleteAllConfirmButton;

  /// No description provided for @settingsDeleteAllSuccess.
  ///
  /// In en, this message translates to:
  /// **'All subscriptions and cached rates have been erased.'**
  String get settingsDeleteAllSuccess;

  /// No description provided for @settingsDeleteAllError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t erase data. Please try again.'**
  String get settingsDeleteAllError;

  /// No description provided for @settingsLocalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Privacy'**
  String get settingsLocalPrivacyTitle;

  /// No description provided for @settingsLocalPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'100% stored locally in SQLite with zero tracking'**
  String get settingsLocalPrivacySubtitle;

  /// No description provided for @settingsRateSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate Source'**
  String get settingsRateSourceTitle;

  /// No description provided for @settingsRateSourceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'European Central Bank via Frankfurter API v2'**
  String get settingsRateSourceSubtitle;

  /// No description provided for @settingsSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support SubWise'**
  String get settingsSupportTitle;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee or view creator links on Lynk.id'**
  String get settingsSupportSubtitle;

  /// No description provided for @settingsSourceCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source (GPL-3.0)'**
  String get settingsSourceCodeTitle;

  /// No description provided for @settingsSourceCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View & audit source code on GitHub'**
  String get settingsSourceCodeSubtitle;

  /// No description provided for @settingsLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard: {url}'**
  String settingsLinkCopied(String url);

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get settingsAppVersion;

  /// No description provided for @privacySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'SubWise Local Privacy'**
  String get privacySheetTitle;

  /// No description provided for @privacySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Built local-first so your financial records always belong to you.'**
  String get privacySheetSubtitle;

  /// No description provided for @privacyItem1Title.
  ///
  /// In en, this message translates to:
  /// **'100% Local SQLite Storage'**
  String get privacyItem1Title;

  /// No description provided for @privacyItem1Desc.
  ///
  /// In en, this message translates to:
  /// **'All subscriptions, categories, and notes live directly in a private database on your device.'**
  String get privacyItem1Desc;

  /// No description provided for @privacyItem2Title.
  ///
  /// In en, this message translates to:
  /// **'No Account & Zero Tracking'**
  String get privacyItem2Title;

  /// No description provided for @privacyItem2Desc.
  ///
  /// In en, this message translates to:
  /// **'SubWise collects no analytics, no personal data, and never syncs your records to external servers.'**
  String get privacyItem2Desc;

  /// No description provided for @privacyItem3Title.
  ///
  /// In en, this message translates to:
  /// **'Anonymous Exchange Rates'**
  String get privacyItem3Title;

  /// No description provided for @privacyItem3Desc.
  ///
  /// In en, this message translates to:
  /// **'Internet access is only used to fetch public ECB reference rates via Frankfurter API v2 without identifiers.'**
  String get privacyItem3Desc;

  /// No description provided for @privacyItem4Title.
  ///
  /// In en, this message translates to:
  /// **'Private Category Icons'**
  String get privacyItem4Title;

  /// No description provided for @privacyItem4Desc.
  ///
  /// In en, this message translates to:
  /// **'Custom icons use the system photo picker with no storage permission and stay private on your device.'**
  String get privacyItem4Desc;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got It'**
  String get gotIt;

  /// No description provided for @rationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Never Miss a Renewal'**
  String get rationaleTitle;

  /// No description provided for @rationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on local reminders so you always have time to review or cancel before auto-renewal kicks in.'**
  String get rationaleBody;

  /// No description provided for @rationaleFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Timely 09:00 Local Alerts'**
  String get rationaleFeature1Title;

  /// No description provided for @rationaleFeature1Desc.
  ///
  /// In en, this message translates to:
  /// **'Delivered in your local time zone a few days before each due date.'**
  String get rationaleFeature1Desc;

  /// No description provided for @rationaleFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'100% On-Device Privacy'**
  String get rationaleFeature2Title;

  /// No description provided for @rationaleFeature2Desc.
  ///
  /// In en, this message translates to:
  /// **'All reminders are scheduled locally — no cloud account or tracking servers.'**
  String get rationaleFeature2Desc;

  /// No description provided for @rationaleFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Always in Your Control'**
  String get rationaleFeature3Title;

  /// No description provided for @rationaleFeature3Desc.
  ///
  /// In en, this message translates to:
  /// **'Customize lead times per subscription or turn reminders off anytime in Settings.'**
  String get rationaleFeature3Desc;

  /// No description provided for @rationaleAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow Reminders'**
  String get rationaleAllow;

  /// No description provided for @rationaleLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get rationaleLater;

  /// No description provided for @currencyNameIDR.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Rupiah'**
  String get currencyNameIDR;

  /// No description provided for @currencyNameUSD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyNameUSD;

  /// No description provided for @currencyNameEUR.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyNameEUR;

  /// No description provided for @currencyNameSGD.
  ///
  /// In en, this message translates to:
  /// **'Singapore Dollar'**
  String get currencyNameSGD;

  /// No description provided for @currencyNameGBP.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get currencyNameGBP;

  /// No description provided for @currencyNameJPY.
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get currencyNameJPY;

  /// No description provided for @currencyNameAUD.
  ///
  /// In en, this message translates to:
  /// **'Australian Dollar'**
  String get currencyNameAUD;

  /// No description provided for @currencyNameMYR.
  ///
  /// In en, this message translates to:
  /// **'Malaysian Ringgit'**
  String get currencyNameMYR;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Bill Reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatic reminders before subscription renewal dates'**
  String get notifChannelDesc;

  /// No description provided for @notifBillTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is renewing soon'**
  String notifBillTitle(String name);

  /// No description provided for @notifBillBodyToday.
  ///
  /// In en, this message translates to:
  /// **'Your {amount} renewal is due today.'**
  String notifBillBodyToday(String amount);

  /// No description provided for @notifBillBodyInDays.
  ///
  /// In en, this message translates to:
  /// **'Your {amount} renewal is coming up in {days, plural, =1{1 day} other{{days} days}}.'**
  String notifBillBodyInDays(String amount, int days);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'id': return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
