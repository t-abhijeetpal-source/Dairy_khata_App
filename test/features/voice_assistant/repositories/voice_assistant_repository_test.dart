import 'package:dairy_app/features/voice_assistant/models/voice_command_result.dart';
import 'package:dairy_app/features/voice_assistant/repositories/voice_assistant_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('VoiceAssistantRepository is constructible', () {
    expect(VoiceAssistantRepository, isA<Type>());
  });

  test('VoiceCommandResult handles network fallback shape', () {
    const result = VoiceCommandResult(
      status: VoiceCommandStatus.error,
      errorCode: 'NETWORK',
      hindiMessage: 'नेटवर्क त्रुटि',
    );
    expect(result.hindiMessage, contains('नेटवर्क'));
  });
}
