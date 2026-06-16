import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceSttService {
  VoiceSttService({SpeechToText? speech}) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _ready = false;
  String? _localeId;
  bool _listening = false;

  bool get isReady => _ready;
  bool get isListening => _listening;
  String? get localeId => _localeId;

  Future<bool> initialize({
    required void Function(bool listening) onListeningChanged,
    required void Function(String error) onError,
  }) async {
    final ok = await _speech.initialize(
      onStatus: (status) {
        if (status == SpeechToText.listeningStatus) {
          _listening = true;
          onListeningChanged(true);
        } else if (status == SpeechToText.notListeningStatus ||
            status == SpeechToText.doneStatus) {
          _listening = false;
          onListeningChanged(false);
        }
      },
      onError: (err) {
        _listening = false;
        onListeningChanged(false);
        onError(err.errorMsg);
      },
    );
    _ready = ok;
    if (ok) {
      final locales = await _speech.locales();
      for (final l in locales) {
        if (l.localeId.toLowerCase().startsWith('hi')) {
          _localeId = l.localeId;
          break;
        }
      }
      _localeId ??= locales.isNotEmpty ? locales.first.localeId : null;
    }
    return ok;
  }

  Future<void> pickLocaleForApp(BuildContext context) async {
    if (!_ready) return;
    final locales = await _speech.locales();
    final appLocale = Localizations.localeOf(context);
    final prefix = appLocale.languageCode.toLowerCase().startsWith('hi')
        ? 'hi'
        : 'en';
    for (final l in locales) {
      if (l.localeId.toLowerCase().startsWith(prefix)) {
        _localeId = l.localeId;
        return;
      }
    }
  }

  Future<void> startListening({
    required void Function(String words) onPartial,
    required void Function(String words) onFinal,
  }) async {
    if (!_ready || _localeId == null) return;
    if (_listening) {
      await _speech.stop();
      return;
    }
    await _speech.listen(
      localeId: _localeId,
      onResult: (result) {
        final words = result.recognizedWords;
        if (result.finalResult) {
          onFinal(words);
        } else {
          onPartial(words);
        }
      },
      listenMode: ListenMode.confirmation,
      cancelOnError: true,
      partialResults: true,
    );
  }

  Future<void> stop() async {
    if (_listening) {
      await _speech.stop();
      _listening = false;
    }
  }
}
