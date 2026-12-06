import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/features/aiModule/chatBot/controllers/chat_bot_controller.dart';
import 'package:transportation/features/aiModule/chatBot/models/chat_message_model.dart';
import 'bouncing_dots.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessageModel message;

  const ChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<ChatBotController>();

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
            decoration: BoxDecoration(
              color: message.isUser
                  ? theme.primaryColor
                  : (isDark ? const Color(0xFF1E293B) : Colors.grey[200]),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(message.isUser ? 16 : 0),
                bottomRight: Radius.circular(message.isUser ? 0 : 16),
              ),
            ),
            child: Text(
              message.message,
              style: TextStyle(
                color: message.isUser
                    ? Colors.white
                    : (isDark ? Colors.white : Colors.black87),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!message.isUser)
                  Obx(() {
                    final messageKey = '${message.createdAt?.millisecondsSinceEpoch ?? 0}_${identityHashCode(message)}';
                    final isThisSpeaking = controller.isSpeaking.value &&
                        controller.speakingMessageId.value == messageKey;
                    return GestureDetector(
                      onTap: () => controller.speak(message.message, messageId: messageKey),
                      child: Icon(
                        isThisSpeaking ? Icons.volume_up : Icons.volume_off,
                        size: 18,
                        color: isThisSpeaking ? theme.primaryColor : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      ),
                    );
                  }),
                if (!message.isUser) const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: message.message));
                    SnackbarHelper.showSuccess('Message copied to clipboard', title: "Success");
                  },
                  child: Icon(
                    Icons.copy_all_outlined,
                    size: 18,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 8),
                if (message.createdAt != null)
                  Text(
                    DateFormat('HH:mm').format(message.createdAt!.toLocal()),
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[500],
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
          if (message.isInterrupted) ...[
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => controller.retryLastMessage(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh, size: 14, color: theme.primaryColor),
                    const SizedBox(width: 4),
                    Text(
                      'Retry',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class ThinkingBubble extends StatelessWidget {
  final String message;

  const ThinkingBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF9147FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 30,
                  width: 1.5,
                  color: const Color(0xFF9147FF).withValues(alpha: 0.3),
                ),
                const SizedBox(width: 12),
                const BouncingDots(),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    message.isEmpty ? 'Thinking...' : message,
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontStyle: FontStyle.italic,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 4),
              child: Text(
                DateFormat('HH:mm').format(DateTime.now()),
                style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[500], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
