import 'package:flutter/material.dart';

import '../controllers/voice_assistant_controller.dart';

class VoiceStateIndicator extends StatelessWidget {
  const VoiceStateIndicator({
    super.key,
    required this.phase,
    this.processingLabel = 'AI समझ रहा है…',
    this.listeningLabel = 'सुन रहा हूँ…',
    this.successLabel = 'सफल',
    this.errorLabel = 'त्रुटि',
  });

  final VoiceAssistantPhase phase;
  final String processingLabel;
  final String listeningLabel;
  final String successLabel;
  final String errorLabel;

  @override
  Widget build(BuildContext context) {
    return switch (phase) {
      VoiceAssistantPhase.processing => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(processingLabel),
          ],
        ),
      VoiceAssistantPhase.listening => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.graphic_eq, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(listeningLabel),
          ],
        ),
      VoiceAssistantPhase.success => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade600),
            const SizedBox(width: 8),
            Text(successLabel),
          ],
        ),
      VoiceAssistantPhase.error => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade600),
            const SizedBox(width: 8),
            Text(errorLabel),
          ],
        ),
      _ => const SizedBox.shrink(),
    };
  }
}
