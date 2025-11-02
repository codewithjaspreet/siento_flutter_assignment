import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/audio_utilities.dart';

class VoiceRecorderButton extends StatefulWidget {
  final Function(String audioPath) onRecordingComplete;

  const VoiceRecorderButton({
    Key? key,
    required this.onRecordingComplete,
  }) : super(key: key);

  @override
  State<VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<VoiceRecorderButton>
    with SingleTickerProviderStateMixin {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _handlePermissionAndStart();
    }
  }

  /// ✅ Handles permission before starting recording
  Future<void> _handlePermissionAndStart() async {
    final status = await Permission.microphone.status;

    if (status.isGranted) {
      await _startRecording();
      return;
    }

    if (status.isDenied) {
      final newStatus = await Permission.microphone.request();

      if (newStatus.isGranted) {
        await _startRecording();
        return;
      } else if (newStatus.isPermanentlyDenied) {
        _showPermissionDialog();
        return;
      } else {
        _showSnack('Microphone permission denied');
        return;
      }
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDialog();
    }
  }

  Future<void> _startRecording() async {
    try {
      final path = await AudioUtils.getAudioFilePath();

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      setState(() => _isRecording = true);
    } catch (e) {
      _showSnack('Failed to start recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);

      if (path != null) {
        widget.onRecordingComplete(path);
      }
    } catch (e) {
      _showSnack('Failed to stop recording: $e');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  /// ✅ Show dialog when permission permanently denied
  void _showPermissionDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Microphone Permission Required'),
        content: const Text(
          'To record audio, please enable microphone permission from settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.of(context).pop();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleRecording,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isRecording
                  ? AppTheme.secondaryColor.withOpacity(0.2)
                  : AppTheme.surfaceColor,
              border: Border.all(
                color: _isRecording
                    ? AppTheme.secondaryColor
                    : AppTheme.textSecondaryColor,
                width: _isRecording ? 3 : 2,
              ),
              boxShadow: _isRecording
                  ? [
                BoxShadow(
                  color: AppTheme.secondaryColor
                      .withOpacity(_animationController.value * 0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
                  : null,
            ),
            child: Icon(
              _isRecording ? Icons.stop : Icons.mic,
              color: _isRecording
                  ? AppTheme.secondaryColor
                  : AppTheme.textPrimaryColor,
              size: 28,
            ),
          );
        },
      ),
    );
  }
}
