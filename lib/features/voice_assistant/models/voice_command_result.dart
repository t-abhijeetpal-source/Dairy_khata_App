class VoiceCustomerCandidate {
  const VoiceCustomerCandidate({
    required this.id,
    required this.name,
    required this.shift,
  });

  final String id;
  final String name;
  final String shift;

  factory VoiceCustomerCandidate.fromMap(Map<String, dynamic> map) {
    return VoiceCustomerCandidate(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      shift: map['shift'] as String? ?? 'morning',
    );
  }
}

enum VoiceCommandStatus { ok, ambiguous, error }

class VoiceCommandResult {
  const VoiceCommandResult({
    required this.status,
    this.action,
    this.data = const {},
    this.hindiMessage = '',
    this.refreshDeliveries = false,
    this.candidates = const [],
    this.errorCode,
  });

  final VoiceCommandStatus status;
  final String? action;
  final Map<String, dynamic> data;
  final String hindiMessage;
  final bool refreshDeliveries;
  final List<VoiceCustomerCandidate> candidates;
  final String? errorCode;

  factory VoiceCommandResult.fromMap(Map<String, dynamic> map) {
    final statusRaw = map['status'] as String? ?? 'ERROR';
    final status = switch (statusRaw) {
      'OK' => VoiceCommandStatus.ok,
      'AMBIGUOUS_CUSTOMER' => VoiceCommandStatus.ambiguous,
      _ => VoiceCommandStatus.error,
    };
    final rawCandidates = map['candidates'];
    final candidates = rawCandidates is List
        ? rawCandidates
            .whereType<Map>()
            .map((e) => VoiceCustomerCandidate.fromMap(
                  Map<String, dynamic>.from(e),
                ))
            .toList(growable: false)
        : const <VoiceCustomerCandidate>[];
    final rawData = map['data'];
    return VoiceCommandResult(
      status: status,
      action: map['action'] as String?,
      data: rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : const {},
      hindiMessage: map['hindiMessage'] as String? ?? '',
      refreshDeliveries: map['refreshDeliveries'] as bool? ?? false,
      candidates: candidates,
      errorCode: map['errorCode'] as String?,
    );
  }
}
