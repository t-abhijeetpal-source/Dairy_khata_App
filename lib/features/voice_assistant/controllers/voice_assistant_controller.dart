import 'package:flutter/foundation.dart';

import '../models/voice_command_result.dart';
import '../repositories/voice_assistant_repository.dart';
import '../services/hindi_tts_service.dart';
import '../services/voice_stt_service.dart';

enum VoiceAssistantPhase {
  idle,
  listening,
  processing,
  success,
  error,
  ambiguous,
}

class VoiceAssistantController extends ChangeNotifier {
  VoiceAssistantController({
    VoiceCommandClient? repository,
    VoiceSttService? stt,
    HindiTtsService? tts,
  })  : _repository = repository ?? VoiceAssistantRepository(),
        _stt = stt ?? VoiceSttService(),
        _tts = tts ?? HindiTtsService();

  final VoiceCommandClient _repository;
  final VoiceSttService _stt;
  final HindiTtsService _tts;

  VoiceAssistantPhase phase = VoiceAssistantPhase.idle;
  String partialTranscript = '';
  String lastTranscript = '';
  VoiceCommandResult? lastResult;
  List<VoiceCustomerCandidate> candidates = const [];
  String? errorMessage;

  bool get speechReady => _stt.isReady;

  Future<void> initializeStt({
    required void Function(String error) onSpeechError,
  }) async {
    await _stt.initialize(
      onListeningChanged: (listening) {
        if (listening) {
          phase = VoiceAssistantPhase.listening;
        } else if (phase == VoiceAssistantPhase.listening) {
          phase = VoiceAssistantPhase.idle;
        }
        notifyListeners();
      },
      onError: onSpeechError,
    );
    notifyListeners();
  }

  Future<void> toggleListening({
    required String contextDate,
    required String contextShift,
    required void Function(String error) onSpeechError,
  }) async {
    if (!_stt.isReady) {
      onSpeechError('speech_unavailable');
      return;
    }
    if (_stt.isListening) {
      await _stt.stop();
      return;
    }
    partialTranscript = '';
    phase = VoiceAssistantPhase.listening;
    notifyListeners();
    await _stt.startListening(
      onPartial: (words) {
        partialTranscript = words;
        notifyListeners();
      },
      onFinal: (words) async {
        lastTranscript = words.trim();
        partialTranscript = words;
        notifyListeners();
        if (lastTranscript.isNotEmpty) {
          await submitTranscript(
            transcript: lastTranscript,
            contextDate: contextDate,
            contextShift: contextShift,
          );
        }
      },
    );
  }

  Future<void> submitTranscript({
    required String transcript,
    required String contextDate,
    required String contextShift,
    String? customerId,
  }) async {
    phase = VoiceAssistantPhase.processing;
    errorMessage = null;
    notifyListeners();

    final result = await _repository.processCommand(
      transcript: transcript,
      contextDate: contextDate,
      contextShift: contextShift,
      customerId: customerId,
    );
    lastResult = result;

    switch (result.status) {
      case VoiceCommandStatus.ok:
        phase = VoiceAssistantPhase.success;
        await _tts.speak(result.hindiMessage);
      case VoiceCommandStatus.ambiguous:
        phase = VoiceAssistantPhase.ambiguous;
        candidates = result.candidates;
        await _tts.speak(result.hindiMessage);
      case VoiceCommandStatus.error:
        phase = VoiceAssistantPhase.error;
        errorMessage = result.hindiMessage;
        await _tts.speak(result.hindiMessage);
    }
    notifyListeners();
  }

  Future<void> selectCandidate({
    required VoiceCustomerCandidate candidate,
    required String contextDate,
    required String contextShift,
  }) async {
    await submitTranscript(
      transcript: lastTranscript,
      contextDate: contextDate,
      contextShift: contextShift,
      customerId: candidate.id,
    );
  }

  void reset() {
    phase = VoiceAssistantPhase.idle;
    partialTranscript = '';
    errorMessage = null;
    candidates = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _stt.stop();
    _tts.stop();
    super.dispose();
  }
}
