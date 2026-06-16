import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Search field with optional voice input; only fills [controller] — filtering stays in the parent.
class DairyVoiceSearchField extends StatefulWidget {
  const DairyVoiceSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.clearTooltip,
    required this.voiceTooltip,
    required this.speechNotAvailableMessage,
    required this.speechErrorMessage,
  });

  final TextEditingController controller;
  final String hintText;
  final String clearTooltip;
  final String voiceTooltip;
  final String speechNotAvailableMessage;
  final String Function(String error) speechErrorMessage;

  @override
  State<DairyVoiceSearchField> createState() => _DairyVoiceSearchFieldState();
}

class _DairyVoiceSearchFieldState extends State<DairyVoiceSearchField> {
  final SpeechToText _speech = SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  String? _localeId;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSpeech());
  }

  @override
  void didUpdateWidget(covariant DairyVoiceSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerTextChanged);
      widget.controller.addListener(_onControllerTextChanged);
    }
  }

  void _onControllerTextChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _initSpeech() async {
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == SpeechToText.listeningStatus) {
            setState(() => _listening = true);
          } else if (status == SpeechToText.notListeningStatus ||
              status == SpeechToText.doneStatus) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!mounted) return;

      String? localeId;
      if (ok) {
        final locales = await _speech.locales();
        if (!mounted) return;
        final appLocale = Localizations.localeOf(context);
        final prefix = appLocale.languageCode.toLowerCase().startsWith('hi')
            ? 'hi'
            : 'en';
        for (final l in locales) {
          if (l.localeId.toLowerCase().startsWith(prefix)) {
            localeId = l.localeId;
            break;
          }
        }
        localeId ??= locales.isNotEmpty ? locales.first.localeId : null;
      }

      setState(() {
        _speechReady = ok;
        _localeId = localeId;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _speechReady = false;
          _localeId = null;
        });
      }
    }
  }

  Future<void> _toggleVoice() async {
    if (!_speechReady) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(widget.speechNotAvailableMessage)),
      );
      return;
    }
    if (_listening) {
      await _speech.stop();
      return;
    }
    if (_localeId == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(widget.speechNotAvailableMessage)),
      );
      return;
    }
    try {
      await _speech.listen(
        onResult: (result) {
          widget.controller.text = result.recognizedWords;
          widget.controller.selection = TextSelection.collapsed(
            offset: widget.controller.text.length,
          );
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        localeId: _localeId,
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.search,
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(widget.speechErrorMessage(e.toString()))),
        );
      }
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerTextChanged);
    if (_listening) {
      _speech.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasText = widget.controller.text.isNotEmpty;

    return TextField(
      controller: widget.controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasText)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => widget.controller.clear(),
                tooltip: widget.clearTooltip,
              ),
            IconButton(
              icon: Icon(
                _listening ? Icons.mic : Icons.mic_none_outlined,
                color: _listening ? theme.colorScheme.primary : null,
              ),
              tooltip: widget.voiceTooltip,
              onPressed: _toggleVoice,
            ),
          ],
        ),
      ),
    );
  }
}
