import 'package:dairy_app/features/voice_assistant/widgets/voice_confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows confirmation message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VoiceConfirmationDialog(message: 'रमेश को 2 लीटर दर्ज'),
        ),
      ),
    );
    expect(find.text('रमेश को 2 लीटर दर्ज'), findsOneWidget);
  });
}
