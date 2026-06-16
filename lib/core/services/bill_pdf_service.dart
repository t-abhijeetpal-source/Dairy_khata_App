import 'dart:io';
import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:qr/qr.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'bill_pdf_labels.dart';
import '../utils/bill_pdf_day_rows.dart';

/// Immutable input for generating a customer bill PDF.
class BillPdfInput {
  const BillPdfInput({
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    required this.periodRangeText,
    required this.periodExplanation,
    required this.totalLiters,
    required this.rateFieldText,
    this.totalPayableText,
    this.upiVpa,
    this.upiQrUri,
    required this.generatedAt,
    this.dayRows = const [],
    this.dailyPresentDays = 0,
    this.dailyAbsentDays = 0,
    this.dailyNoEntryDays = 0,
    required this.labels,
    this.upiQrImagePath,
  });

  final String customerId;
  final String customerName;
  final String? customerPhone;
  final String periodRangeText;
  final String periodExplanation;
  final double totalLiters;
  final String rateFieldText;
  final String? totalPayableText;
  final String? upiVpa;
  final String? upiQrUri;
  final DateTime generatedAt;
  final List<BillPdfDayRow> dayRows;
  final int dailyPresentDays;
  final int dailyAbsentDays;
  final int dailyNoEntryDays;
  final BillPdfLabels labels;
  final String? upiQrImagePath;
}

class BillPdfService {
  BillPdfService._();

  /// On-page size in PDF points; larger QR rasterizes more reliably in viewers (e.g. WhatsApp).
  static const double _kQrDisplayPt = 228;

  static const int _kQrModulePx = 10;
  static const int _kQrQuietModules = 4;

  /// Default PDF fonts lack many Unicode glyphs (en dash, ellipsis, etc.).
  static String _pdfSafe(String s) {
    return s
        .replaceAll('\u2013', '-')
        .replaceAll('\u2014', '-')
        .replaceAll('\u2026', '...')
        .replaceAll('\u00A0', ' ');
  }

