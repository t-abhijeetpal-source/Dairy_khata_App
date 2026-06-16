import 'package:dairy_app/features/voice_assistant/widgets/mic_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mic button renders', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MicButton(
            listening: false,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.byType(MicButton), findsOneWidget);
  });
}
