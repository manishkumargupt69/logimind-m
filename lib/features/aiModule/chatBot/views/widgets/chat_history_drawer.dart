import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/features/aiModule/chatBot/controllers/chat_bot_controller.dart';
import 'package:transportation/features/aiModule/chatBot/utils/chat_date_extension.dart';

class ChatHistoryDrawer extends StatelessWidget {
  const ChatHistoryDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    final controller = Get.find<ChatBotController>();

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 15,
              bottom: 15,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, primaryColor.withValues(alpha: 0.8)],
              ),
            ),
            child: const Center(
              child: Text(
                'AI Chatbot',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              controller: controller.historyScrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      ExpansionTile(
                        leading: Icon(Icons.flash_on, color: isDark ? Colors.grey[400] : Colors.grey, size: 20),
                        title: Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                        dense: true,
                        visualDensity: const VisualDensity(vertical: -4),
                        children: controller.quickActions
                            .map((action) => ListTile(
                                  dense: true,
                                  visualDensity: const VisualDensity(vertical: -4),
                                  contentPadding: const EdgeInsets.only(left: 48, right: 16),
                                  title: Text(action['title']!, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)),
                                  onTap: () {
                                    Get.back();
                                    controller.sendMessage(query: action['query']);
                                  },
                                ))
                            .toList(),
                      ),
                      Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[300]),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Recent History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black87)),
                        ),
                      ),
                    ],
                  ),
                ),
                Obx(() {
                  if (controller.isLoadingHistory.value) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }
                  if (controller.historyItems.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'No previous chats found',
                            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < controller.historyItems.length) {
                          final item = controller.historyItems[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.grey[200]!),
                            ),
                            child: ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              visualDensity: const VisualDensity(vertical: -2),
                              title: Text(
                                item.title ?? 'Untitled Chat',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87),
                              ),
                              subtitle: Text(
                                () {
                                  if (item.createdAt == null) return '';
                                  final date = DateTime.tryParse(item.createdAt!)?.toLocal();
                                  if (date == null) return '';
                                  return '${date.toChatHeaderString()} ${DateFormat('HH:mm').format(date)}';
                                }(),
                                style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                              ),
                              leading: Icon(Icons.forum_outlined, color: primaryColor, size: 20),
                              onTap: () {
                                Get.back();
                                controller.loadSession(item);
                              },
                            ),
                          );
                        } else {
                          return controller.isFetchingMoreHistory.value
                              ? const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Center(child: CircularProgressIndicator()),
                                )
                              : const SizedBox.shrink();
                        }
                      },
                      childCount: controller.historyItems.length + (controller.isFetchingMoreHistory.value ? 1 : 0),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
