import 'package:equatable/equatable.dart';

enum MessageType { user, ai }

class Message extends Equatable {
  final String id;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final bool isAudioAvailable;
  final String? audioPath;

  const Message({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
    this.isAudioAvailable = false,
    this.audioPath,
  });

  Message copyWith({
    String? id,
    String? text,
    MessageType? type,
    DateTime? timestamp,
    bool? isAudioAvailable,
    String? audioPath,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isAudioAvailable: isAudioAvailable ?? this.isAudioAvailable,
      audioPath: audioPath ?? this.audioPath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'type': type.toString().split('.').last,
      'timestamp': timestamp.toIso8601String(),
      'audioPath': audioPath,
      'isAudioAvailable': isAudioAvailable,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      text: json['text'] as String,
      type: json['type'] == 'user' ? MessageType.user : MessageType.ai,
      timestamp: DateTime.parse(json['timestamp'] as String),
      audioPath: json['audioPath'] as String?,
      isAudioAvailable: json['isAudioAvailable'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, text, type, timestamp, isAudioAvailable, audioPath];
}