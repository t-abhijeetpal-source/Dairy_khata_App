import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// Optional ledger breakdown for PDF (opening balance, milk subtotal, amount due).
class LedgerPdfParams {
  const LedgerPdfParams({
    required this.openingBalanceRupees,
    required this.milkSubtotalRupees,
    required this.amountDueRupees,
    this.recordedPaidRupees,
    this.recordedClosingRupees,
  });

  final double openingBalanceRupees;
  final double milkSubtotalRupees;
  final double amountDueRupees;
  final double? recordedPaidRupees;
  final double? recordedClosingRupees;
}

/// Localized strings for PDF generation (no BuildContext in PDF layer).
class BillPdfLabels {
  const BillPdfLabels({
    required this.titleLine,
    required this.generatedLine,
    required this.customerHeading,
    this.phoneLine,
    required this.periodHeading,
    required this.totalsHeading,
    required this.totalMilkLabel,
    required this.ratePerLitreLabel,
    required this.totalPayableLabel,
    required this.dailyDetailHeading,
    required this.dateColumn,
    required this.litersColumn,
    required this.summaryLine,
    required this.payViaUpiHeading,
    this.upiIdLine,
    required this.scanQrHintLine,
    required this.showLedgerBreakdown,
    required this.ledgerNarrativeLines,
    this.recordedNarrativeLine,
    required this.finalTotalsRowLabel,
  });

  final String titleLine;
  final String generatedLine;
  final String customerHeading;
  final String? phoneLine;
  final String periodHeading;
  final String totalsHeading;
  final String totalMilkLabel;
  final String ratePerLitreLabel;
  final String totalPayableLabel;
  final String dailyDetailHeading;
  final String dateColumn;
  final String litersColumn;
  final String summaryLine;
  final String payViaUpiHeading;
  /// Shown when [upiIdTrimmed] was non-empty in [fromL10n]; omitted for image-only payment QR.
  final String? upiIdLine;
  final String scanQrHintLine;

  /// When true, PDF shows [ledgerNarrativeLines] and [finalTotalsRowLabel] is amount due.
  final bool showLedgerBreakdown;
  final List<String> ledgerNarrativeLines;
  final String? recordedNarrativeLine;
  final String finalTotalsRowLabel;

  factory BillPdfLabels.fromL10n(
    AppLocalizations l, {
    required String dairyNameTrimmed,
    required String ownerNameTrimmed,
    required DateTime generatedAt,
    required int presentDays,
    required int absentDays,
    required int noEntryDays,
    required String upiIdTrimmed,
    String? customerPhoneTrimmed,
    LedgerPdfParams? ledgerPdf,
  }) {
    final df = DateFormat('dd MMM yyyy, HH:mm');
    final businessName = dairyNameTrimmed.trim().isNotEmpty
        ? dairyNameTrimmed.trim()
        : ownerNameTrimmed.trim();

    final narrative = <String>[];
    String finalLabel = l.pdfTotalPayable;
    String? recordedLine;

    if (ledgerPdf != null) {
      final ob = ledgerPdf.openingBalanceRupees;
      if (ob == 0) {
        narrative.add(l.pdfBalanceLineNeutral);
      } else if (ob > 0) {
        narrative.add(l.pdfBalanceLineCredit(ob.toStringAsFixed(2)));
      } else {
        narrative.add(l.pdfBalanceLineDebt((-ob).toStringAsFixed(2)));
      }
      narrative.add(
        l.pdfMilkSubtotalAmount(ledgerPdf.milkSubtotalRupees.toStringAsFixed(2)),
      );
      finalLabel = l.pdfAmountDue;
      final rp = ledgerPdf.recordedPaidRupees;
      final rc = ledgerPdf.recordedClosingRupees;
      if (rp != null && rc != null) {
        recordedLine = l.pdfRecordedLine(
          rp.toStringAsFixed(2),
          rc.toStringAsFixed(2),
        );
      }
    }

    return BillPdfLabels(
      titleLine: businessName.isNotEmpty
          ? l.pdfTitleWithDairy(businessName)
          : l.pdfTitleDefault,
      generatedLine: l.pdfGenerated(df.format(generatedAt)),
      customerHeading: l.pdfCustomer,
      phoneLine: customerPhoneTrimmed != null &&
              customerPhoneTrimmed.trim().isNotEmpty
          ? l.pdfPhonePrefix(customerPhoneTrimmed.trim())
          : null,
      periodHeading: l.pdfPeriod,
      totalsHeading: l.pdfTotals,
      totalMilkLabel: l.pdfTotalMilk,
      ratePerLitreLabel: l.pdfRatePerLitre,
      totalPayableLabel: l.pdfTotalPayable,
      dailyDetailHeading: l.pdfDailyDetail,
      dateColumn: l.pdfDateColumn,
      litersColumn: l.pdfLitersColumn,
      summaryLine: l.pdfSummaryLine(presentDays, absentDays, noEntryDays),
      payViaUpiHeading: l.pdfPayViaUpi,
      upiIdLine: upiIdTrimmed.trim().isEmpty
          ? null
          : l.pdfUpiIdLine(upiIdTrimmed.trim()),
      scanQrHintLine: l.pdfScanQrHint,
      showLedgerBreakdown: ledgerPdf != null,
      ledgerNarrativeLines: narrative,
      recordedNarrativeLine: recordedLine,
      finalTotalsRowLabel: finalLabel,
    );
  }
}
