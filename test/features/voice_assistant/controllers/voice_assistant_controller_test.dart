import 'package:dairy_app/features/voice_assistant/controllers/voice_assistant_controller.dart';
import 'package:dairy_app/features/voice_assistant/models/voice_command_result.dart';
import 'package:dairy_app/features/voice_assistant/repositories/voice_assistant_repository.dart';
import 'package:dairy_app/features/voice_assistant/services/hindi_tts_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _SilentTts extends HindiTtsService {
  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

class FakeVoiceCommandClient implements VoiceCommandClient {
  FakeVoiceCommandClient(this._handler);

  final Future<VoiceCommandResult> Function({
    required String transcript,
    required String contextDate,
    required String contextShift,
    String? customerId,
  }) _handler;

  @override
  Future<VoiceCommandResult> processCommand({
    required String transcript,
    required String contextDate,
    required String contextShift,
    String? customerId,
  }) =>
      _handler(
        transcript: transcript,
        contextDate: contextDate,
        contextShift: contextShift,
        customerId: customerId,
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('submitTranscript moves to success on OK', () async {
    final controller = VoiceAssistantController(
      repository: FakeVoiceCommandClient(
        ({required transcript, required contextDate, required contextShift, customerId}) async {
          return VoiceCommandResult.fromMap({
            'status': 'OK',
            'action': 'CREATE_DELIVERY',
            'data': {},
            'hindiMessage': 'ठीक है',
            'refreshDeliveries': true,
          });
        },
      ),
      tts: _SilentTts(),
    );

    await controller.submitTranscript(
      transcript: 'रमेश को 2 लीटर',
      contextDate: '2026-06-07',
      contextShift: 'morning',
    );

    expect(controller.phase, VoiceAssistantPhase.success);
    expect(controller.lastResult?.hindiMessage, 'ठीक है');
  });

  test('submitTranscript moves to ambiguous', () async {
    final controller = VoiceAssistantController(
      repository: FakeVoiceCommandClient(
        ({required transcript, required contextDate, required contextShift, customerId}) async {
          return VoiceCommandResult.fromMap({
            'status': 'AMBIGUOUS_CUSTOMER',
            'candidates': [
              {'id': '1', 'name': 'Suresh Kumar', 'shift': 'morning'},
              {'id': '2', 'name': 'Suresh Yadav', 'shift': 'evening'},
            ],
            'hindiMessage': 'कृपया ग्राहक चुनें',
          });
        },
      ),
      tts: _SilentTts(),
    );

    await controller.submitTranscript(
      transcript: 'सुरेश को 2 लीटर',
      contextDate: '2026-06-07',
      contextShift: 'morning',
    );

    expect(controller.phase, VoiceAssistantPhase.ambiguous);
    expect(controller.candidates, hasLength(2));
  });
}
