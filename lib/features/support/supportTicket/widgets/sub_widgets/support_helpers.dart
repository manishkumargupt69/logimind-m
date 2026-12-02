import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';

class SupportHelpers {
  /// Returns a relative 'time ago' string (e.g., '2 days ago', 'just now')
  static String getTimeAgo(String dateStr) {
    if (dateStr == 'N/A' || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 365) {
        return '${(difference.inDays / 365).floor()} ${"years_ago".tr}';
      } else if (difference.inDays > 30) {
        return '${(difference.inDays / 30).floor()} ${"months_ago".tr}';
      } else if (difference.inDays > 0) {
        return '${difference.inDays} ${"days_ago".tr}';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} ${"hours_ago".tr}';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} ${"minutes_ago".tr}';
      } else {
        return "just_now".tr;
      }
    } catch (_) {
      return dateStr;
    }
  }

  /// Formats raw date strings into standard 'd MMM yyyy' format
  static String formatDate(String dateStr) {
    if (dateStr == 'N/A' || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  /// Returns the semantic theme color for the ticket status
  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'OPEN':
        return AppColors.info;
      case 'IN_PROGRESS':
        return AppColors.warning;
      case 'RESOLVED':
        return AppColors.success;
      case 'CLOSED':
        return AppColors.grey;
      default:
        return AppColors.accentOrange;
    }
  }

  /// Returns the semantic theme color for the ticket priority
  static Color getPriorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
      case 'CRITICAL':
        return AppColors.error;
      case 'MEDIUM':
        return AppColors.warning;
      case 'LOW':
        return AppColors.success;
      default:
        return AppColors.info;
    }
  }
}