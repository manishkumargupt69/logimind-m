import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import 'package:transportation/features/aiModule/chatBot/controllers/chat_bot_controller.dart';
import 'package:transportation/features/aiModule/chatBot/utils/chat_date_extension.dart';
import 'widgets/chat_history_drawer.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/chat_message_bubble.dart';

class ChatBotScreen extends GetView<ChatBotController> {
  final bool? isInsideNavBar;
  final bool? isParentKeyboardOpen;

  const ChatBotScreen({
    super.key,
    this.isInsideNavBar,
    this.isParentKeyboardOpen,
  });

  bool _isKeyboardOpen(BuildContext context) {
    if (isParentKeyboardOpen == true) return true;
    try {
      if (View.of(context).viewInsets.bottom > 0) return true;
    } catch (_) {}
    try {
      final rootContext = Get.context;
      if (rootContext != null && MediaQuery.of(rootContext).viewInsets.bottom > 0) {
        return true;
      }
    } catch (_) {}
    return MediaQuery.of(context).viewInsets.bottom > 0;
  }

  bool _resolveHasFloatingNavBar(BuildContext context) {
    if (isInsideNavBar != null) return isInsideNavBar!;
    final dynamic args = Get.arguments;
    if (args is Map && args['isInsideNavBar'] is bool) {
      return args['isInsideNavBar'] as bool;
    }
    return !Navigator.of(context).canPop();
  }

  double _getBottomPadding(BuildContext context) {
    if (_isKeyboardOpen(context)) {
      return 10.0;
    }

    final hasFloatingNavBar = _resolveHasFloatingNavBar(context);
    if (hasFloatingNavBar) {
      return 88.0;
    }

    final bottomInset = MediaQuery.of(context).padding.bottom;
    return bottomInset > 0 ? bottomInset + 4.0 : 12.0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : Colors.white,
      appBar: GradientAppBar(
        title: 'AI ChatBot',
        actions: [
          Obx(() {
            if (controller.messages.isEmpty && controller.currentChatId.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return IconButton(
              icon: const Icon(Icons.add_comment, color: Colors.white),
              onPressed: () => controller.startNewChat(),
              tooltip: 'New Chat',
            );
          }),
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: const ChatHistoryDrawer(),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (controller.messages.isEmpty && !controller.isThinking.value) {
                    return _buildEmptyState(context);
                  }
                  final messageCount = controller.messages.length;
                  final showThinking = controller.isThinking.value;

                  return ListView.builder(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messageCount + (showThinking ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < messageCount) {
                        final message = controller.messages[index];
                        bool showDateHeader = false;
                        if (index == 0) {
                          showDateHeader = true;
                        } else {
                          final prevMessage = controller.messages[index - 1];
                          if (message.createdAt != null && prevMessage.createdAt != null) {
                            final date = DateFormat('yyyy-MM-dd').format(message.createdAt!.toLocal());
                            final prevDate = DateFormat('yyyy-MM-dd').format(prevMessage.createdAt!.toLocal());
                            if (date != prevDate) {
                              showDateHeader = true;
                            }
                          }
                        }

                        return Column(
                          children: [
                            if (showDateHeader && message.createdAt != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 1),
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF334155) : Colors.grey[300],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      message.createdAt!.toChatHeaderString(),
                                      style: TextStyle(
                                        color: isDark ? Colors.white : Colors.grey[700],
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ChatMessageBubble(message: message),
                          ],
                        );
                      } else {
                        return ThinkingBubble(message: controller.thinkingMessage.value);
                      }
                    },
                  );
                }),
              ),
              Obx(() => controller.isSendingMessage.value
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: LinearProgressIndicator(),
                    )
                  : const SizedBox.shrink()),
              ChatInputBar(bottomPadding: _getBottomPadding(context)),
            ],
          ),
          Obx(() {
            if (!controller.showAttachmentMenu.value) return const SizedBox.shrink();
            final bottomPadding = _getBottomPadding(context);
            return Positioned.fill(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: () => controller.showAttachmentMenu.value = false,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                  Positioned(
                    bottom: bottomPadding + 58.0,
                    left: 16,
                    child: const AttachmentPopupMenu(),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '👋 ${controller.greeting},',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          Text(
            '${controller.userName.value}!',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "I'm your Logistics AI Assistant.",
            style: TextStyle(fontSize: 18, color: isDark ? Colors.white70 : Colors.black54),
          ),
          Text(
            "How can I help you today?",
            style: TextStyle(fontSize: 18, color: isDark ? Colors.white70 : Colors.black54),
          ),
        ],
      ),
    );
  }
}
