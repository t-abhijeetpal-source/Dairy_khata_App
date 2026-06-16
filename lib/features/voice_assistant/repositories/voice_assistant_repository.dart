import 'package:cloud_functions/cloud_functions.dart';

import '../models/voice_command_result.dart';

abstract class VoiceCommandClient {
  Future<VoiceCommandResult> processCommand({
    required String transcript,
    required String contextDate,
    required String contextShift,
    String? customerId,
  });
}

class VoiceAssistantRepository implements VoiceCommandClient {
  VoiceAssistantRepository({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instanceFor(region: 'asia-south1');

  final FirebaseFunctions _functions;

  @override
  Future<VoiceCommandResult> processCommand({
    required String transcript,
    required String contextDate,
    required String contextShift,
    String? customerId,
  }) async {
    try {
      final callable = _functions.httpsCallable('processVoiceCommand');
      final response = await callable.call<Map<String, dynamic>>({
        'transcript': transcript,
        'contextDate': contextDate,
        'contextShift': contextShift,
        if (customerId != null) 'customerId': customerId,
        'locale': 'hi',
      });
      final data = response.data;
      return VoiceCommandResult.fromMap(Map<String, dynamic>.from(data));
    } on FirebaseFunctionsException catch (e) {
      return VoiceCommandResult(
        status: VoiceCommandStatus.error,
        errorCode: e.code,
        hindiMessage: _mapFunctionsError(e),
      );
    } catch (_) {
      return const VoiceCommandResult(
        status: VoiceCommandStatus.error,
        errorCode: 'NETWORK',
        hindiMessage: 'नेटवर्क त्रुटि। कृपया इंटरनेट जाँचें और पुनः प्रयास करें।',
      );
    }
  }

  String _mapFunctionsError(FirebaseFunctionsException e) {
    return switch (e.code) {
      'unauthenticated' => 'कृपया पहले साइन इन करें।',
      'permission-denied' => 'आपको यह क्रिया करने की अनुमति नहीं है।',
      'unavailable' => 'सर्वर उपलब्ध नहीं है। थोड़ी देर बाद प्रयास करें।',
      _ => e.message?.isNotEmpty == true
          ? e.message!
          : 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।',
    };
  }
}
