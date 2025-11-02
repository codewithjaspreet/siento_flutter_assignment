import 'package:flutter/material.dart';
import '../../../../core/widgets/audio_wave_form.dart';
import '../../data/models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isPlaying;
  final bool isPaused;
  final VoidCallback? onPlayAudio;
  final VoidCallback? onPauseAudio;
  final VoidCallback? onResumeAudio;
  final VoidCallback? onStopAudio;
  final ColorScheme colorScheme;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.colorScheme,
    this.isPlaying = false,
    this.isPaused = false,
    this.onPlayAudio,
    this.onPauseAudio,
    this.onResumeAudio,
    this.onStopAudio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUser = message.type == MessageType.user;
    final isProcessing = message.text.isEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) _buildAvatar(false),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              child: isProcessing
                  ? _buildProcessingIndicator()
                  : isUser
                  ? _buildUserMessage()
                  : _buildAIMessage(),
            ),
          ),
          const SizedBox(width: 8),
          if (isUser) _buildAvatar(true),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isUser) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isUser ? colorScheme.primary : colorScheme.secondary,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isUser ? Icons.person : Icons.smart_toy,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  Widget _buildProcessingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Processing',
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMessage() {
    return AudioWaveformWidget(
      isPlaying: isPlaying,
      onTap: onPlayAudio,
      colorScheme: colorScheme,
      isUserMessage: true,
    );
  }

  Widget _buildAIMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.text,
            style: TextStyle(
              fontSize: 15,
              color: colorScheme.onSurface,
              height: 1.5,
              letterSpacing: 0.2,
            ),
          ),
          if (message.isAudioAvailable) ...[
            const SizedBox(height: 12),
            _buildAudioControls(),
          ],
        ],
      ),
    );
  }

  Widget _buildAudioControls() {
    if (isPlaying || isPaused) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildControlButton(
            icon: isPaused ? Icons.play_circle_filled : Icons.pause_circle,
            label: isPaused ? 'Resume' : 'Pause',
            onTap: isPaused ? onResumeAudio : onPauseAudio,
          ),
          const SizedBox(width: 8),
          _buildControlButton(
            icon: Icons.stop_circle,
            label: 'Stop',
            onTap: onStopAudio,
          ),
        ],
      );
    }

    return _buildControlButton(
      icon: Icons.play_circle_filled,
      label: 'Listen',
      onTap: onPlayAudio,
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colorScheme.primary, colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}