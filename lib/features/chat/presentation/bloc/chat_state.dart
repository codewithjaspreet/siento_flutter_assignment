import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';

enum ChatStatus { initial, loading, success, error, playing }

class ChatState extends Equatable {
  final List<Message> messages;
  final ChatStatus status;
  final String? errorMessage;
  final String? playingMessageId;

  const ChatState({
    this.messages = const [],
    this.status = ChatStatus.initial,
    this.errorMessage,
    this.playingMessageId,
  });

  ChatState copyWith({
    List<Message>? messages,
    ChatStatus? status,
    String? errorMessage,
    String? playingMessageId,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      errorMessage: errorMessage,
      playingMessageId: playingMessageId,
    );
  }

  @override
  List<Object?> get props => [messages, status, errorMessage, playingMessageId];
}