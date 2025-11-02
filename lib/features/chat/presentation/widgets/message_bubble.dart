import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isPlaying;
  final VoidCallback? onPlayAudio;

  const MessageBubble({
    Key? key,
    required this.message,
    this.isPlaying = false,
    this.onPlayAudio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUser = message.type == MessageType.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.userMessageColor : AppTheme.aiMessageColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: const TextStyle(
                color: AppTheme.textPrimaryColor,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    color: AppTheme.textSecondaryColor.withOpacity(0.7),
                    fontSize: 11,
                  ),
                ),
                if (!isUser && message.isAudioAvailable) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onPlayAudio,
                    child: Icon(
                      isPlaying ? Icons.stop_circle : Icons.volume_up,
                      size: 18,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}