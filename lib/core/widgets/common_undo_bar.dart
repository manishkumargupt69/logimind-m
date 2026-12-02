import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A reusable floating undo popup bar styled as a dark pill with an action button.
/// Use this across the application whenever an action can be undone.
class CommonUndoBar {
  CommonUndoBar._();

  static void show({
    required String message,
    required VoidCallback onUndo,
    Duration duration = const Duration(seconds: 4),
    String undoLabel = 'UNDO',
    IconData icon = Icons.check_circle,
    Color iconColor = const Color(0xFF10B981),
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.rawSnackbar(
      messageText: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      mainButton: TextButton(
        onPressed: () {
          if (Get.isSnackbarOpen) {
            Get.closeCurrentSnackbar();
          }
          onUndo();
        },
        child: Text(
          undoLabel,
          style: const TextStyle(
            color: Color(0xFFFBBF24),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
      duration: duration,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 10,
      backgroundColor: const Color(0xFF1E293B),
      boxShadows: const [
        BoxShadow(
          color: Colors.black26,
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    );
  }
}
