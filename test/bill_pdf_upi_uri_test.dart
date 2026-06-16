import 'package:dairy_app/core/utils/upi_static_uri.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildStaticUpiPayUri', () {
    test('returns null for empty vpa', () {
      expect(buildStaticUpiPayUri(vpa: ''), isNull);
      expect(buildStaticUpiPayUri(vpa: '   '), isNull);
    });

    test('includes pa pn cu and omits am', () {
      final u = buildStaticUpiPayUri(
        vpa: 'merchant@paytm',
        payeeName: 'Dairy',
      )!;
      expect(u, startsWith('upi://pay?'));
      expect(u, contains('pa='));
      expect(u, contains('pn='));
      expect(u, contains('cu=INR'));
      expect(u.contains('am='), isFalse);
      expect(u.contains('tn='), isFalse);
    });

    test('uses Payee when payee name empty', () {
      final u = buildStaticUpiPayUri(vpa: 'a@b', payeeName: '')!;
      expect(Uri.parse(u).queryParameters['pn'], 'Payee');
    });

    test('encodes special characters in vpa and payee', () {
      final u = buildStaticUpiPayUri(
        vpa: 'user+tag@okaxis',
        payeeName: 'Milk & Co',
      )!;
      final uri = Uri.parse(u);
      expect(uri.queryParameters['pa'], 'user+tag@okaxis');
      expect(uri.queryParameters['pn'], 'Milk & Co');
    });
  });

  group('pref keys', () {
    test('keys are stable', () {
      expect(kBillUpiVpaKey, 'bill_upi_vpa');
      expect(kBillUpiPayeeNameKey, 'bill_upi_payee_name');
    });
  });
}
