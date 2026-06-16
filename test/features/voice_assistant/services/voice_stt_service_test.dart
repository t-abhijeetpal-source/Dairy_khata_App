import 'package:dairy_app/features/voice_assistant/services/voice_stt_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('VoiceSttService is constructible', () {
    expect(VoiceSttService(), isA<VoiceSttService>());
  });
}
