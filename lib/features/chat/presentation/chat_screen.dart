import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siento_flutter_assignment/features/chat/presentation/widgets/chat_input_feild.dart';
import 'package:siento_flutter_assignment/features/chat/presentation/widgets/empty_state.dart';
import 'bloc/chat_bloc.dart';
import 'bloc/chat_event.dart';
import 'bloc/chat_state.dart';
import 'widgets/message_bubble.dart';
import '../../../core/theme/app_theme.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(width: 12),
            const Text('AI Voice Chat'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatBloc, ChatState>(
              builder: (context, state) {
                if (state.messages.isEmpty) {
                  return const EmptyStateWidget();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    final message = state.messages[index];
                    final isPlaying = state.playingMessageId == message.id;

                    return MessageBubble(
                      message: message,
                      isPlaying: isPlaying,
                      onPlayAudio: message.isAudioAvailable
                          ? () {
                        if (isPlaying) {
                          context.read<ChatBloc>().add(const StopAIResponse());
                        } else {
                          context
                              .read<ChatBloc>()
                              .add(PlayAIResponse(message.id));
                        }
                      }
                          : null,
                    );
                  },
                );
              },
            ),
          ),
          BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              return ChatInputField(
                onSendMessage: (message) {
                  context.read<ChatBloc>().add(SendTextMessage(message));
                },
                onSendVoiceMessage: (audioPath) {
                  context.read<ChatBloc>().add(SendVoiceMessage(audioPath));
                },
                isLoading: state.status == ChatStatus.loading,
              );
            },
          ),
        ],
      ),
    );
  }
}