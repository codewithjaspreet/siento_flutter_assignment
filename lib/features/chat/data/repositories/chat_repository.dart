import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/audio_utilities.dart';

class ChatRepository {
  final http.Client _client;

  ChatRepository({http.Client? client}) : _client = client ?? http.Client();

  /// 🎙️ Transcribe recorded audio via your backend Whisper model
  Future<String> transcribeAudio(String audioFilePath) async {
    try {
      // Convert audio to Base64 for your API
      final audioBase64 = await AudioUtils.convertAudioToBase64(audioFilePath);

      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.transcribeEndpoint}/${ApiConstants.defaultTranscriptionModel}',
      );

      final response = await _client
          .post(
        url,
        headers: ApiConstants.headers,
        body: json.encode({
          'audio_base64': audioBase64,
          'language': 'en',
          'temperature': 0.0,
          'task': 'transcribe',
        }),
      )
          .timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      // Delete local audio file after API call
      await AudioUtils.deleteAudioFile(audioFilePath);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse['text'] ??
            jsonResponse['transcription'] ??
            jsonResponse['result'] ??
            '';
      } else {
        throw Exception('❌ Failed to transcribe audio: ${response.statusCode}');
      }
    } catch (e) {
      await AudioUtils.deleteAudioFile(audioFilePath);
      throw Exception('⚠️ Error transcribing audio: $e');
    }
  }

  /// 💬 Get AI-generated response from your own API
  Future<String> getAIResponse(String userMessage) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.transcribeEndpoint}');

      final response = await _client
          .post(
        url,
        headers: ApiConstants.headers,
        body: json.encode({
          'message': userMessage,
          'model': ApiConstants.defaultTranscriptionModel,
          'temperature': 0.7,
          'max_tokens': 512,
        }),
      )
          .timeout(const Duration(milliseconds: ApiConstants.connectionTimeout));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse['text'] ??
            jsonResponse['response'] ??
            jsonResponse['message'] ??
            '';
      } else {
        throw Exception('❌ Failed to get AI response: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('⚠️ Error getting AI response: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
