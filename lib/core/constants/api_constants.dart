

  class ApiConstants {
  static const String baseUrl = 'https://ezhum7gbaw.ap-south-1.awsapprunner.com';

  static const String transcribeEndpoint = '/api/v1/voice/transcribe';

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static const int connectionTimeout = 60000; // 60 seconds
}
