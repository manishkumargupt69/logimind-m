import 'package:flutter/material.dart';

class CommonAudioPlayer extends StatelessWidget {
  final String path;
  final bool isPlaying;
  final Duration duration;
  final Duration position;
  final ValueChanged<String> onPlayPause;
  final ValueChanged<Duration> onSeek;

  const CommonAudioPlayer({
    super.key,
    required this.path,
    required this.isPlaying,
    required this.duration,
    required this.position,
    required this.onPlayPause,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (duration.inMilliseconds > 0)
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    String formatDuration(Duration time) {
      final minutes = time.inMinutes.remainder(60).toString(); // Single digit
      final seconds = time.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$minutes:$seconds';
    }

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEFA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3DCF7), width: 1.0),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onPlayPause(path),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Icon(
                isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${formatDuration(position)} / ${formatDuration(duration)}',
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 5,
                ),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 8),
                activeTrackColor: Theme.of(context).colorScheme.primary,
                inactiveTrackColor: const Color(0xFFE3DCF7),
                thumbColor: Theme.of(context).colorScheme.primary,
                trackShape: const RectangularSliderTrackShape(),
              ),
              child: Slider(
                value: progress.clamp(0.0, 1.0),
                onChanged: (val) {
                  if (duration.inMilliseconds > 0) {
                    final newPos = Duration(
                      milliseconds: (val * duration.inMilliseconds).toInt(),
                    );
                    onSeek(newPos);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
