import 'package:dairy_app/features/voice_assistant/controllers/voice_assistant_controller.dart';
import 'package:dairy_app/features/voice_assistant/models/voice_command_result.dart';
import 'package:dairy_app/features/voice_assistant/repositories/voice_assistant_repository.dart';
import 'package:dairy_app/features/voice_assistant/screens/voice_assistant_screen.dart';
import 'package:dairy_app/features/voice_assistant/services/hindi_tts_service.dart';
import 'package:dairy_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeClient implements VoiceCommandClient {
  @override
  Future<VoiceCommandResult> processCommand({
    required String transcript,
    required String contextDate,
    required String contextShift,
    String? customerId,
  }) async =>
      const VoiceCommandResult(status: VoiceCommandStatus.ok);
}

class _SilentTts extends HindiTtsService {
  @override
  Future<void> speak(String text) async {}
}

void main() {
  testWidgets('shows voice assistant screen', (tester) async {
    final controller = VoiceAssistantController(
      repository: _FakeClient(),
      tts: _SilentTts(),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: VoiceAssistantScreen(
          controller: controller,
          contextDate: '2026-06-07',
          contextShift: 'morning',
        ),
      ),
    );
    expect(find.byType(VoiceAssistantScreen), findsOneWidget);
  });
}
