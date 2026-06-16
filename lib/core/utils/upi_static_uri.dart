export 'bill_payment_prefs.dart' show kBillUpiVpaKey, kBillUpiPayeeNameKey;

/// Builds a static UPI payment URI for QR encoding. No amount (`am`) is included.
///
/// Returns `null` if [vpa] is empty after trimming.
String? buildStaticUpiPayUri({
  required String vpa,
  String payeeName = 'Payee',
}) {
  final pa = vpa.trim();
  if (pa.isEmpty) return null;
  final pn = payeeName.trim().isEmpty ? 'Payee' : payeeName.trim();
  return Uri(
    scheme: 'upi',
    host: 'pay',
    queryParameters: <String, String>{
      'pa': pa,
      'pn': pn,
      'cu': 'INR',
    },
  ).toString();
}
