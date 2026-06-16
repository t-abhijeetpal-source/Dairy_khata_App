import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Dairy App'**
  String get appTitle;

  /// No description provided for @splashTapToContinue.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to continue'**
  String get splashTapToContinue;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Fresh milk, simplified daily tracking.'**
  String get splashTagline;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get navMonth;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Milk Entry'**
  String get homeTitle;

  /// No description provided for @moreOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptionsTooltip;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Theme: System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Theme: Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Theme: Dark'**
  String get themeDark;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @copyPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Copy from previous day'**
  String get copyPreviousDay;

  /// No description provided for @markAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Mark all delivered'**
  String get markAllPresent;

  /// No description provided for @dialogCopyPreviousTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy from previous day?'**
  String get dialogCopyPreviousTitle;

  /// No description provided for @dialogCopyPreviousBody.
  ///
  /// In en, this message translates to:
  /// **'Copy {shift} route entries from {fromDate} to {toDate}.'**
  String dialogCopyPreviousBody(Object shift, Object fromDate, Object toDate);

  /// No description provided for @overwriteExistingTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing entries'**
  String get overwriteExistingTitle;

  /// No description provided for @overwriteExistingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If off, customers who already have a row for the target day are skipped.'**
  String get overwriteExistingSubtitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @overwriteRowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing rows?'**
  String get overwriteRowsTitle;

  /// No description provided for @overwriteRowsBody.
  ///
  /// In en, this message translates to:
  /// **'Existing milk entries for this date will be replaced with values from the previous day. This cannot be undone automatically.'**
  String get overwriteRowsBody;

  /// No description provided for @overwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get overwrite;

  /// No description provided for @snackCopyResult.
  ///
  /// In en, this message translates to:
  /// **'Copied: {applied} updated, {skipped} skipped.'**
  String snackCopyResult(Object applied, Object skipped);

  /// No description provided for @snackCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Copy failed: {error}'**
  String snackCopyFailed(Object error);

  /// No description provided for @dialogMarkEveryoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark everyone delivered?'**
  String get dialogMarkEveryoneTitle;

  /// No description provided for @dialogMarkEveryoneBody.
  ///
  /// In en, this message translates to:
  /// **'For {shift} on {date}: adds a delivered (0 L) row where missing, and turns not-delivered rows into delivered with 0 L. Existing delivered rows are left as-is.'**
  String dialogMarkEveryoneBody(Object shift, Object date);

  /// No description provided for @markAllPresentButton.
  ///
  /// In en, this message translates to:
  /// **'Mark all delivered'**
  String get markAllPresentButton;

  /// No description provided for @snackMarkUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {count} customer(s).'**
  String snackMarkUpdated(Object count);

  /// No description provided for @snackMarkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {error}'**
  String snackMarkFailed(Object error);

  /// No description provided for @homeErrorLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load today\'s list. Check your connection and try again in a moment.'**
  String get homeErrorLoad;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @shiftMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get shiftMorning;

  /// No description provided for @shiftEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get shiftEvening;

  /// No description provided for @searchCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'Search customer by name'**
  String get searchCustomerHint;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchTooltip;

  /// No description provided for @noShiftCustomers.
  ///
  /// In en, this message translates to:
  /// **'No {shift} customers'**
  String noShiftCustomers(Object shift);

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @hintAddCustomersShift.
  ///
  /// In en, this message translates to:
  /// **'Switch shift above or add customers for this route in the Customers tab.'**
  String get hintAddCustomersShift;

  /// No description provided for @hintAddCustomersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add customers from the Customers tab to start recording milk delivery.'**
  String get hintAddCustomersEmpty;

  /// No description provided for @addCustomers.
  ///
  /// In en, this message translates to:
  /// **'Add customers'**
  String get addCustomers;

  /// No description provided for @noNameMatches.
  ///
  /// In en, this message translates to:
  /// **'No name matches'**
  String get noNameMatches;

  /// No description provided for @customerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get customerSave;

  /// No description provided for @customerPresent.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get customerPresent;

  /// No description provided for @customerAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not delivered'**
  String get customerAbsent;

  /// No description provided for @milkAmount.
  ///
  /// In en, this message translates to:
  /// **'Milk amount'**
  String get milkAmount;

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherAmount;

  /// No description provided for @typeAmount.
  ///
  /// In en, this message translates to:
  /// **'Type amount'**
  String get typeAmount;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1.75'**
  String get amountHint;

  /// No description provided for @customerRowHintPresent.
  ///
  /// In en, this message translates to:
  /// **'Choose an amount from the list or Other, then tap Save.'**
  String get customerRowHintPresent;

  /// No description provided for @customerRowHintAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not delivered is saved when you switch above.'**
  String get customerRowHintAbsent;

  /// No description provided for @couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String couldNotSave(Object error);

  /// No description provided for @milkCow.
  ///
  /// In en, this message translates to:
  /// **'Cow'**
  String get milkCow;

  /// No description provided for @milkBuffalo.
  ///
  /// In en, this message translates to:
  /// **'Buffalo'**
  String get milkBuffalo;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @menuExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export, backup, profile'**
  String get menuExportTooltip;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV (share)'**
  String get exportCsv;

  /// No description provided for @shareDatabase.
  ///
  /// In en, this message translates to:
  /// **'Share database file'**
  String get shareDatabase;

  /// No description provided for @openBusinessProfile.
  ///
  /// In en, this message translates to:
  /// **'Business profile (UPI)'**
  String get openBusinessProfile;

  /// No description provided for @deleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete customer?'**
  String get deleteCustomerTitle;

  /// No description provided for @deleteCustomerBodyHistory.
  ///
  /// In en, this message translates to:
  /// **'{name} has {count} delivery record(s). Deleting will remove the customer and all their delivery history.'**
  String deleteCustomerBodyHistory(Object name, Object count);

  /// No description provided for @deleteCustomerBodySimple.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String deleteCustomerBodySimple(Object name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @exportCsvError.
  ///
  /// In en, this message translates to:
  /// **'Could not export CSV: {error}'**
  String exportCsvError(Object error);

  /// No description provided for @shareDbError.
  ///
  /// In en, this message translates to:
  /// **'Could not share database: {error}'**
  String shareDbError(Object error);

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers'**
  String get noCustomers;

  /// No description provided for @tapToAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first customer.'**
  String get tapToAddCustomer;

  /// No description provided for @searchCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, address…'**
  String get searchCustomersHint;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matches for your search.'**
  String get noSearchResults;

  /// No description provided for @tryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword.'**
  String get tryDifferentSearch;

  /// No description provided for @searchByVoiceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search by voice'**
  String get searchByVoiceTooltip;

  /// No description provided for @speechSearchNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Voice search is not available on this device.'**
  String get speechSearchNotAvailable;

  /// No description provided for @speechSearchError.
  ///
  /// In en, this message translates to:
  /// **'Voice search failed: {error}'**
  String speechSearchError(Object error);

  /// No description provided for @addCustomerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomerTooltip;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @customerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerNameLabel;

  /// No description provided for @customerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get customerPhoneLabel;

  /// No description provided for @phoneHintDigits.
  ///
  /// In en, this message translates to:
  /// **'10 digits'**
  String get phoneHintDigits;

  /// No description provided for @customerAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get customerAddressLabel;

  /// No description provided for @deliveryShift.
  ///
  /// In en, this message translates to:
  /// **'Delivery shift'**
  String get deliveryShift;

  /// No description provided for @typeOfMilk.
  ///
  /// In en, this message translates to:
  /// **'Type of milk'**
  String get typeOfMilk;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get validationNameRequired;

  /// No description provided for @validationPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit phone number'**
  String get validationPhoneEmpty;

  /// No description provided for @validationPhoneLength.
  ///
  /// In en, this message translates to:
  /// **'Phone must be exactly 10 digits'**
  String get validationPhoneLength;

  /// No description provided for @validationPhoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Use numbers only (10 digits)'**
  String get validationPhoneDigits;

  /// No description provided for @listEditCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get listEditCustomer;

  /// No description provided for @listBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get listBill;

  /// No description provided for @listDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get listDelete;

  /// No description provided for @routeSuffix.
  ///
  /// In en, this message translates to:
  /// **'{shift} route'**
  String routeSuffix(Object shift);

  /// No description provided for @billTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill · {name}'**
  String billTitle(Object name);

  /// No description provided for @billPeriodExplanation.
  ///
  /// In en, this message translates to:
  /// **'Milk is counted from {start} to {end} (delivered days with quantity).'**
  String billPeriodExplanation(Object start, Object end);

  /// No description provided for @shareBillPdfTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share bill as PDF'**
  String get shareBillPdfTooltip;

  /// No description provided for @billByMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get billByMonth;

  /// No description provided for @billDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get billDateRange;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @billThrough.
  ///
  /// In en, this message translates to:
  /// **'Bill through'**
  String get billThrough;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @totals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get totals;

  /// No description provided for @totalMilk.
  ///
  /// In en, this message translates to:
  /// **'Total milk'**
  String get totalMilk;

  /// No description provided for @ratePerLitre.
  ///
  /// In en, this message translates to:
  /// **'Rate per litre'**
  String get ratePerLitre;

  /// No description provided for @totalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get totalPayable;

  /// No description provided for @rateNegativeError.
  ///
  /// In en, this message translates to:
  /// **'Rate cannot be negative.'**
  String get rateNegativeError;

  /// No description provided for @shareBillError.
  ///
  /// In en, this message translates to:
  /// **'Could not share bill: {error}'**
  String shareBillError(Object error);

  /// No description provided for @shareBillSubject.
  ///
  /// In en, this message translates to:
  /// **'Bill · {name}'**
  String shareBillSubject(Object name);

  /// No description provided for @shareBillText.
  ///
  /// In en, this message translates to:
  /// **'Milk bill (PDF).'**
  String get shareBillText;

  /// No description provided for @calendarNoRecordDay.
  ///
  /// In en, this message translates to:
  /// **'No record'**
  String get calendarNoRecordDay;

  /// No description provided for @calendarLitresSuffix.
  ///
  /// In en, this message translates to:
  /// **'{amount} litres'**
  String calendarLitresSuffix(Object amount);

  /// No description provided for @calendarDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, {detail}. Tap for details.'**
  String calendarDaySemantics(Object day, Object detail);

  /// No description provided for @calendarNoDeliveryYet.
  ///
  /// In en, this message translates to:
  /// **'No delivery recorded for this day yet.'**
  String get calendarNoDeliveryYet;

  /// No description provided for @calendarMilkDelivered.
  ///
  /// In en, this message translates to:
  /// **'Milk delivered'**
  String get calendarMilkDelivered;

  /// No description provided for @calendarAbsentLong.
  ///
  /// In en, this message translates to:
  /// **'Not delivered — no milk was dropped this day.'**
  String get calendarAbsentLong;

  /// No description provided for @calendarRecordOnToday.
  ///
  /// In en, this message translates to:
  /// **'Record or edit on Today'**
  String get calendarRecordOnToday;

  /// No description provided for @calendarOpensTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the Today tab with this date so you can change liters.'**
  String get calendarOpensTodayHint;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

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

  /// No description provided for @calendarLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get calendarLegend;

  /// No description provided for @calendarLegendPresent.
  ///
  /// In en, this message translates to:
  /// **'Milk delivered'**
  String get calendarLegendPresent;

  /// No description provided for @calendarLegendAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not delivered'**
  String get calendarLegendAbsent;

  /// No description provided for @calendarFooterHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any day to see milk amount or delivery status. From that screen you can open Today to edit.'**
  String get calendarFooterHint;

  /// No description provided for @monthSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Month summary'**
  String get monthSummaryTitle;

  /// No description provided for @dateRangeTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Date range totals'**
  String get dateRangeTotalsTitle;

  /// No description provided for @monthSegment.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthSegment;

  /// No description provided for @dateRangeSegment.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRangeSegment;

  /// No description provided for @noDataMonth.
  ///
  /// In en, this message translates to:
  /// **'No data for this month'**
  String get noDataMonth;

  /// No description provided for @noDataPeriod.
  ///
  /// In en, this message translates to:
  /// **'No data for this period'**
  String get noDataPeriod;

  /// No description provided for @hintNoDataMonth.
  ///
  /// In en, this message translates to:
  /// **'Add customers and record daily deliveries to see totals here.'**
  String get hintNoDataMonth;

  /// No description provided for @hintNoDataPeriod.
  ///
  /// In en, this message translates to:
  /// **'Try a different date range or record deliveries for these days.'**
  String get hintNoDataPeriod;

  /// No description provided for @customerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Customer not found.'**
  String get customerNotFound;

  /// No description provided for @monthRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delivered: {present} days · Not delivered: {absent} days'**
  String monthRowSubtitle(Object present, Object absent);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No deliveries recorded for this date.'**
  String get historyNoDeliveries;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSectionPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get profileSectionPersonal;

  /// No description provided for @profileSectionBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get profileSectionBusiness;

  /// No description provided for @profileSectionPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment (bills)'**
  String get profileSectionPayment;

  /// No description provided for @profileSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileSectionLanguage;

  /// No description provided for @profileOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileOwnerName;

  /// No description provided for @profileOwnerPhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone'**
  String get profileOwnerPhone;

  /// No description provided for @profileDairyName.
  ///
  /// In en, this message translates to:
  /// **'Dairy / business name'**
  String get profileDairyName;

  /// No description provided for @profileUpiId.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get profileUpiId;

  /// No description provided for @profileUpiHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. name@paytm'**
  String get profileUpiHint;

  /// No description provided for @profilePayeeName.
  ///
  /// In en, this message translates to:
  /// **'Payee name (for QR)'**
  String get profilePayeeName;

  /// No description provided for @profilePayeeHint.
  ///
  /// In en, this message translates to:
  /// **'Your name or business'**
  String get profilePayeeHint;

  /// No description provided for @profileUpiHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on PDF bills. Leave UPI ID empty to hide payment block. You can use a custom QR image below.'**
  String get profileUpiHelp;

  /// No description provided for @profileChooseQr.
  ///
  /// In en, this message translates to:
  /// **'Choose UPI QR image'**
  String get profileChooseQr;

  /// No description provided for @profileRemoveQr.
  ///
  /// In en, this message translates to:
  /// **'Remove QR image'**
  String get profileRemoveQr;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String profileSaveError(Object error);

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @pdfTitleDefault.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get pdfTitleDefault;

  /// No description provided for @pdfTitleWithDairy.
  ///
  /// In en, this message translates to:
  /// **'{name} — Bill'**
  String pdfTitleWithDairy(Object name);

  /// No description provided for @pdfGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated: {dateTime}'**
  String pdfGenerated(Object dateTime);

  /// No description provided for @pdfCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get pdfCustomer;

  /// No description provided for @pdfPhonePrefix.
  ///
  /// In en, this message translates to:
  /// **'Phone: {phone}'**
  String pdfPhonePrefix(Object phone);

  /// No description provided for @pdfPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get pdfPeriod;

  /// No description provided for @pdfTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get pdfTotals;

  /// No description provided for @pdfTotalMilk.
  ///
  /// In en, this message translates to:
  /// **'Total milk'**
  String get pdfTotalMilk;

  /// No description provided for @pdfRatePerLitre.
  ///
  /// In en, this message translates to:
  /// **'Rate per litre'**
  String get pdfRatePerLitre;

  /// No description provided for @pdfTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get pdfTotalPayable;

  /// No description provided for @pdfAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get pdfAmountDue;

  /// No description provided for @pdfBalanceLineNeutral.
  ///
  /// In en, this message translates to:
  /// **'Opening balance: none'**
  String get pdfBalanceLineNeutral;

  /// No description provided for @pdfBalanceLineCredit.
  ///
  /// In en, this message translates to:
  /// **'Opening balance (credit): Rs. {amount}'**
  String pdfBalanceLineCredit(Object amount);

  /// No description provided for @pdfBalanceLineDebt.
  ///
  /// In en, this message translates to:
  /// **'Opening balance (owed): Rs. {amount}'**
  String pdfBalanceLineDebt(Object amount);

  /// No description provided for @pdfMilkSubtotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Milk subtotal: Rs. {amount}'**
  String pdfMilkSubtotalAmount(Object amount);

  /// No description provided for @pdfAmountDueAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount due: Rs. {amount}'**
  String pdfAmountDueAmount(Object amount);

  /// No description provided for @pdfRecordedLine.
  ///
  /// In en, this message translates to:
  /// **'Recorded — Paid Rs. {paid}, closing balance Rs. {closing}'**
  String pdfRecordedLine(Object paid, Object closing);

  /// No description provided for @billOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get billOpeningBalance;

  /// No description provided for @billOpeningCreditDetail.
  ///
  /// In en, this message translates to:
  /// **'Credit reduces this bill'**
  String get billOpeningCreditDetail;

  /// No description provided for @billOpeningDebtDetail.
  ///
  /// In en, this message translates to:
  /// **'Debt increases this bill'**
  String get billOpeningDebtDetail;

  /// No description provided for @billMilkSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Milk subtotal'**
  String get billMilkSubtotal;

  /// No description provided for @billAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get billAmountDue;

  /// No description provided for @billAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get billAmountPaid;

  /// No description provided for @billRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get billRecordPayment;

  /// No description provided for @billUpdatePayment.
  ///
  /// In en, this message translates to:
  /// **'Update payment'**
  String get billUpdatePayment;

  /// No description provided for @billPeriodAlreadySettled.
  ///
  /// In en, this message translates to:
  /// **'Payment on file — change the amount below and tap Update if you need to correct it.'**
  String get billPeriodAlreadySettled;

  /// No description provided for @billSettlementSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded. Balance updated.'**
  String get billSettlementSaved;

  /// No description provided for @billSettlementUpdated.
  ///
  /// In en, this message translates to:
  /// **'Payment updated. Balance adjusted.'**
  String get billSettlementUpdated;

  /// No description provided for @billSettlementDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A payment for this period was already recorded.'**
  String get billSettlementDuplicate;

  /// No description provided for @billPaidInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount paid'**
  String get billPaidInvalid;

  /// No description provided for @pdfDailyDetail.
  ///
  /// In en, this message translates to:
  /// **'Daily detail'**
  String get pdfDailyDetail;

  /// No description provided for @pdfDateColumn.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pdfDateColumn;

  /// No description provided for @pdfLitersColumn.
  ///
  /// In en, this message translates to:
  /// **'Liters'**
  String get pdfLitersColumn;

  /// No description provided for @pdfSummaryLine.
  ///
  /// In en, this message translates to:
  /// **'Summary: delivered {present} days, not delivered {absent}, no entry {noEntry}'**
  String pdfSummaryLine(Object present, Object absent, Object noEntry);

  /// No description provided for @pdfPayViaUpi.
  ///
  /// In en, this message translates to:
  /// **'Pay via UPI'**
  String get pdfPayViaUpi;

  /// No description provided for @pdfUpiIdLine.
  ///
  /// In en, this message translates to:
  /// **'UPI ID: {id}'**
  String pdfUpiIdLine(Object id);

  /// No description provided for @pdfScanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR with any UPI app (PhonePe, Google Pay, Paytm, etc.) to pay.'**
  String get pdfScanQrHint;

  /// No description provided for @pdfDayAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not delivered'**
  String get pdfDayAbsent;

  /// No description provided for @pdfDayNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No entry'**
  String get pdfDayNoEntry;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google or your email to sync data across devices.'**
  String get loginSubtitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password (min. 6 characters)'**
  String get authPasswordHint;

  /// No description provided for @authSignInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get authSignInWithEmail;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authNeedAccount.
  ///
  /// In en, this message translates to:
  /// **'Need an account? Register'**
  String get authNeedAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @authCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authCancelled;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get authNetworkError;

  /// No description provided for @authSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed: {message}'**
  String authSignInFailed(Object message);

  /// No description provided for @authSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out: {message}'**
  String authSignOutFailed(Object message);

  /// No description provided for @voiceAssistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice assistant'**
  String get voiceAssistantTitle;

  /// No description provided for @voiceAssistantHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak in Hindi, e.g. \"Ramesh ko subah 2 litre doodh diya\"'**
  String get voiceAssistantHint;

  /// No description provided for @voiceAssistantProcessing.
  ///
  /// In en, this message translates to:
  /// **'AI is processing…'**
  String get voiceAssistantProcessing;

  /// No description provided for @voiceAssistantListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get voiceAssistantListening;

  /// No description provided for @voiceAssistantSuccess.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get voiceAssistantSuccess;

  /// No description provided for @voiceAssistantError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get voiceAssistantError;

  /// No description provided for @voiceAssistantConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get voiceAssistantConfirmation;

  /// No description provided for @voiceAssistantPickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please choose a customer'**
  String get voiceAssistantPickCustomer;

  /// No description provided for @voiceAssistantTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get voiceAssistantTryAgain;

  /// No description provided for @voiceAssistantOpen.
  ///
  /// In en, this message translates to:
  /// **'Voice assistant'**
  String get voiceAssistantOpen;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
