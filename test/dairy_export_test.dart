import 'package:flutter_test/flutter_test.dart';

import 'package:dairy_app/core/services/dairy_export_service.dart';

void main() {
  group('DairyExportService.escapeCsvField', () {
    test('returns plain text unchanged when safe', () {
      expect(DairyExportService.escapeCsvField('hello'), 'hello');
    });

    test('quotes fields with comma', () {
      expect(DairyExportService.escapeCsvField('a,b'), '"a,b"');
    });

    test('escapes embedded quotes', () {
      expect(
        DairyExportService.escapeCsvField('say "hi"'),
        '"say ""hi"""',
      );
    });

    test('empty and null', () {
      expect(DairyExportService.escapeCsvField(''), '');
      expect(DairyExportService.escapeCsvField(null), '');
    });
  });
}
