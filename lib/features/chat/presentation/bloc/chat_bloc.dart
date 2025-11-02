import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/chat_preferences.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository chatRepository;
  final FlutterTts flutterTts;
  final AudioPlayer audioPlayer;
  final Uuid uuid = const Uuid();

  ChatBloc({
    required this.chatRepository,
  })  : flutterTts = FlutterTts(),
        audioPlayer = AudioPlayer(),
        super(const ChatState()) {
    _initializeTts();
    _initializeAudioPlayer();

    on<SendVoiceMessage>(_onSendVoiceMessage);
    on<PlayAIResponse>(_onPlayAIResponse);
    on<StopAIResponse>(_onStopAIResponse);
    on<PauseAIResponse>(_onPauseAIResponse);
    on<ResumeAIResponse>(_onResumeAIResponse);
    on<ToggleTheme>(_onToggleTheme);
    on<ToggleHistoryView>(_onToggleHistoryView);
    on<LoadChatHistory>(_onLoadChatHistory);
    on<ClearChatHistory>(_onClearChatHistory);
    on<DeleteChatMessage>(_onDeleteChatMessage);
    on<SaveChatHistory>(_onSaveChatHistory);

    add(const LoadChatHistory());
  }

  void _initializeTts() {
    flutterTts.setLanguage('en-US');
    flutterTts.setSpeechRate(0.5);
    flutterTts.setVolume(1.0);
    flutterTts.setPitch(1.0);

    flutterTts.setCompletionHandler(() {
      add(const StopAIResponse());
    });
  }

  void _initializeAudioPlayer() {
    audioPlayer.setReleaseMode(ReleaseMode.stop);

    audioPlayer.onPlayerComplete.listen((_) {
      add(const StopAIResponse());
    });
  }

  Future<void> _onSendVoiceMessage(
      SendVoiceMessage event,
      Emitter<ChatState> emit,
      ) async {
    final userMessage = Message(
      id: uuid.v4(),
      text: event.recognizedText,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      messages: [...state.messages, userMessage],
      status: ChatStatus.loading,
    ));

    try {
      final aiResponse = await chatRepository.sendMessageToGemini(event.recognizedText);

      final aiMessage = Message(
        id: uuid.v4(),
        text: aiResponse,
        type: MessageType.ai,
        timestamp: DateTime.now(),
      );

      emit(state.copyWith(
        messages: [...state.messages, aiMessage],
        status: ChatStatus.success,
      ));

      add(const SaveChatHistory());
      add(PlayAIResponse(aiMessage.id));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: e.toString(),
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

    await audioPlayer.stop();
    await flutterTts.stop();

    emit(state.copyWith(
      status: ChatStatus.playing,
      playingMessageId: event.messageId,
    ));

    try {
      if (message.type == MessageType.user && message.audioPath != null) {
        await audioPlayer.play(DeviceFileSource(message.audioPath!));
      } else if (message.type == MessageType.ai) {
        await flutterTts.speak(message.text);
      }
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to play audio: $e',
        playingMessageId: null,
      ));
    }
  }

  Future<void> _onPauseAIResponse(
      PauseAIResponse event,
      Emitter<ChatState> emit,
      ) async {
    try {
      await audioPlayer.pause();
      await flutterTts.pause();

      emit(state.copyWith(
        status: ChatStatus.paused,
      ));
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  Future<void> _onResumeAIResponse(
      ResumeAIResponse event,
      Emitter<ChatState> emit,
      ) async {
    try {
      await audioPlayer.resume();
      await flutterTts.speak("");

      emit(state.copyWith(
        status: ChatStatus.playing,
      ));
    } catch (e) {
      debugPrint('Error resuming audio: $e');
    }
  }

  Future<void> _onStopAIResponse(
      StopAIResponse event,
      Emitter<ChatState> emit,
      ) async {
    try {
      await audioPlayer.stop();
      await flutterTts.stop();
    } catch (e) {
      debugPrint('Error stopping audio: $e');
    }

    emit(state.copyWith(
      status: ChatStatus.success,
      playingMessageId: null,
    ));
  }

  void _onToggleTheme(
      ToggleTheme event,
      Emitter<ChatState> emit,
      ) {
    emit(state.copyWith(isDarkMode: !state.isDarkMode));
  }

  void _onToggleHistoryView(
      ToggleHistoryView event,
      Emitter<ChatState> emit,
      ) {
    emit(state.copyWith(showHistory: !state.showHistory));
  }

  Future<void> _onLoadChatHistory(
      LoadChatHistory event,
      Emitter<ChatState> emit,
      ) async {
    try {
      emit(state.copyWith(status: ChatStatus.loadingHistory));

      final historyData = await ChatPreferences.loadChatHistory();
      final messages = historyData.map((data) => Message.fromJson(data)).toList();

      emit(state.copyWith(
        messages: messages,
        status: ChatStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to load chat history',
      ));
    }
  }

  Future<void> _onClearChatHistory(
      ClearChatHistory event,
      Emitter<ChatState> emit,
      ) async {
    try {
      await ChatPreferences.clearChatHistory();
      emit(state.copyWith(
        messages: [],
        status: ChatStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to clear chat history',
      ));
    }
  }

  Future<void> _onDeleteChatMessage(
      DeleteChatMessage event,
      Emitter<ChatState> emit,
      ) async {
    try {
      final updatedMessages = state.messages
          .where((msg) => msg.id != event.messageId)
          .toList();

      await ChatPreferences.deleteChatMessage(event.messageId);

      emit(state.copyWith(
        messages: updatedMessages,
        status: ChatStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.error,
        errorMessage: 'Failed to delete message',
      ));
    }
  }

  Future<void> _onSaveChatHistory(
      SaveChatHistory event,
      Emitter<ChatState> emit,
      ) async {
    try {
      final messagesData = state.messages.map((msg) => msg.toJson()).toList();
      await ChatPreferences.saveChatHistory(messagesData);
    } catch (e) {
      debugPrint('Error saving chat history: $e');
    }
  }

  @override
  Future<void> close() {
    audioPlayer.dispose();
    flutterTts.stop();
    chatRepository.dispose();
    return super.close();
  }
}