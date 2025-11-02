import 'package:equatable/equatable.dart';

enum MessageType { user, ai }

class Message extends Equatable {
  final String id;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final bool isAudioAvailable;

  const Message({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
    this.isAudioAvailable = false,
  });

  @override
  List<Object?> get props => [id, text, type, timestamp, isAudioAvailable];

  Message copyWith({
    String? id,
    String? text,
    MessageType? type,
    DateTime? timestamp,
    bool? isAudioAvailable,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isAudioAvailable: isAudioAvailable ?? this.isAudioAvailable,
    );
  }
}