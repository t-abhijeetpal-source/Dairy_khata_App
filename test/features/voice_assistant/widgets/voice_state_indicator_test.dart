import 'package:dairy_app/features/voice_assistant/controllers/voice_assistant_controller.dart';
import 'package:dairy_app/features/voice_assistant/widgets/voice_state_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows processing label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VoiceStateIndicator(phase: VoiceAssistantPhase.processing),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
