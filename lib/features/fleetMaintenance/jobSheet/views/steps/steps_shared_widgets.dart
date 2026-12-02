import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../controllers/job_sheet_form_controller.dart';

export 'package:transportation/core/widgets/dialogs/image_preview_dialog.dart';

class CapsuleAudioPlayer extends StatelessWidget {
  final JobSheetFormController controller;
  final String path;

  const CapsuleAudioPlayer({
    super.key,
    required this.controller,
    required this.path,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isCurrent = controller.currentlyPlayingPath.value == path;
      final isPlaying =
          isCurrent && controller.audioPlayerState.value == PlayerState.playing;
      final duration = isCurrent
          ? controller.audioDuration.value
          : Duration.zero;
      final position = isCurrent
          ? controller.audioPosition.value
          : Duration.zero;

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
          color: const Color(0xFFF1EEFA), // Light lavender background
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => controller.playAudio(path),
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
              formatDuration(position),
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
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
                      controller.seekAudio(newPos);
                    }
                  },
                ),
              ),
            ),
            Text(
              formatDuration(duration),
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class ComplaintsAudioPlayer extends StatelessWidget {
  final JobSheetFormController controller;
  final String path;
  final bool showDelete;
  final VoidCallback? onDelete;

  const ComplaintsAudioPlayer({
    super.key,
    required this.controller,
    required this.path,
    this.showDelete = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isCurrent = controller.currentlyPlayingPath.value == path;
      final isPlaying =
          isCurrent && controller.audioPlayerState.value == PlayerState.playing;
      final duration = isCurrent
          ? controller.audioDuration.value
          : Duration.zero;
      final position = isCurrent
          ? controller.audioPosition.value
          : Duration.zero;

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
              onTap: () => controller.playAudio(path),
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
                      controller.seekAudio(newPos);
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
            if (showDelete) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  if (onDelete != null) {
                    onDelete!();
                  } else {
                    controller.currentRecordPath.value = '';
                  }
                },
                child: const Icon(Icons.close, color: Colors.grey, size: 16),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class ActiveRecordingWidget extends StatefulWidget {
  final VoidCallback onStop;
  final ThemeData theme;
  final ColorScheme colorScheme;

  const ActiveRecordingWidget({
    super.key,
    required this.onStop,
    required this.theme,
    required this.colorScheme,
  });

  @override
  State<ActiveRecordingWidget> createState() => _ActiveRecordingWidgetState();
}

class _ActiveRecordingWidgetState extends State<ActiveRecordingWidget> {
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
                10,
                14,
                8,
                12,
                16,
                10,
                14,
                8,
                12,
                16,
                10,
                14,
                8,
                12,
                16,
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

class ExpandableRemarksText extends StatefulWidget {
  final String text;
  final String prefix;
  final bool isItalicPlaceholder;
  final Color? color;
  final bool isItalic;

  const ExpandableRemarksText({
    super.key,
    required this.text,
    this.prefix = '',
    this.isItalicPlaceholder = false,
    this.color,
    this.isItalic = true,
  });

  @override
  State<ExpandableRemarksText> createState() => _ExpandableRemarksTextState();
}

class _ExpandableRemarksTextState extends State<ExpandableRemarksText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final textColor = widget.color ?? Colors.black54;

    if (text.isEmpty || text == '—') {
      return Text.rich(
        TextSpan(
          children: [
            if (widget.prefix.isNotEmpty)
              TextSpan(
                text: widget.prefix,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontStyle: FontStyle.normal,
                ),
              ),
            TextSpan(
              text: '—',
              style: TextStyle(
                fontSize: 12,
                color: textColor,
                fontStyle: widget.isItalic ? FontStyle.italic : FontStyle.normal,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    if (widget.isItalicPlaceholder && text == 'Add remarks...') {
      return Text.rich(
        TextSpan(
          children: [
            if (widget.prefix.isNotEmpty)
              TextSpan(
                text: widget.prefix,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontStyle: FontStyle.normal,
                ),
              ),
            TextSpan(
              text: text,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade400,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    // Length limit to trigger "Show More"
    const int limit = 80;
    final bool canExpand = text.length > limit;

    if (!canExpand) {
      return Text.rich(
        TextSpan(
          children: [
            if (widget.prefix.isNotEmpty)
              TextSpan(
                text: widget.prefix,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontStyle: FontStyle.normal,
                ),
              ),
            TextSpan(
              text: text,
              style: TextStyle(
                fontSize: 12,
                color: textColor,
                fontStyle: widget.isItalic ? FontStyle.italic : FontStyle.normal,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    final displayText = _isExpanded ? text : '${text.substring(0, limit)}...';
    final linkText = _isExpanded ? 'Show Less' : 'Show More';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              if (widget.prefix.isNotEmpty)
                TextSpan(
                  text: widget.prefix,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              TextSpan(
                text: displayText,
                style: TextStyle(
                  fontSize: 12,
                  color: textColor,
                  fontStyle: widget.isItalic ? FontStyle.italic : FontStyle.normal,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Text(
              linkText,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
