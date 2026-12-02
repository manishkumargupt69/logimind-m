import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/features/aiModule/chatBot/controllers/chat_bot_controller.dart';

class PulsingMicButton extends StatefulWidget {
  const PulsingMicButton({super.key});

  @override
  State<PulsingMicButton> createState() => _PulsingMicButtonState();
}

class _PulsingMicButtonState extends State<PulsingMicButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final controller = Get.find<ChatBotController>();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isListening = controller.isListening.value;
      if (isListening) {
        if (!_animationController.isAnimating) {
          _animationController.repeat(reverse: true);
        }
      } else {
        if (_animationController.isAnimating) {
          _animationController.stop();
          _animationController.reset();
        }
      }

      return Stack(
        alignment: Alignment.center,
        children: [
          if (isListening)
            ScaleTransition(
              scale: Tween(begin: 1.0, end: 1.5).animate(
                CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
              ),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withValues(alpha: 0.3),
                ),
              ),
            ),
          IconButton(
            icon: Icon(
              isListening ? Icons.mic : Icons.mic_none,
              color: isListening ? Colors.red : Colors.grey,
            ),
            onPressed: () => controller.toggleListening(),
          ),
        ],
      );
    });
  }
}
