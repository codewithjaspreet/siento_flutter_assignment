import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AudioUtils {
  static Future<String> convertAudioToBase64(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    return base64Encode(bytes);
  }

  static Future<String> getAudioFilePath() async {
    final directory = await getTemporaryDirectory();
    return '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  static Future<void> deleteAudioFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting audio file: $e');
    }
  }
}