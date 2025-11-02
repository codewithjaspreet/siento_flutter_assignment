import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ChatPreferences {
  static const String _chatHistoryKey = 'chat_history';
  static const String _maxHistoryKey = 'max_history_items';
  static const int _defaultMaxHistory = 50;

  static Future<void> saveChatHistory(List<Map<String, dynamic>> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(messages);
    await prefs.setString(_chatHistoryKey, jsonString);
  }

  static Future<List<Map<String, dynamic>>> loadChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chatHistoryKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error loading chat history: $e');
      return [];
    }
  }

  static Future<void> clearChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chatHistoryKey);
  }

  static Future<void> deleteChatMessage(String messageId) async {
    final history = await loadChatHistory();
    history.removeWhere((msg) => msg['id'] == messageId);
    await saveChatHistory(history);
  }

  static Future<int> getMaxHistoryItems() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_maxHistoryKey) ?? _defaultMaxHistory;
  }

  static Future<void> setMaxHistoryItems(int max) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_maxHistoryKey, max);
  }
}