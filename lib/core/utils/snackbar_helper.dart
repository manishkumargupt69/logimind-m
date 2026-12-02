import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SnackbarHelper {
  // 🟢 Success Notification (Soft Green)
  static void showSuccess(
    String message, {
    String title = 'Success',
    Duration? duration,
  }) {
    clearAll();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFE8F5E9),
      colorText: const Color(0xFF2E7D32),
      icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 12,
      duration: duration ?? const Duration(seconds: 2),
      borderWidth: 1.0,
      borderColor: const Color(0xFFC8E6C9),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      barBlur: 0.0, // Disables the glassmorphism blur overlay
    );
  }

  // 🔴 Error Notification (Soft Red)
  static void showError(
    String message, {
    String title = 'Error',
    Duration? duration,
  }) {
    clearAll();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFFFEBEE),
      colorText: const Color(0xFFC62828),
      icon: const Icon(Icons.error_outline, color: Color(0xFFC62828)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 12,
      duration: duration ?? const Duration(seconds: 4),
      borderWidth: 1.0,
      borderColor: const Color(0xFFFFCDD2),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      barBlur: 0.0,
    );
  }

  // 🟡 Warning Notification (Soft Amber)
  static void showWarning(
    String message, {
    String title = 'Warning',
    Duration? duration,
  }) {
    clearAll();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFFFF8E1),
      colorText: const Color(0xFFF57F17),
      icon: const Icon(Icons.warning_amber_outlined, color: Color(0xFFF57F17)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 12,
      duration: duration ?? const Duration(seconds: 3),
      borderWidth: 1.0,
      borderColor: const Color(0xFFFFECB3),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      barBlur: 0.0,
    );
  }

  // 🔵 Info Notification (Soft Blue)
  static void showInfo(
    String message, {
    String title = 'Info',
    Duration? duration,
  }) {
    clearAll();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFE3F2FD),
      colorText: const Color(0xFF1565C0),
      icon: const Icon(Icons.info_outline, color: Color(0xFF1565C0)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 12,
      duration: duration ?? const Duration(seconds: 2),
      borderWidth: 1.0,
      borderColor: const Color(0xFFBBDEFB),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      barBlur: 0.0,
    );
  }

  // ⚫ Interactive Bottom Undo Bar
  static void showUndo({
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

  static void clearAll() {
    Get.closeAllSnackbars();
  }
}