import 'package:dairy_app/features/voice_assistant/services/hindi_tts_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HindiTtsService is constructible', () {
    expect(HindiTtsService(), isA<HindiTtsService>());
  });
}
