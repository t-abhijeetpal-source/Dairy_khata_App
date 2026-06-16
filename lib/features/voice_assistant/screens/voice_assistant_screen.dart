import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/sync/dairy_firestore_sync.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../controllers/voice_assistant_controller.dart';
import '../widgets/customer_disambiguation_sheet.dart';
import '../widgets/mic_button.dart';
import '../widgets/voice_confirmation_dialog.dart';
import '../widgets/voice_state_indicator.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({
    super.key,
    required this.controller,
    required this.contextDate,
    required this.contextShift,
  });

  final VoiceAssistantController controller;
  final String contextDate;
  final String contextShift;

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.controller.initializeStt(onSpeechError: _onSpeechError);
      if (!mounted) return;
      // One-tap flow: start listening immediately so the user only has to
      // open the screen and speak.
      if (widget.controller.speechReady &&
          widget.controller.phase == VoiceAssistantPhase.idle) {
        await widget.controller.toggleListening(
          contextDate: widget.contextDate,
          contextShift: widget.contextShift,
          onSpeechError: _onSpeechError,
        );
      }
    });
  }

  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {});
    final result = widget.controller.lastResult;
    if (result?.refreshDeliveries == true) {
      final sync = context.read<DairyFirestoreSync>();
      if (!sync.isDisabled) {
        sync.refreshFromServer();
      }
    }
  }

  void _onSpeechError(String code) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final msg = code == 'speech_unavailable'
        ? l10n.speechSearchNotAvailable
        : l10n.speechSearchError(code);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = widget.controller;

    return Scaffold(
      appBar: DairyAppBar(title: l10n.voiceAssistantTitle),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.voiceAssistantHint,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    MicButton(
                      listening: c.phase == VoiceAssistantPhase.listening,
                      enabled: c.phase != VoiceAssistantPhase.processing,
                      onPressed: () => c.toggleListening(
                        contextDate: widget.contextDate,
                        contextShift: widget.contextShift,
                        onSpeechError: _onSpeechError,
                      ),
                    ),
                    const SizedBox(height: 24),
                    VoiceStateIndicator(
                      phase: c.phase,
                      processingLabel: l10n.voiceAssistantProcessing,
                      listeningLabel: l10n.voiceAssistantListening,
                      successLabel: l10n.voiceAssistantSuccess,
                      errorLabel: l10n.voiceAssistantError,
                    ),
                    if (c.partialTranscript.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        c.partialTranscript,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                    if (c.phase == VoiceAssistantPhase.success &&
                        c.lastResult != null) ...[
                      const SizedBox(height: 16),
                      VoiceConfirmationDialog(
                        message: c.lastResult!.hindiMessage,
                        title: l10n.voiceAssistantConfirmation,
                      ),
                    ],
                    if (c.phase == VoiceAssistantPhase.error &&
                        c.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        c.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ],
                    if (c.phase == VoiceAssistantPhase.ambiguous) ...[
                      const SizedBox(height: 16),
                      CustomerDisambiguationSheet(
                        candidates: c.candidates,
                        title: l10n.voiceAssistantPickCustomer,
                        onSelected: (candidate) => c.selectCandidate(
                          candidate: candidate,
                          contextDate: widget.contextDate,
                          contextShift: widget.contextShift,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (c.phase == VoiceAssistantPhase.success ||
                  c.phase == VoiceAssistantPhase.error)
                FilledButton(
                  onPressed: c.reset,
                  child: Text(l10n.voiceAssistantTryAgain),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
