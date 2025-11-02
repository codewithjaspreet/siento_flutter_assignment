class ApiConstants {
  /// 🌐 Base URL for your backend Whisper API
  static const String baseUrl = 'https://ezhum7gbaw.ap-south-1.awsapprunner.com';

  /// 🎙️ Voice transcription endpoint
  static const String transcribeEndpoint = '/api/v1/voice/transcribe';

  /// 🧩 Default transcription model
  /// Options: voxtral, whisper, distil-whisper
  static const String defaultTranscriptionModel = 'whisper';

  /// 🔑 Standard headers for API calls
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
  };

  /// ⏱️ Timeout configurations (in milliseconds)
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
}
