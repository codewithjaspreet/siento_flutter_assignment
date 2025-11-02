import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class SendTextMessage extends ChatEvent {
  final String message;

  const SendTextMessage(this.message);

  @override
  List<Object?> get props => [message];
}

class SendVoiceMessage extends ChatEvent {
  final String recognizedText;
  const SendVoiceMessage(this.recognizedText);
}

class PlayAIResponse extends ChatEvent {
  final String messageId;

  const PlayAIResponse(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

class StopAIResponse extends ChatEvent {
  const StopAIResponse();
}

class ToggleTheme extends ChatEvent {
  const ToggleTheme();
}

class ToggleHistoryView extends ChatEvent {
  const ToggleHistoryView();
}

class LoadChatHistory extends ChatEvent {
  const LoadChatHistory();
}

class ClearChatHistory extends ChatEvent {
  const ClearChatHistory();
}

class DeleteChatMessage extends ChatEvent {
  final String messageId;

  const DeleteChatMessage(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

class SaveChatHistory extends ChatEvent {
  const SaveChatHistory();
}
class PauseAIResponse extends ChatEvent {
  const PauseAIResponse();

  @override
  List<Object?> get props => [];
}

class ResumeAIResponse extends ChatEvent {
  const ResumeAIResponse();

  @override
  List<Object?> get props => [];
}