  static Future<Uint8List?> _tryLoadQrBytes(String? path) async {
    if (path == null || path.trim().isEmpty) return null;
    final file = File(path.trim());
    if (!await file.exists()) return null;
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length > 2 * 1024 * 1024) return null;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  /// Normalizes uploaded QR to PNG and upscales tiny images so PDF viewers keep modules scannable.
  static Uint8List? _prepareUploadedQrForPdf(Uint8List? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = img.decodeImage(raw);
      if (decoded == null) return raw;

      const minSide = 256;
      const maxSide = 512;
      var out = decoded;
      final w = out.width;
      final h = out.height;
      final shortest = w < h ? w : h;
      if (shortest < minSide) {
        final scale = minSide / shortest;
        out = img.copyResize(
          decoded,
          width: (w * scale).round(),
          height: (h * scale).round(),
          interpolation: img.Interpolation.cubic,
        );
      } else if (shortest > maxSide) {
        final scale = maxSide / shortest;
        out = img.copyResize(
          decoded,
          width: (w * scale).round(),
          height: (h * scale).round(),
          interpolation: img.Interpolation.cubic,
        );
      }
      return Uint8List.fromList(img.encodePng(out));
    } catch (_) {
      return raw;
    }
  }

  /// High–error-correction QR as embedded PNG (better than thin vector paths after rasterization).
  static Uint8List? _upiUriToQrPng(String uri) {
    final trimmed = uri.trim();
    if (trimmed.isEmpty) return null;
    try {
      final qrCode = QrCode.fromData(
        data: trimmed,
        errorCorrectLevel: QrErrorCorrectLevel.H,
      );
      final qrImage = QrImage(qrCode);
      final mc = qrImage.moduleCount;
      final m = _kQrModulePx;
      final border = _kQrQuietModules * m;
      final size = mc * m + 2 * border;
      final im = img.Image(width: size, height: size);
      img.fill(im, color: img.ColorRgb8(255, 255, 255));
      final black = img.ColorRgb8(0, 0, 0);
      for (var row = 0; row < mc; row++) {
        for (var col = 0; col < mc; col++) {
          if (qrImage.isDark(row, col)) {
            final x1 = border + col * m;
            final y1 = border + row * m;
            img.fillRect(
              im,
              x1: x1,
              y1: y1,
              x2: x1 + m - 1,
              y2: y1 + m - 1,
              color: black,
            );
          }
        }
      }
      return Uint8List.fromList(img.encodePng(im));
    } catch (_) {
      return null;
    }
  }

  static Future<File> buildPdfFile(BillPdfInput input) async {
    final pdf = pw.Document();
    final labels = input.labels;

    final uri = input.upiQrUri?.trim() ?? '';
    final rawUpload = await _tryLoadQrBytes(input.upiQrImagePath);
    Uint8List? paymentQrBytes = _prepareUploadedQrForPdf(rawUpload);
    paymentQrBytes ??= _upiUriToQrPng(uri);

    final canVectorQr = uri.isNotEmpty;
    final showPayment = paymentQrBytes != null || canVectorQr;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          pw.Text(
            _pdfSafe(labels.titleLine),
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            _pdfSafe(labels.generatedLine),
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            _pdfSafe(labels.customerHeading),
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            _pdfSafe(input.customerName),
            style: const pw.TextStyle(fontSize: 12),
          ),
          if (labels.phoneLine != null)
            pw.Text(
              _pdfSafe(labels.phoneLine!),
              style: const pw.TextStyle(fontSize: 11),
            ),
          pw.SizedBox(height: 16),
          pw.Text(
            _pdfSafe(labels.periodHeading),
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            _pdfSafe(input.periodRangeText),
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            _pdfSafe(input.periodExplanation),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
          ),
          if (input.dayRows.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              _pdfSafe(labels.dailyDetailHeading),
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            _dailyDetailTables(
              input.dayRows,
              labels.dateColumn,
              labels.litersColumn,
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              _pdfSafe(labels.summaryLine),
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey800,
              ),
            ),
          ],
          pw.SizedBox(height: 16),
          pw.Text(
            _pdfSafe(labels.totalsHeading),
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          _totalsRow(
            labels.totalMilkLabel,
            '${input.totalLiters.toStringAsFixed(2)} L',
          ),
          pw.SizedBox(height: 6),
          _totalsRow(
            labels.ratePerLitreLabel,
            _pdfSafe(
              input.rateFieldText.trim().isEmpty ? '-' : input.rateFieldText,
            ),
          ),
          if (labels.showLedgerBreakdown) ...[
            for (final line in labels.ledgerNarrativeLines) ...[
              pw.SizedBox(height: 4),
              pw.Text(
                _pdfSafe(line),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
            if (labels.recordedNarrativeLine != null) ...[
              pw.SizedBox(height: 4),
              pw.Text(
                _pdfSafe(labels.recordedNarrativeLine!),
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
              ),
            ],
          ],
          pw.SizedBox(height: 6),
          _totalsRow(
            labels.showLedgerBreakdown
                ? labels.finalTotalsRowLabel
                : labels.totalPayableLabel,
            _pdfSafe(input.totalPayableText ?? '-'),
            emphasize: true,
          ),
          if (showPayment) ...[
            pw.SizedBox(height: 24),
            pw.Divider(),
            pw.SizedBox(height: 12),
            pw.Text(
              _pdfSafe(labels.payViaUpiHeading),
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            if (labels.upiIdLine != null &&
                labels.upiIdLine!.trim().isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text(
                _pdfSafe(labels.upiIdLine!),
                style: const pw.TextStyle(fontSize: 11),
              ),
            ],
            pw.SizedBox(height: 8),
            pw.Text(
              _pdfSafe(labels.scanQrHintLine),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
            ),
            pw.SizedBox(height: 12),
            pw.Center(
              child: paymentQrBytes != null
                  ? pw.Image(
                      pw.MemoryImage(paymentQrBytes),
                      width: _kQrDisplayPt,
                      height: _kQrDisplayPt,
                    )
                  : pw.BarcodeWidget(
                      barcode: Barcode.qrCode(
                        errorCorrectLevel: BarcodeQRCorrectionLevel.high,
                      ),
                      data: uri,
                      width: _kQrDisplayPt,
                      height: _kQrDisplayPt,
                    ),
            ),
          ],
        ],
      ),
    );

    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(input.generatedAt);
    final path = '${dir.path}/bill_${input.customerId}_$stamp.pdf';
    final file = File(path);
    await file.writeAsBytes(bytes);
    return file;
  }

  static pw.Widget _dailyDetailTables(
    List<BillPdfDayRow> rows,
    String dateHeader,
    String litersHeader,
  ) {
    final parts = splitDayRowsForPdf(rows);
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: _dayPdfTable(parts.$1, dateHeader, litersHeader)),
        pw.SizedBox(width: 12),
        pw.Expanded(child: _dayPdfTable(parts.$2, dateHeader, litersHeader)),
      ],
    );
  }

  static pw.Widget _dayPdfTable(
    List<BillPdfDayRow> rows,
    String dateHeader,
    String litersHeader,
  ) {
    if (rows.isEmpty) {
      return pw.SizedBox();
    }
    const edge = pw.EdgeInsets.all(4);
    const cellStyle = pw.TextStyle(fontSize: 9);
    final headerStyle = pw.TextStyle(
      fontSize: 9,
      fontWeight: pw.FontWeight.bold,
    );
    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey400,
        width: 0.5,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(1.35),
        1: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          children: [
            pw.Padding(
              padding: edge,
              child: pw.Text(_pdfSafe(dateHeader), style: headerStyle),
            ),
            pw.Padding(
              padding: edge,
              child: pw.Text(_pdfSafe(litersHeader), style: headerStyle),
            ),
          ],
        ),
        ...rows.map(
          (r) => pw.TableRow(
            children: [
              pw.Padding(
                padding: edge,
                child: pw.Text(_pdfSafe(r.dateLabel), style: cellStyle),
              ),
              pw.Padding(
                padding: edge,
                child: pw.Text(_pdfSafe(r.valueText), style: cellStyle),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _totalsRow(
    String label,
    String value, {
    bool emphasize = false,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          _pdfSafe(label),
          style: pw.TextStyle(
            fontSize: emphasize ? 12 : 11,
            fontWeight: emphasize ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          _pdfSafe(value),
          style: pw.TextStyle(
            fontSize: emphasize ? 12 : 11,
            fontWeight: emphasize ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
