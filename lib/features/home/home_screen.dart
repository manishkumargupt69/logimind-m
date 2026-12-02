import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/menu/models/menu_response.dart';
import 'package:transportation/features/home/views/home_dashboard_content.dart';
import 'package:transportation/features/home/views/home_menu_content.dart';

class PushNotifCountController extends GetxController {
  final ApiService _api = Get.find<ApiService>();
  final unread = 0.obs;
  final total = 0.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCount();
  }

  Future<void> fetchCount() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final res = await _api.postJson(Endpoints.countPushNotification(), {});
      if (res is Map && res['status'] == 'success') {
        final data = res['data'];
        if (data is Map) {
          total.value = (data['total'] as num?)?.toInt() ?? 0;
          unread.value = (data['unread'] as num?)?.toInt() ?? 0;
        }
      }
    } catch (_) {
      // ignore
    } finally {
      isLoading.value = false;
    }
  }
}

class HomeScreenController extends GetxController {
  final expandedCategories = <String>{}.obs;
  final activeParentItem = Rxn<MenuComponent>();
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Manual toggle condition:
  /// - `true`: Shows the new Logistics Dashboard (default)
  /// - `false`: Shows the original Menu items screen
  static const bool showDashboard = true;

  @override
  Widget build(BuildContext context) {
    if (showDashboard) {
      return const HomeDashboardContent();
    } else {
      return const HomeMenuContent();
    }
  }
}

// UI Builder for the Main Action (kept for backward compatibility)
Widget buildPrimaryButton(
  BuildContext context,
  String label,
  IconData icon,
  Color color,
  VoidCallback onPressed,
) {
  return Container(
    decoration: BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 20),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(icon, size: 26),
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
  );
}
