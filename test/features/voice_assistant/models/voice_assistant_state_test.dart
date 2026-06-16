import 'package:dairy_app/features/voice_assistant/models/voice_assistant_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exports VoiceAssistantPhase', () {
    expect(VoiceAssistantPhase.idle.name, 'idle');
  });
}
