import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class CustomAudioRecorderField extends StatelessWidget {
  final bool isRecording;
  final String audioPath;
  final VoidCallback onStartRecording;
  final VoidCallback onStopRecording;
  final VoidCallback onDeleteAudio;

  // Audio player state parameters
  final String currentlyPlayingPath;
  final PlayerState audioPlayerState;
  final Duration audioDuration;
  final Duration audioPosition;
  final ValueChanged<String> onPlayAudio;
  final ValueChanged<Duration> onSeekAudio;

  const CustomAudioRecorderField({
    super.key,
    required this.isRecording,
    required this.audioPath,
    required this.onStartRecording,
    required this.onStopRecording,
    required this.onDeleteAudio,
    required this.currentlyPlayingPath,
    required this.audioPlayerState,
    required this.audioDuration,
    required this.audioPosition,
    required this.onPlayAudio,
    required this.onSeekAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isRecording) {
      return _ActiveRecordingWidget(
        onStop: onStopRecording,
        theme: theme,
        colorScheme: colorScheme,
      );
    } else if (audioPath.isNotEmpty) {
      return _buildAudioPlayer(context, audioPath);
    } else {
      return Row(
        children: [
          GestureDetector(
            onTap: onStartRecording,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 38,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EDFA),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'No audio recorded yet',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildAudioPlayer(BuildContext context, String path) {
    final isCurrent = currentlyPlayingPath == path;
    final isPlaying = isCurrent && audioPlayerState == PlayerState.playing;
    final duration = isCurrent ? audioDuration : Duration.zero;
    final position = isCurrent ? audioPosition : Duration.zero;

    final double progress = (duration.inMilliseconds > 0)
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    String formatDuration(Duration d) {
      final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
      final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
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
            onTap: () => onPlayAudio(path),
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
                  if (isCurrent && duration.inMilliseconds > 0) {
                    final newPos = Duration(
                      milliseconds: (val * duration.inMilliseconds).toInt(),
                    );
                    onSeekAudio(newPos);
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatDuration(isCurrent ? duration : Duration.zero),
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDeleteAudio,
            child: const Icon(Icons.close, color: Colors.grey, size: 16),
          ),
        ],
      ),
    );
  }
}

class _ActiveRecordingWidget extends StatefulWidget {
  final VoidCallback onStop;
  final ThemeData theme;
  final ColorScheme colorScheme;

  const _ActiveRecordingWidget({
    required this.onStop,
    required this.theme,
    required this.colorScheme,
  });

  @override
  State<_ActiveRecordingWidget> createState() => _ActiveRecordingWidgetState();
}

class _ActiveRecordingWidgetState extends State<_ActiveRecordingWidget> {
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _seconds++;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200, width: 1.0),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFCE8E6),
            ),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(15, (index) {
              final heights = [
                10, 14, 8, 12, 16, 10, 14, 8, 12, 16, 10, 14, 8, 12, 16,
              ];
              return Container(
                width: 2.5,
                height: heights[index % heights.length].toDouble(),
                margin: const EdgeInsets.symmetric(horizontal: 1.2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1.25),
                  color: widget.colorScheme.primary,
                ),
              );
            }),
          ),
          const Spacer(),
          Text(
            _formatDuration(_seconds),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: widget.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: widget.onStop,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFCE8E6),
              ),
              child: const Icon(Icons.stop, color: Colors.red, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}