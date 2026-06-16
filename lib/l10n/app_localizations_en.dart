// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dairy App';

  @override
  String get splashTapToContinue => 'Tap anywhere to continue';

  @override
  String get splashTagline => 'Fresh milk, simplified daily tracking.';

  @override
  String get navToday => 'Today';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navMonth => 'Month';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeTitle => 'Daily Milk Entry';

  @override
  String get moreOptionsTooltip => 'More options';

  @override
  String get themeSystem => 'Theme: System';

  @override
  String get themeLight => 'Theme: Light';

  @override
  String get themeDark => 'Theme: Dark';

  @override
  String get openProfile => 'Open profile';

  @override
  String get copyPreviousDay => 'Copy from previous day';

  @override
  String get markAllPresent => 'Mark all delivered';

  @override
  String get dialogCopyPreviousTitle => 'Copy from previous day?';

  @override
  String dialogCopyPreviousBody(Object shift, Object fromDate, Object toDate) {
    return 'Copy $shift route entries from $fromDate to $toDate.';
  }

  @override
  String get overwriteExistingTitle => 'Overwrite existing entries';

  @override
  String get overwriteExistingSubtitle =>
      'If off, customers who already have a row for the target day are skipped.';

  @override
  String get cancel => 'Cancel';

  @override
  String get copy => 'Copy';

  @override
  String get overwriteRowsTitle => 'Overwrite existing rows?';

  @override
  String get overwriteRowsBody =>
      'Existing milk entries for this date will be replaced with values from the previous day. This cannot be undone automatically.';

  @override
  String get overwrite => 'Overwrite';

  @override
  String snackCopyResult(Object applied, Object skipped) {
    return 'Copied: $applied updated, $skipped skipped.';
  }

  @override
  String snackCopyFailed(Object error) {
    return 'Copy failed: $error';
  }

  @override
  String get dialogMarkEveryoneTitle => 'Mark everyone delivered?';

  @override
  String dialogMarkEveryoneBody(Object shift, Object date) {
    return 'For $shift on $date: adds a delivered (0 L) row where missing, and turns not-delivered rows into delivered with 0 L. Existing delivered rows are left as-is.';
  }

  @override
  String get markAllPresentButton => 'Mark all delivered';

  @override
  String snackMarkUpdated(Object count) {
    return 'Updated $count customer(s).';
  }

  @override
  String snackMarkFailed(Object error) {
    return 'Could not update: $error';
  }

  @override
  String get homeErrorLoad =>
      'Could not load today\'s list. Check your connection and try again in a moment.';

  @override
  String get retry => 'Retry';

  @override
  String get shiftMorning => 'Morning';

  @override
  String get shiftEvening => 'Evening';

  @override
  String get searchCustomerHint => 'Search customer by name';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String noShiftCustomers(Object shift) {
    return 'No $shift customers';
  }

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get hintAddCustomersShift =>
      'Switch shift above or add customers for this route in the Customers tab.';

  @override
  String get hintAddCustomersEmpty =>
      'Add customers from the Customers tab to start recording milk delivery.';

  @override
  String get addCustomers => 'Add customers';

  @override
  String get noNameMatches => 'No name matches';

  @override
  String get customerSave => 'Save';

  @override
  String get customerPresent => 'Delivered';

  @override
  String get customerAbsent => 'Not delivered';

  @override
  String get milkAmount => 'Milk amount';

  @override
  String get otherAmount => 'Other';

  @override
  String get typeAmount => 'Type amount';

  @override
  String get amountHint => 'e.g. 1.75';

  @override
  String get customerRowHintPresent =>
      'Choose an amount from the list or Other, then tap Save.';

  @override
  String get customerRowHintAbsent =>
      'Not delivered is saved when you switch above.';

  @override
  String couldNotSave(Object error) {
    return 'Could not save: $error';
  }

  @override
  String get milkCow => 'Cow';

  @override
  String get milkBuffalo => 'Buffalo';

  @override
  String get customersTitle => 'Customers';

  @override
  String get menuExportTooltip => 'Export, backup, profile';

  @override
  String get exportCsv => 'Export CSV (share)';

  @override
  String get shareDatabase => 'Share database file';

  @override
  String get openBusinessProfile => 'Business profile (UPI)';

  @override
  String get deleteCustomerTitle => 'Delete customer?';

  @override
  String deleteCustomerBodyHistory(Object name, Object count) {
    return '$name has $count delivery record(s). Deleting will remove the customer and all their delivery history.';
  }

  @override
  String deleteCustomerBodySimple(Object name) {
    return 'Remove $name?';
  }

  @override
  String get delete => 'Delete';

  @override
  String exportCsvError(Object error) {
    return 'Could not export CSV: $error';
  }

  @override
  String shareDbError(Object error) {
    return 'Could not share database: $error';
  }

  @override
  String get noCustomers => 'No customers';

  @override
  String get tapToAddCustomer => 'Tap + to add your first customer.';

  @override
  String get searchCustomersHint => 'Search name, phone, address…';

  @override
  String get clear => 'Clear';

  @override
  String get noSearchResults => 'No matches for your search.';

  @override
  String get tryDifferentSearch => 'Try a different keyword.';

  @override
  String get searchByVoiceTooltip => 'Search by voice';

  @override
  String get speechSearchNotAvailable =>
      'Voice search is not available on this device.';

  @override
  String speechSearchError(Object error) {
    return 'Voice search failed: $error';
  }

  @override
  String get addCustomerTooltip => 'Add customer';

  @override
  String get addCustomer => 'Add customer';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get customerNameLabel => 'Name';

  @override
  String get customerPhoneLabel => 'Phone number';

  @override
  String get phoneHintDigits => '10 digits';

  @override
  String get customerAddressLabel => 'Address';

  @override
  String get deliveryShift => 'Delivery shift';

  @override
  String get typeOfMilk => 'Type of milk';

  @override
  String get save => 'Save';

  @override
  String get validationNameRequired => 'Please enter a name';

  @override
  String get validationPhoneEmpty => 'Enter a 10-digit phone number';

  @override
  String get validationPhoneLength => 'Phone must be exactly 10 digits';

  @override
  String get validationPhoneDigits => 'Use numbers only (10 digits)';

  @override
  String get listEditCustomer => 'Edit customer';

  @override
  String get listBill => 'Bill';

  @override
  String get listDelete => 'Delete';

  @override
  String routeSuffix(Object shift) {
    return '$shift route';
  }

  @override
  String billTitle(Object name) {
    return 'Bill · $name';
  }

  @override
  String billPeriodExplanation(Object start, Object end) {
    return 'Milk is counted from $start to $end (delivered days with quantity).';
  }

  @override
  String get shareBillPdfTooltip => 'Share bill as PDF';

  @override
  String get billByMonth => 'By month';

  @override
  String get billDateRange => 'Date range';

  @override
  String get period => 'Period';

  @override
  String get month => 'Month';

  @override
  String get billThrough => 'Bill through';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get totals => 'Totals';

  @override
  String get totalMilk => 'Total milk';

  @override
  String get ratePerLitre => 'Rate per litre';

  @override
  String get totalPayable => 'Total payable';

  @override
  String get rateNegativeError => 'Rate cannot be negative.';

  @override
  String shareBillError(Object error) {
    return 'Could not share bill: $error';
  }

  @override
  String shareBillSubject(Object name) {
    return 'Bill · $name';
  }

  @override
  String get shareBillText => 'Milk bill (PDF).';

  @override
  String get calendarNoRecordDay => 'No record';

  @override
  String calendarLitresSuffix(Object amount) {
    return '$amount litres';
  }

  @override
  String calendarDaySemantics(Object day, Object detail) {
    return 'Day $day, $detail. Tap for details.';
  }

  @override
  String get calendarNoDeliveryYet => 'No delivery recorded for this day yet.';

  @override
  String get calendarMilkDelivered => 'Milk delivered';

  @override
  String get calendarAbsentLong =>
      'Not delivered — no milk was dropped this day.';

  @override
  String get calendarRecordOnToday => 'Record or edit on Today';

  @override
  String get calendarOpensTodayHint =>
      'Opens the Today tab with this date so you can change liters.';

  @override
  String get close => 'Close';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarLegend => 'Legend';

  @override
  String get calendarLegendPresent => 'Milk delivered';

  @override
  String get calendarLegendAbsent => 'Not delivered';

  @override
  String get calendarFooterHint =>
      'Tap any day to see milk amount or delivery status. From that screen you can open Today to edit.';

  @override
  String get monthSummaryTitle => 'Month summary';

  @override
  String get dateRangeTotalsTitle => 'Date range totals';

  @override
  String get monthSegment => 'Month';

  @override
  String get dateRangeSegment => 'Date range';

  @override
  String get noDataMonth => 'No data for this month';

  @override
  String get noDataPeriod => 'No data for this period';

  @override
  String get hintNoDataMonth =>
      'Add customers and record daily deliveries to see totals here.';

  @override
  String get hintNoDataPeriod =>
      'Try a different date range or record deliveries for these days.';

  @override
  String get customerNotFound => 'Customer not found.';

  @override
  String monthRowSubtitle(Object present, Object absent) {
    return 'Delivered: $present days · Not delivered: $absent days';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyNoDeliveries => 'No deliveries recorded for this date.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSectionPersonal => 'Personal';

  @override
  String get profileSectionBusiness => 'Business';

  @override
  String get profileSectionPayment => 'Payment (bills)';

  @override
  String get profileSectionLanguage => 'Language';

  @override
  String get profileOwnerName => 'Your name';

  @override
  String get profileOwnerPhone => 'Your phone';

  @override
  String get profileDairyName => 'Dairy / business name';

  @override
  String get profileUpiId => 'UPI ID';

  @override
  String get profileUpiHint => 'e.g. name@paytm';

  @override
  String get profilePayeeName => 'Payee name (for QR)';

  @override
  String get profilePayeeHint => 'Your name or business';

  @override
  String get profileUpiHelp =>
      'Shown on PDF bills. Leave UPI ID empty to hide payment block. You can use a custom QR image below.';

  @override
  String get profileChooseQr => 'Choose UPI QR image';

  @override
  String get profileRemoveQr => 'Remove QR image';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String profileSaveError(Object error) {
    return 'Could not save: $error';
  }

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get pdfTitleDefault => 'Bill';

  @override
  String pdfTitleWithDairy(Object name) {
    return '$name — Bill';
  }

  @override
  String pdfGenerated(Object dateTime) {
    return 'Generated: $dateTime';
  }

  @override
  String get pdfCustomer => 'Customer';

  @override
  String pdfPhonePrefix(Object phone) {
    return 'Phone: $phone';
  }

  @override
  String get pdfPeriod => 'Period';

  @override
  String get pdfTotals => 'Totals';

  @override
  String get pdfTotalMilk => 'Total milk';

  @override
  String get pdfRatePerLitre => 'Rate per litre';

  @override
  String get pdfTotalPayable => 'Total payable';

  @override
  String get pdfAmountDue => 'Amount due';

  @override
  String get pdfBalanceLineNeutral => 'Opening balance: none';

  @override
  String pdfBalanceLineCredit(Object amount) {
    return 'Opening balance (credit): Rs. $amount';
  }

  @override
  String pdfBalanceLineDebt(Object amount) {
    return 'Opening balance (owed): Rs. $amount';
  }

  @override
  String pdfMilkSubtotalAmount(Object amount) {
    return 'Milk subtotal: Rs. $amount';
  }

  @override
  String pdfAmountDueAmount(Object amount) {
    return 'Amount due: Rs. $amount';
  }

  @override
  String pdfRecordedLine(Object paid, Object closing) {
    return 'Recorded — Paid Rs. $paid, closing balance Rs. $closing';
  }

  @override
  String get billOpeningBalance => 'Opening balance';

  @override
  String get billOpeningCreditDetail => 'Credit reduces this bill';

  @override
  String get billOpeningDebtDetail => 'Debt increases this bill';

  @override
  String get billMilkSubtotal => 'Milk subtotal';

  @override
  String get billAmountDue => 'Amount due';

  @override
  String get billAmountPaid => 'Amount paid';

  @override
  String get billRecordPayment => 'Record payment';

  @override
  String get billUpdatePayment => 'Update payment';

  @override
  String get billPeriodAlreadySettled =>
      'Payment on file — change the amount below and tap Update if you need to correct it.';

  @override
  String get billSettlementSaved => 'Payment recorded. Balance updated.';

  @override
  String get billSettlementUpdated => 'Payment updated. Balance adjusted.';

  @override
  String get billSettlementDuplicate =>
      'A payment for this period was already recorded.';

  @override
  String get billPaidInvalid => 'Enter a valid amount paid';

  @override
  String get pdfDailyDetail => 'Daily detail';

  @override
  String get pdfDateColumn => 'Date';

  @override
  String get pdfLitersColumn => 'Liters';

  @override
  String pdfSummaryLine(Object present, Object absent, Object noEntry) {
    return 'Summary: delivered $present days, not delivered $absent, no entry $noEntry';
  }

  @override
  String get pdfPayViaUpi => 'Pay via UPI';

  @override
  String pdfUpiIdLine(Object id) {
    return 'UPI ID: $id';
  }

  @override
  String get pdfScanQrHint =>
      'Scan this QR with any UPI app (PhonePe, Google Pay, Paytm, etc.) to pay.';

  @override
  String get pdfDayAbsent => 'Not delivered';

  @override
  String get pdfDayNoEntry => 'No entry';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle =>
      'Sign in with Google or your email to sync data across devices.';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authPasswordHint => 'Password (min. 6 characters)';

  @override
  String get authSignInWithEmail => 'Sign in with email';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authNeedAccount => 'Need an account? Register';

  @override
  String get signOut => 'Sign out';

  @override
  String get authCancelled => 'Sign-in was cancelled.';

  @override
  String get authNetworkError =>
      'No internet connection. Check your network and try again.';

  @override
  String authSignInFailed(Object message) {
    return 'Sign-in failed: $message';
  }

  @override
  String authSignOutFailed(Object message) {
    return 'Could not sign out: $message';
  }

  @override
  String get voiceAssistantTitle => 'Voice assistant';

  @override
  String get voiceAssistantHint =>
      'Tap the mic and speak in Hindi, e.g. \"Ramesh ko subah 2 litre doodh diya\"';

  @override
  String get voiceAssistantProcessing => 'AI is processing…';

  @override
  String get voiceAssistantListening => 'Listening…';

  @override
  String get voiceAssistantSuccess => 'Done';

  @override
  String get voiceAssistantError => 'Error';

  @override
  String get voiceAssistantConfirmation => 'Confirmation';

  @override
  String get voiceAssistantPickCustomer => 'Please choose a customer';

  @override
  String get voiceAssistantTryAgain => 'Try again';

  @override
  String get voiceAssistantOpen => 'Voice assistant';
}
