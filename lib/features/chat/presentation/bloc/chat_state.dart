import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';

enum ChatStatus {
  initial,
  loading,
  transcribing,
  success,
  error,
  playing,
  paused,
  loadingHistory,
}

class ChatState extends Equatable {
  final List<Message> messages;
  final ChatStatus status;
  final String? errorMessage;
  final String? playingMessageId;
  final bool isDarkMode;
  final bool showHistory;

  const ChatState({
    this.messages = const [],
    this.status = ChatStatus.initial,
    this.errorMessage,
    this.playingMessageId,
    this.isDarkMode = true,
    this.showHistory = false,
  });

  ChatState copyWith({
    List<Message>? messages,
    ChatStatus? status,
    String? errorMessage,
    String? playingMessageId,
    bool? isDarkMode,
    bool? showHistory,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      errorMessage: errorMessage,
      playingMessageId: playingMessageId,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      showHistory: showHistory ?? this.showHistory,
    );
  }

  @override
  List<Object?> get props => [
    messages,
    status,
    errorMessage,
    playingMessageId,
    isDarkMode,
    showHistory,
  ];
}
