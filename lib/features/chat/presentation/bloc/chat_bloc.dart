import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository chatRepository;
  final FlutterTts flutterTts;
  final Uuid uuid = const Uuid();

  ChatBloc({
    required this.chatRepository,
  })  : flutterTts = FlutterTts(),
        super(const ChatState()) {
    _initializeTts();

    on<SendTextMessage>(_onSendTextMessage);
    on<SendVoiceMessage>(_onSendVoiceMessage);
    on<PlayAIResponse>(_onPlayAIResponse);
    on<StopAIResponse>(_onStopAIResponse);
  }

  void _initializeTts() {
    flutterTts.setLanguage('en-US');
    flutterTts.setSpeechRate(0.5);
    flutterTts.setVolume(1.0);
    flutterTts.setPitch(1.0);
  }

  Future<void> _onSendTextMessage(
      SendTextMessage event,
      Emitter<ChatState> emit,
      ) async {
    if (event.message.trim().isEmpty) return;

    // Add user message
    final userMessage = Message(
      id: uuid.v4(),
      text: event.message,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      messages: [...state.messages, userMessage],
      status: ChatStatus.loading,
    ));

    try {
      // Get AI response
      final aiResponseText = await chatRepository.getAIResponse(event.message);

      final aiMessage = Message(
        id: uuid.v4(),
        text: aiResponseText,
        type: MessageType.ai,
        timestamp: DateTime.now(),
        isAudioAvailable: true,
      );

      emit(state.copyWith(
        messages: [...state.messages, aiMessage],
        status: ChatStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to get AI response: $e',
      ));
    }
  }

  Future<void> _onSendVoiceMessage(
      SendVoiceMessage event,
      Emitter<ChatState> emit,
      ) async {
    emit(state.copyWith(status: ChatStatus.loading));

    try {
      // Transcribe audio using chat repository
      final transcribedText = await chatRepository.transcribeAudio(event.audioFilePath);

      // Send transcribed text as message
      if (transcribedText.isNotEmpty) {
        add(SendTextMessage(transcribedText));
      } else {
        emit(state.copyWith(
          status: ChatStatus.error,
          errorMessage: 'Could not transcribe audio',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to process voice message: $e',
      ));
    }
  }

  Future<void> _onPlayAIResponse(
      PlayAIResponse event,
      Emitter<ChatState> emit,
      ) async {
    final message = state.messages.firstWhere(
          (msg) => msg.id == event.messageId,
      orElse: () => Message(
        id: '',
        text: '',
        type: MessageType.ai,
        timestamp: DateTime.now(),
      ),
    );

    if (message.id.isEmpty) return;

    emit(state.copyWith(
      status: ChatStatus.playing,
      playingMessageId: event.messageId,
    ));

    try {
      await flutterTts.speak(message.text);
      emit(state.copyWith(
        status: ChatStatus.success,
        playingMessageId: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to play audio: $e',
        playingMessageId: null,
      ));
    }
  }

  Future<void> _onStopAIResponse(
      StopAIResponse event,
      Emitter<ChatState> emit,
      ) async {
    await flutterTts.stop();
    emit(state.copyWith(
      status: ChatStatus.success,
      playingMessageId: null,
    ));
  }

  @override
  Future<void> close() {
    flutterTts.stop();
    chatRepository.dispose();
    return super.close();
  }
}