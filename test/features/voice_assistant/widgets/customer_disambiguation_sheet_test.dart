import 'package:dairy_app/features/voice_assistant/models/voice_command_result.dart';
import 'package:dairy_app/features/voice_assistant/widgets/customer_disambiguation_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows candidate names', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerDisambiguationSheet(
            candidates: const [
              VoiceCustomerCandidate(id: '1', name: 'Ramesh Kumar', shift: 'morning'),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Ramesh Kumar'), findsOneWidget);
  });
}
