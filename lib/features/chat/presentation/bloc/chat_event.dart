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
  final String audioFilePath;

  const SendVoiceMessage(this.audioFilePath);

  @override
  List<Object?> get props => [audioFilePath];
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