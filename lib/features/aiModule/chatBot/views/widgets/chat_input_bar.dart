import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:transportation/features/aiModule/chatBot/controllers/chat_bot_controller.dart';
import 'pulsing_mic_button.dart';

class ChatInputBar extends StatelessWidget {
  final double bottomPadding;

  const ChatInputBar({super.key, required this.bottomPadding});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.find<ChatBotController>();

    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            if (controller.selectedAttachmentName.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.attach_file, size: 16, color: Colors.blue),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      controller.selectedAttachmentName.value,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => controller.clearAttachment(),
                    child: const Icon(Icons.close, size: 16, color: Colors.blue),
                  ),
                ],
              ),
            );
          }),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.messageController,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Ask me anything...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[500],
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                    prefixIcon: IconButton(
                      icon: const Icon(Icons.add, color: Colors.blue),
                      onPressed: () => controller.toggleAttachmentMenu(),
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PulsingMicButton(),
                        Obx(() {
                          final hasText = controller.messageText.value.trim().isNotEmpty;
                          final hasAttachment = controller.selectedAttachmentName.value.isNotEmpty;
                          if (!hasText && !hasAttachment) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            icon: controller.isSendingMessage.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Icon(Icons.send, color: Theme.of(context).primaryColor),
                            onPressed: controller.isSendingMessage.value
                                ? null
                                : () => controller.sendMessage(),
                          );
                        }),
                      ],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : Colors.grey[300]!, width: 1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : Colors.grey[300]!, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 1),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onSubmitted: (_) => controller.sendMessage(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AttachmentPopupMenu extends StatelessWidget {
  const AttachmentPopupMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.find<ChatBotController>();

    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPopMenuItem(context, Icons.camera_alt, 'Camera', Colors.purple, () => controller.pickImage(ImageSource.camera)),
          Divider(height: 1, color: isDark ? Colors.grey[700] : Colors.grey[300]),
          _buildPopMenuItem(context, Icons.photo, 'Photos', Colors.blue, () => controller.pickImage(ImageSource.gallery)),
          Divider(height: 1, color: isDark ? Colors.grey[700] : Colors.grey[300]),
          _buildPopMenuItem(context, Icons.insert_drive_file, 'Files', Colors.orange, () => controller.pickFile()),
        ],
      ),
    );
  }

  Widget _buildPopMenuItem(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      dense: true,
      leading: Icon(icon, color: color, size: 20),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
      onTap: onTap,
    );
  }
}
