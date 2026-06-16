// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'डेयरी ऐप';

  @override
  String get splashTapToContinue => 'जारी रखने के लिए कहीं भी टैप करें';

  @override
  String get splashTagline => 'ताज़ा दूध, रोज़ाना हिसाब आसान।';

  @override
  String get navToday => 'आज';

  @override
  String get navCustomers => 'ग्राहक';

  @override
  String get navMonth => 'महीना';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get homeTitle => 'दैनिक दूध एंट्री';

  @override
  String get moreOptionsTooltip => 'और विकल्प';

  @override
  String get themeSystem => 'थीम: सिस्टम';

  @override
  String get themeLight => 'थीम: हल्का';

  @override
  String get themeDark => 'थीम: गहरा';

  @override
  String get openProfile => 'प्रोफ़ाइल खोलें';

  @override
  String get copyPreviousDay => 'पिछले दिन से कॉपी करें';

  @override
  String get markAllPresent => 'सभी को वितरित चिह्नित करें';

  @override
  String get dialogCopyPreviousTitle => 'पिछले दिन से कॉपी करें?';

  @override
  String dialogCopyPreviousBody(Object shift, Object fromDate, Object toDate) {
    return '$shift मार्ग की एंट्री $fromDate से $toDate तक कॉपी करें।';
  }

  @override
  String get overwriteExistingTitle => 'मौजूदा एंट्री अधिलेखित करें';

  @override
  String get overwriteExistingSubtitle =>
      'बंद होने पर, जिन ग्राहकों की उस दिन पहले से पंक्ति है, वे छोड़ दिए जाएंगे।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get overwriteRowsTitle => 'मौजूदा पंक्तियाँ अधिलेखित करें?';

  @override
  String get overwriteRowsBody =>
      'इस तारीख की मौजूदा दूध एंट्री पिछले दिन के मानों से बदल दी जाएँगी। यह स्वतः पूर्ववत नहीं हो सकता।';

  @override
  String get overwrite => 'अधिलेखित करें';

  @override
  String snackCopyResult(Object applied, Object skipped) {
    return 'कॉपी: $applied अपडेट, $skipped छोड़े गए।';
  }

  @override
  String snackCopyFailed(Object error) {
    return 'कॉपी विफल: $error';
  }

  @override
  String get dialogMarkEveryoneTitle => 'सभी को वितरित चिह्नित करें?';

  @override
  String dialogMarkEveryoneBody(Object shift, Object date) {
    return '$date को $shift के लिए: जहाँ रिकॉर्ड नहीं वहाँ वितरित (0 L) पंक्ति जोड़ता है, और वितरित नहीं को 0 L के साथ वितरित करता है। मौजूदा वितरित पंक्तियाँ वैसी ही रहती हैं।';
  }

  @override
  String get markAllPresentButton => 'सभी वितरित';

  @override
  String snackMarkUpdated(Object count) {
    return '$count ग्राहक अपडेट किए गए।';
  }

  @override
  String snackMarkFailed(Object error) {
    return 'अपडेट नहीं हो सका: $error';
  }

  @override
  String get homeErrorLoad =>
      'आज की सूची लोड नहीं हो सकी। इंटरनेट जाँचें और थोड़ी देर बाद दोबारा प्रयास करें।';

  @override
  String get retry => 'पुनः प्रयास';

  @override
  String get shiftMorning => 'सुबह';

  @override
  String get shiftEvening => 'शाम';

  @override
  String get searchCustomerHint => 'नाम से ग्राहक खोजें';

  @override
  String get clearSearchTooltip => 'खोज साफ़ करें';

  @override
  String noShiftCustomers(Object shift) {
    return 'कोई $shift ग्राहक नहीं';
  }

  @override
  String get noCustomersYet => 'अभी कोई ग्राहक नहीं';

  @override
  String get hintAddCustomersShift =>
      'ऊपर शिफ्ट बदलें या ग्राहक टैब में इस मार्ग के ग्राहक जोड़ें।';

  @override
  String get hintAddCustomersEmpty =>
      'दूध डिलीवरी दर्ज करने के लिए ग्राहक टैब से ग्राहक जोड़ें।';

  @override
  String get addCustomers => 'ग्राहक जोड़ें';

  @override
  String get noNameMatches => 'नाम से कोई मेल नहीं';

  @override
  String get customerSave => 'सेव करें';

  @override
  String get customerPresent => 'वितरित';

  @override
  String get customerAbsent => 'वितरित नहीं';

  @override
  String get milkAmount => 'दूध की मात्रा';

  @override
  String get otherAmount => 'अन्य';

  @override
  String get typeAmount => 'मात्रा टाइप करें';

  @override
  String get amountHint => 'उदा. 1.75';

  @override
  String get customerRowHintPresent =>
      'सूची से या अन्य चुनें, फिर सेव टैप करें।';

  @override
  String get customerRowHintAbsent =>
      'ऊपर बदलने पर वितरित नहीं सेव हो जाता है।';

  @override
  String couldNotSave(Object error) {
    return 'सेव नहीं हो सका: $error';
  }

  @override
  String get milkCow => 'गाय';

  @override
  String get milkBuffalo => 'भैंस';

  @override
  String get customersTitle => 'ग्राहक';

  @override
  String get menuExportTooltip => 'निर्यात, बैकअप, प्रोफ़ाइल';

  @override
  String get exportCsv => 'CSV निर्यात (शेयर)';

  @override
  String get shareDatabase => 'डेटाबेस फ़ाइल शेयर करें';

  @override
  String get openBusinessProfile => 'व्यवसाय प्रोफ़ाइल (UPI)';

  @override
  String get deleteCustomerTitle => 'ग्राहक हटाएँ?';

  @override
  String deleteCustomerBodyHistory(Object name, Object count) {
    return '$name के $count डिलीवरी रिकॉर्ड हैं। हटाने पर ग्राहक और पूरा इतिहास मिट जाएगा।';
  }

  @override
  String deleteCustomerBodySimple(Object name) {
    return '$name हटाएँ?';
  }

  @override
  String get delete => 'हटाएँ';

  @override
  String exportCsvError(Object error) {
    return 'CSV निर्यात नहीं हो सका: $error';
  }

  @override
  String shareDbError(Object error) {
    return 'डेटाबेस शेयर नहीं हो सका: $error';
  }

  @override
  String get noCustomers => 'कोई ग्राहक नहीं';

  @override
  String get tapToAddCustomer => 'पहला ग्राहक जोड़ने के लिए + टैप करें।';

  @override
  String get searchCustomersHint => 'नाम, फ़ोन, पता खोजें…';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get noSearchResults => 'आपकी खोज से कोई मेल नहीं।';

  @override
  String get tryDifferentSearch => 'दूसरा कीवर्ड आज़माएँ।';

  @override
  String get searchByVoiceTooltip => 'आवाज़ से खोजें';

  @override
  String get speechSearchNotAvailable =>
      'इस डिवाइस पर आवाज़ से खोज उपलब्ध नहीं है।';

  @override
  String speechSearchError(Object error) {
    return 'आवाज़ खोज विफल: $error';
  }

  @override
  String get addCustomerTooltip => 'ग्राहक जोड़ें';

  @override
  String get addCustomer => 'ग्राहक जोड़ें';

  @override
  String get editCustomer => 'ग्राहक संपादित करें';

  @override
  String get customerNameLabel => 'नाम';

  @override
  String get customerPhoneLabel => 'फ़ोन नंबर';

  @override
  String get phoneHintDigits => '10 अंक';

  @override
  String get customerAddressLabel => 'पता';

  @override
  String get deliveryShift => 'डिलीवरी शिफ्ट';

  @override
  String get typeOfMilk => 'दूध का प्रकार';

  @override
  String get save => 'सेव करें';

  @override
  String get validationNameRequired => 'कृपया नाम दर्ज करें';

  @override
  String get validationPhoneEmpty => '10 अंकों का फ़ोन दर्ज करें';

  @override
  String get validationPhoneLength => 'फ़ोन ठीक 10 अंक होना चाहिए';

  @override
  String get validationPhoneDigits => 'केवल अंक (10 अंक)';

  @override
  String get listEditCustomer => 'ग्राहक संपादित करें';

  @override
  String get listBill => 'बिल';

  @override
  String get listDelete => 'हटाएँ';

  @override
  String routeSuffix(Object shift) {
    return '$shift मार्ग';
  }

  @override
  String billTitle(Object name) {
    return 'बिल · $name';
  }

  @override
  String billPeriodExplanation(Object start, Object end) {
    return 'दूध की गिनती $start से $end तक (मात्रा वाले वितरित दिन)।';
  }

  @override
  String get shareBillPdfTooltip => 'बिल PDF के रूप में शेयर करें';

  @override
  String get billByMonth => 'महीने से';

  @override
  String get billDateRange => 'तारीख सीमा';

  @override
  String get period => 'अवधि';

  @override
  String get month => 'महीना';

  @override
  String get billThrough => 'बिल कहाँ तक';

  @override
  String get from => 'से';

  @override
  String get to => 'तक';

  @override
  String get totals => 'कुल';

  @override
  String get totalMilk => 'कुल दूध';

  @override
  String get ratePerLitre => 'प्रति लीटर दर';

  @override
  String get totalPayable => 'कुल देय';

  @override
  String get rateNegativeError => 'दर ऋणात्मक नहीं हो सकती।';

  @override
  String shareBillError(Object error) {
    return 'बिल शेयर नहीं हो सका: $error';
  }

  @override
  String shareBillSubject(Object name) {
    return 'बिल · $name';
  }

  @override
  String get shareBillText => 'दूध बिल (PDF)।';

  @override
  String get calendarNoRecordDay => 'कोई रिकॉर्ड नहीं';

  @override
  String calendarLitresSuffix(Object amount) {
    return '$amount लीटर';
  }

  @override
  String calendarDaySemantics(Object day, Object detail) {
    return 'दिन $day, $detail। विवरण के लिए टैप करें।';
  }

  @override
  String get calendarNoDeliveryYet => 'इस दिन अभी कोई डिलीवरी दर्ज नहीं।';

  @override
  String get calendarMilkDelivered => 'दूध वितरित';

  @override
  String get calendarAbsentLong => 'वितरित नहीं — इस दिन दूध नहीं पहुँचा।';

  @override
  String get calendarRecordOnToday => 'आज पर दर्ज या संपादित करें';

  @override
  String get calendarOpensTodayHint =>
      'इस तारीख के साथ आज टैब खोलता है ताकि आप लीटर बदल सकें।';

  @override
  String get close => 'बंद करें';

  @override
  String get calendarPrevMonth => 'पिछला महीना';

  @override
  String get calendarNextMonth => 'अगला महीना';

  @override
  String get calendarLegend => 'कुंजी';

  @override
  String get calendarLegendPresent => 'दूध वितरित';

  @override
  String get calendarLegendAbsent => 'वितरित नहीं';

  @override
  String get calendarFooterHint =>
      'किसी भी दिन टैप करें — दूध की मात्रा या डिलीवरी स्थिति देखें। वहाँ से आज खोलकर संपादित करें।';

  @override
  String get monthSummaryTitle => 'महीना सारांश';

  @override
  String get dateRangeTotalsTitle => 'तारीख सीमा कुल';

  @override
  String get monthSegment => 'महीना';

  @override
  String get dateRangeSegment => 'तारीख सीमा';

  @override
  String get noDataMonth => 'इस महीने कोई डेटा नहीं';

  @override
  String get noDataPeriod => 'इस अवधि में कोई डेटा नहीं';

  @override
  String get hintNoDataMonth =>
      'कुल देखने के लिए ग्राहक जोड़ें और दैनिक डिलीवरी दर्ज करें।';

  @override
  String get hintNoDataPeriod =>
      'दूसरी तारीख सीमा आज़माएँ या इन दिनों की डिलीवरी दर्ज करें।';

  @override
  String get customerNotFound => 'ग्राहक नहीं मिला।';

  @override
  String monthRowSubtitle(Object present, Object absent) {
    return 'वितरित: $present दिन · वितरित नहीं: $absent दिन';
  }

  @override
  String get historyTitle => 'इतिहास';

  @override
  String get historyNoDeliveries => 'इस तारीख के लिए कोई डिलीवरी दर्ज नहीं।';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get profileSectionPersonal => 'व्यक्तिगत';

  @override
  String get profileSectionBusiness => 'व्यवसाय';

  @override
  String get profileSectionPayment => 'भुगतान (बिल)';

  @override
  String get profileSectionLanguage => 'भाषा';

  @override
  String get profileOwnerName => 'आपका नाम';

  @override
  String get profileOwnerPhone => 'आपका फ़ोन';

  @override
  String get profileDairyName => 'डेयरी / व्यवसाय का नाम';

  @override
  String get profileUpiId => 'UPI ID';

  @override
  String get profileUpiHint => 'उदा. naam@paytm';

  @override
  String get profilePayeeName => 'प्राप्तकर्ता नाम (QR के लिए)';

  @override
  String get profilePayeeHint => 'आपका नाम या व्यवसाय';

  @override
  String get profileUpiHelp =>
      'PDF बिल पर दिखता है। UPI खाली छोड़ने पर भुगतान ब्लॉक छिपेगा। नीचे कस्टम QR चित्र चुन सकते हैं।';

  @override
  String get profileChooseQr => 'UPI QR चित्र चुनें';

  @override
  String get profileRemoveQr => 'QR चित्र हटाएँ';

  @override
  String get profileSave => 'सेव करें';

  @override
  String get profileSaved => 'प्रोफ़ाइल सेव हो गई';

  @override
  String profileSaveError(Object error) {
    return 'सेव नहीं हो सका: $error';
  }

  @override
  String get languageSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get languageEnglish => 'अंग्रेज़ी';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get pdfTitleDefault => 'बिल';

  @override
  String pdfTitleWithDairy(Object name) {
    return '$name — बिल';
  }

  @override
  String pdfGenerated(Object dateTime) {
    return 'बनाया गया: $dateTime';
  }

  @override
  String get pdfCustomer => 'ग्राहक';

  @override
  String pdfPhonePrefix(Object phone) {
    return 'फ़ोन: $phone';
  }

  @override
  String get pdfPeriod => 'अवधि';

  @override
  String get pdfTotals => 'कुल';

  @override
  String get pdfTotalMilk => 'कुल दूध';

  @override
  String get pdfRatePerLitre => 'प्रति लीटर दर';

  @override
  String get pdfTotalPayable => 'कुल देय';

  @override
  String get pdfAmountDue => 'देय राशि';

  @override
  String get pdfBalanceLineNeutral => 'प्रारंभिक शेष: कोई नहीं';

  @override
  String pdfBalanceLineCredit(Object amount) {
    return 'प्रारंभिक शेष (जमा): ₹ $amount';
  }

  @override
  String pdfBalanceLineDebt(Object amount) {
    return 'प्रारंभिक शेष (बाकी): ₹ $amount';
  }

  @override
  String pdfMilkSubtotalAmount(Object amount) {
    return 'दूध उप-योग: ₹ $amount';
  }

  @override
  String pdfAmountDueAmount(Object amount) {
    return 'देय राशि: ₹ $amount';
  }

  @override
  String pdfRecordedLine(Object paid, Object closing) {
    return 'दर्ज — भुगतान ₹ $paid, अंतिम शेष ₹ $closing';
  }

  @override
  String get billOpeningBalance => 'प्रारंभिक शेष';

  @override
  String get billOpeningCreditDetail => 'जमा इस बिल में कटौती करती है';

  @override
  String get billOpeningDebtDetail => 'बकाया इस बिल में जुड़ता है';

  @override
  String get billMilkSubtotal => 'दूध उप-योग';

  @override
  String get billAmountDue => 'देय राशि';

  @override
  String get billAmountPaid => 'भुगतान राशि';

  @override
  String get billRecordPayment => 'भुगतान दर्ज करें';

  @override
  String get billUpdatePayment => 'भुगतान अपडेट करें';

  @override
  String get billPeriodAlreadySettled =>
      'भुगतान दर्ज है — सुधार के लिए नीचे राशि बदलकर अपडेट दबाएँ।';

  @override
  String get billSettlementSaved => 'भुगतान दर्ज। शेष अपडेट।';

  @override
  String get billSettlementUpdated => 'भुगतान अपडेट। शेष समायोजित।';

  @override
  String get billSettlementDuplicate => 'इस अवधि का भुगतान पहले दर्ज है।';

  @override
  String get billPaidInvalid => 'वैध भुगतान राशि दर्ज करें';

  @override
  String get pdfDailyDetail => 'दैनिक विवरण';

  @override
  String get pdfDateColumn => 'तारीख';

  @override
  String get pdfLitersColumn => 'लीटर';

  @override
  String pdfSummaryLine(Object present, Object absent, Object noEntry) {
    return 'सारांश: वितरित $present दिन, वितरित नहीं $absent, कोई एंट्री नहीं $noEntry';
  }

  @override
  String get pdfPayViaUpi => 'UPI से भुगतान';

  @override
  String pdfUpiIdLine(Object id) {
    return 'UPI ID: $id';
  }

  @override
  String get pdfScanQrHint =>
      'भुगतान के लिए किसी भी UPI ऐप (PhonePe, Google Pay, Paytm आदि) से इस QR को स्कैन करें।';

  @override
  String get pdfDayAbsent => 'वितरित नहीं';

  @override
  String get pdfDayNoEntry => 'कोई एंट्री नहीं';

  @override
  String get loginTitle => 'साइन इन';

  @override
  String get loginSubtitle =>
      'Google या ईमेल से साइन इन करके अपना डेटा सभी डिवाइस पर सिंक करें।';

  @override
  String get signInWithGoogle => 'Google के साथ जारी रखें';

  @override
  String get authEmailHint => 'ईमेल';

  @override
  String get authPasswordHint => 'पासवर्ड (कम से कम 6 अक्षर)';

  @override
  String get authSignInWithEmail => 'ईमेल से साइन इन';

  @override
  String get authCreateAccount => 'खाता बनाएँ';

  @override
  String get authHaveAccount => 'पहले से खाता है? साइन इन';

  @override
  String get authNeedAccount => 'खाता नहीं है? रजिस्टर';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get authCancelled => 'साइन इन रद्द किया गया।';

  @override
  String get authNetworkError =>
      'इंटरनेट कनेक्शन नहीं। नेटवर्क जाँचें और दोबारा प्रयास करें।';

  @override
  String authSignInFailed(Object message) {
    return 'साइन इन विफल: $message';
  }

  @override
  String authSignOutFailed(Object message) {
    return 'साइन आउट नहीं हो सका: $message';
  }

  @override
  String get voiceAssistantTitle => 'आवाज़ सहायक';

  @override
  String get voiceAssistantHint =>
      'माइक दबाएँ और हिंदी में बोलें, जैसे \"रमेश को सुबह 2 लीटर दूध दिया\"';

  @override
  String get voiceAssistantProcessing => 'AI समझ रहा है…';

  @override
  String get voiceAssistantListening => 'सुन रहा हूँ…';

  @override
  String get voiceAssistantSuccess => 'सफल';

  @override
  String get voiceAssistantError => 'त्रुटि';

  @override
  String get voiceAssistantConfirmation => 'पुष्टि';

  @override
  String get voiceAssistantPickCustomer => 'कृपया ग्राहक चुनें';

  @override
  String get voiceAssistantTryAgain => 'फिर से प्रयास करें';

  @override
  String get voiceAssistantOpen => 'आवाज़ सहायक';
}
