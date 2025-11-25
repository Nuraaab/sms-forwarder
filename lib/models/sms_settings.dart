class SmsSettings {
  final String fromNumber;
  final String toNumber;
  final bool isActive;
  final Map<String, bool> selectedHeaders;

  SmsSettings({
    required this.fromNumber,
    required this.toNumber,
    required this.isActive,
    required this.selectedHeaders,
  });

  Map<String, dynamic> toMap() {
    return {
      'fromNumber': fromNumber,
      'toNumber': toNumber,
      'isActive': isActive,
      'selectedHeaders': selectedHeaders,
    };
  }

  factory SmsSettings.fromMap(Map<String, dynamic> map) {
    return SmsSettings(
      fromNumber: map['fromNumber'] ?? '',
      toNumber: map['toNumber'] ?? '',
      isActive: map['isActive'] ?? false,
      selectedHeaders: Map<String, bool>.from(map['selectedHeaders'] ?? getDefaultHeaders()),
    );
  }

  static Map<String, bool> getDefaultHeaders() {
    return {
      '127': true,
      'Telebirr': true,
      'ቴሌብር': true, // Amharic Telebirr
      'ኢትዮ ቴሌኮም': true, // Ethio Telecom
      'CBE': true,
      'BOA': true,
      'DashenBank': true,
      'Awash': true,
      'NIB': true,
      'Abyssinia': true,
      'Unity': true,
    };
  }
}