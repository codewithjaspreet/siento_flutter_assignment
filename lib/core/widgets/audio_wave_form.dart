import 'package:flutter/material.dart';
import 'dart:math' as math;

class AudioWaveformWidget extends StatefulWidget {
  final bool isPlaying;
  final VoidCallback? onTap;
  final ColorScheme colorScheme;
  final bool isUserMessage;

  const AudioWaveformWidget({
    Key? key,
    this.isPlaying = false,
    this.onTap,
    required this.colorScheme,
    this.isUserMessage = false,
  }) : super(key: key);

  @override
  State<AudioWaveformWidget> createState() => _AudioWaveformWidgetState();
}

class _AudioWaveformWidgetState extends State<AudioWaveformWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(AudioWaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: widget.isUserMessage
                ? [widget.colorScheme.primary, widget.colorScheme.secondary]
                : [
              widget.colorScheme.surface,
              widget.colorScheme.surface.withOpacity(0.8)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.colorScheme.primary.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.colorScheme.primary.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: widget.isUserMessage
                  ? Colors.white
                  : widget.colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(120, 32),
                  painter: WaveformPainter(
                    animation: _controller.value,
                    isPlaying: widget.isPlaying,
                    color: widget.isUserMessage
                        ? Colors.white
                        : widget.colorScheme.primary,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class WaveformPainter extends CustomPainter {
  final double animation;
  final bool isPlaying;
  final Color color;

  WaveformPainter({
    required this.animation,
    required this.isPlaying,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const barCount = 24;
    const barWidth = 3.0;
    final spacing = (size.width - (barCount * barWidth)) / (barCount - 1);

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + spacing) + barWidth / 2;
      final baseHeight = _getBarHeight(i, barCount);
      final animatedHeight = isPlaying
          ? baseHeight * (0.5 + 0.5 * math.sin(animation * math.pi * 2 + i * 0.4))
          : baseHeight;

      final height = size.height * animatedHeight;
      final y1 = (size.height - height) / 2;
      final y2 = (size.height + height) / 2;

      canvas.drawLine(Offset(x, y1), Offset(x, y2), paint);
    }
  }

  double _getBarHeight(int index, int total) {
    final normalized = index / total;
    final wave = math.sin(normalized * math.pi * 2);
    final randomVariation = (index * 37) % 100 / 100.0;
    return 0.3 + (wave.abs() * 0.4) + (randomVariation * 0.3);
  }

  @override
  bool shouldRepaint(WaveformPainter oldDelegate) {
    return animation != oldDelegate.animation || isPlaying != oldDelegate.isPlaying;
  }
}