

import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatRepository {
  final http.Client _client;

  ChatRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<String> sendMessageToGemini(String userMessage) async {
    const String apiKey = "AIzaSyAkKM8B_DmFVwJjnDeqQI7X0nrPxoqR5eg";
    const String endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent";

    final response = await _client.post(
      Uri.parse("$endpoint?key=$apiKey"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "contents": [
          {
            "role": "user",
            "parts": [
              {"text": userMessage}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final content = jsonData["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];
      return content ?? "No response from Gemini.";
    } else {
      throw Exception("Gemini API Error: ${response.statusCode} - ${response.body}");
    }
  }

  void dispose() {
    _client.close();
  }
}