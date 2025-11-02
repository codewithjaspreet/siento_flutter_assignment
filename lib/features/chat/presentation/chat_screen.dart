import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/message_model.dart';
import 'bloc/chat_bloc.dart';
import 'bloc/chat_event.dart';
import 'bloc/chat_state.dart';
import 'chat_history.dart';
import 'widgets/message_bubble.dart';
import 'widgets/voice_recorder_button.dart';
import 'widgets/empty_state.dart';
import '../../../core/theme/app_theme.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final colorScheme = AppTheme.getColorScheme(state.isDarkMode);

        if (state.showHistory) {
          return const HistoryPage();
        }

        return Scaffold(
          backgroundColor: colorScheme.background,
          appBar: _buildAppBar(context, state, colorScheme),
          body: Column(
            children: [
              Expanded(
                child: _buildChatContent(context, state, colorScheme),
              ),
              _buildBottomBar(context, state, colorScheme),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context,
      ChatState state,
      ColorScheme colorScheme,
      ) {
    return AppBar(
      elevation: 0,
      backgroundColor: colorScheme.surface,
      title: Row(
        children: [
          IconButton(
            icon: Icon(
              state.showHistory ? Icons.chat : Icons.history,
              color: colorScheme.primary,
            ),
            onPressed: () {
              context.read<ChatBloc>().add(const ToggleHistoryView());
            },
            tooltip: state.showHistory ? 'Chat' : 'History',
          ),
          IconButton(
            icon: Icon(
              state.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: colorScheme.primary,
            ),
            onPressed: () {
              context.read<ChatBloc>().add(const ToggleTheme());
            },
            tooltip: state.isDarkMode ? 'Light Mode' : 'Dark Mode',
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildChatContent(
      BuildContext context,
      ChatState state,
      ColorScheme colorScheme,
      ) {
    return BlocListener<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state.status == ChatStatus.error && state.errorMessage != null) {
          _showErrorSnackBar(context, state.errorMessage!, colorScheme);
        }
      },
      child: state.messages.isEmpty
          ? EmptyStateWidget(colorScheme: colorScheme)
          : _ChatMessagesList(
        messages: state.messages,
        playingMessageId: state.playingMessageId,
        status: state.status,
        colorScheme: colorScheme,
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context,
      ChatState state,
      ColorScheme colorScheme,
      ) {
    final isDisabled = state.status == ChatStatus.loading ||
        state.status == ChatStatus.transcribing;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.status == ChatStatus.loading ||
                state.status == ChatStatus)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      state.status == ChatStatus.transcribing
                          ? 'Processing audio...'
                          : 'Getting AI response...',
                      style: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.7),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VoiceRecorderButton(
                  colorScheme: Theme.of(context).colorScheme,
                  onSpeechRecognized: (recognizedText) {
                    context.read<ChatBloc>().add(SendVoiceMessage(recognizedText));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(
      BuildContext context,
      String message,
      ColorScheme colorScheme,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class _ChatMessagesList extends StatefulWidget {
  final List<Message> messages;
  final String? playingMessageId;
  final ChatStatus status;
  final ColorScheme colorScheme;

  const _ChatMessagesList({
    required this.messages,
    required this.playingMessageId,
    required this.status,
    required this.colorScheme,
  });

  @override
  State<_ChatMessagesList> createState() => _ChatMessagesListState();
}

class _ChatMessagesListState extends State<_ChatMessagesList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void didUpdateWidget(_ChatMessagesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      itemCount: widget.messages.length,
      itemBuilder: (context, index) {
        final message = widget.messages[index];
        final isCurrentMessage = widget.playingMessageId == message.id;
        final isPlaying = isCurrentMessage && widget.status == ChatStatus.playing;
        final isPaused = isCurrentMessage && widget.status == ChatStatus.paused;

        return MessageBubble(
          message: message,
          isPlaying: isPlaying,
          isPaused: isPaused,
          colorScheme: widget.colorScheme,
          onPlayAudio: message.isAudioAvailable
              ? () => _handlePlayAudio(context, message.id)
              : null,
          onPauseAudio: isPlaying
              ? () => context.read<ChatBloc>().add(const PauseAIResponse())
              : null,
          onResumeAudio: isPaused
              ? () => context.read<ChatBloc>().add(const ResumeAIResponse())
              : null,
          onStopAudio: (isPlaying || isPaused)
              ? () => context.read<ChatBloc>().add(const StopAIResponse())
              : null,
        );
      },
    );
  }

  void _handlePlayAudio(BuildContext context, String messageId) {
    context.read<ChatBloc>().add(PlayAIResponse(messageId));
  }
}