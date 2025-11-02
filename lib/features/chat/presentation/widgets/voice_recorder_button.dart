import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceRecorderButton extends StatefulWidget {
  final Function(String) onSpeechRecognized;
  final bool isDisabled;
  final ColorScheme colorScheme;

  const VoiceRecorderButton({
    Key? key,
    required this.onSpeechRecognized,
    required this.colorScheme,
    this.isDisabled = false,
  }) : super(key: key);

  @override
  State<VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<VoiceRecorderButton>
    with SingleTickerProviderStateMixin {
  bool _isListening = false;
  late stt.SpeechToText _speech;
  String _recognizedText = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleMicTap() async {
    if (widget.isDisabled) return;

    if (_isListening) {
      await _speech.stop();
      _pulseController.stop();
      _pulseController.reset();
      setState(() => _isListening = false);

      if (_recognizedText.trim().isNotEmpty) {
        widget.onSpeechRecognized(_recognizedText.trim());
      }
      return;
    }

    bool available = await _speech.initialize(
      onError: (err) => debugPrint('Speech error: $err'),
      onStatus: (status) => debugPrint('Status: $status'),
    );

    if (!available) return;

    setState(() {
      _isListening = true;
      _recognizedText = '';
    });
    _pulseController.repeat(reverse: true);

    _speech.listen(
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 2),
      partialResults: true,
      cancelOnError: false,
      listenMode: stt.ListenMode.dictation,
      localeId: 'en-IN',
      onResult: (result) {
        if (result.recognizedWords.isNotEmpty) {
          setState(() => _recognizedText = result.recognizedWords);
        }

        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          _speech.stop();
          _pulseController.stop();
          _pulseController.reset();
          setState(() => _isListening = false);
          widget.onSpeechRecognized(result.recognizedWords.trim());
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = widget.colorScheme;

    return GestureDetector(
      onTap: _handleMicTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isListening)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _recognizedText.isEmpty ? "Listening..." : _recognizedText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.8),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isListening ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _isListening
                          ? [Colors.red.shade400, Colors.red.shade600]
                          : [colorScheme.primary, colorScheme.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isListening
                            ? Colors.red.shade400
                            : colorScheme.primary)
                            .withOpacity(0.4),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isListening ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              );
            },
          ),
          if (!_isListening)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Tap to speak',
                style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}