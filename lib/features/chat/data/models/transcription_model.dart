import 'package:equatable/equatable.dart';

class TranscriptionRequest extends Equatable {
  final String audioBase64;
  final String language;
  final double temperature;
  final String task;

  const TranscriptionRequest({
    required this.audioBase64,
    this.language = 'en',
    this.temperature = 0.0,
    this.task = 'transcribe',
  });

  Map<String, dynamic> toJson() {
    return {
      'audio_base64': audioBase64,
      'language': language,
      'temperature': temperature,
      'task': task,
    };
  }

  @override
  List<Object?> get props => [audioBase64, language, temperature, task];
}

class TranscriptionResponse extends Equatable {
  final String text;

  const TranscriptionResponse({required this.text});

  factory TranscriptionResponse.fromJson(Map<String, dynamic> json) {
    return TranscriptionResponse(
      text: json['text'] ?? json['transcription'] ?? '',
    );
  }

  @override
  List<Object?> get props => [text];
}