import 'package:dairy_app/features/voice_assistant/models/voice_command_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses OK response', () {
    final result = VoiceCommandResult.fromMap({
      'status': 'OK',
      'action': 'CREATE_DELIVERY',
      'data': {'customerId': 'abc'},
      'hindiMessage': 'रमेश को 2 लीटर दर्ज',
      'refreshDeliveries': true,
    });
    expect(result.status, VoiceCommandStatus.ok);
    expect(result.refreshDeliveries, isTrue);
  });

  test('parses ambiguous response', () {
    final result = VoiceCommandResult.fromMap({
      'status': 'AMBIGUOUS_CUSTOMER',
      'candidates': [
        {'id': '1', 'name': 'Ramesh Kumar', 'shift': 'morning'},
      ],
      'hindiMessage': 'कृपया ग्राहक चुनें',
    });
    expect(result.status, VoiceCommandStatus.ambiguous);
    expect(result.candidates, hasLength(1));
  });

  test('parses error response', () {
    final result = VoiceCommandResult.fromMap({
      'status': 'ERROR',
      'errorCode': 'SHIFT_MISMATCH',
      'hindiMessage': 'शिफ्ट मेल नहीं खाती',
    });
    expect(result.status, VoiceCommandStatus.error);
    expect(result.errorCode, 'SHIFT_MISMATCH');
  });
}
