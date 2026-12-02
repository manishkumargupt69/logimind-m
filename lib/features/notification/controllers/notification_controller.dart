import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/push_notification_item.dart';

class NotificationController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final isLoading = false.obs;
  final items = <PushNotificationItem>[].obs;
  final error = RxnString();

  final total = 0.obs;
  final unread = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    await Future.wait([fetchCount(), fetchNotifications()]);
  }

  Future<void> fetchCount() async {
    try {
      final res = await _api.postJson(Endpoints.countPushNotification(), {});
      if (res is Map && res['status'] == 'success') {
        final data = res['data'];
        if (data is Map) {
          total.value = (data['total'] as num?)?.toInt() ?? 0;
          unread.value = (data['unread'] as num?)?.toInt() ?? 0;
        }
      }
    } catch (_) {}
  }

  Future<void> fetchNotifications() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      error.value = null;
      final res = await _api.postJson(Endpoints.searchPushNotification(), {});

      if (res is Map && res['status'] == 'success') {
        final data = res['data'];
        final list = (data is Map ? data['data'] : null);
        if (list is List) {
          final mapped = list
              .whereType<Map>()
              .map((e) => PushNotificationItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .where((e) => e.id.trim().isNotEmpty)
              .toList();
          items.assignAll(mapped);
          final localTotal = mapped.length;
          final localUnread = mapped.where((e) => e.read == false).length;
          if (total.value == 0 && localTotal > 0) total.value = localTotal;
          if (unread.value == 0 && localUnread > 0) unread.value = localUnread;
          return;
        }
      }
      items.clear();
      error.value = 'Unable to load notifications';
    } catch (e) {
      items.clear();
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // ── Selection mode ──────────────────────────────────────────────────
  final selectedIds = <String>[].obs;
  final isSelectionMode = false.obs;

  void enterSelectionMode(String id) {
    if (!selectedIds.contains(id)) selectedIds.add(id);
    isSelectionMode.value = true;
  }

  void toggleSelection(String id) {
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
      if (selectedIds.isEmpty) isSelectionMode.value = false;
    } else {
      selectedIds.add(id);
    }
  }

  void selectAll() {
    selectedIds.assignAll(items.map((e) => e.id));
  }

  void clearSelection() {
    selectedIds.clear();
    isSelectionMode.value = false;
  }

  Future<void> markSelectedRead() async {
    final ids = List<String>.from(selectedIds);
    clearSelection();
    await markReadRemote(ids);
  }

  Future<void> markAllRead() async {
    final unreadIds =
        items.where((e) => !e.read).map((e) => e.id).toList();
    if (unreadIds.isEmpty) {
      Get.snackbar('Info', 'All notifications are already read',
          snackPosition: SnackPosition.TOP);
      return;
    }
    await markReadRemote(unreadIds);
  }

  // ── Single read ─────────────────────────────────────────────────────
  void markRead(String id) {
    markReadRemote([id]);
  }

  Future<void> markReadRemote(List<String> ids) async {
    final clean = ids.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (clean.isEmpty) return;

    final changed = <int, PushNotificationItem>{};
    for (final id in clean) {
      final idx = items.indexWhere((e) => e.id == id);
      if (idx < 0) continue;
      final current = items[idx];
      if (current.read) continue;
      changed[idx] = current;
      items[idx] = current.copyWith(read: true);
      if (unread.value > 0) unread.value -= 1;
    }
    if (changed.isEmpty) return;

    try {
      final res = await _api.putJson(
        Endpoints.markReadPushNotification(),
        {"ids": clean},
      );
      if (res is Map && res['status'] == 'success') {
        await fetchCount();
        return;
      }

      for (final entry in changed.entries) {
        if (entry.key >= 0 && entry.key < items.length) {
          items[entry.key] = entry.value;
        }
      }
      unread.value += changed.length;
      final msg = (res is Map ? res['message'] : null)?.toString().trim();
      if (msg != null && msg.isNotEmpty) {
        Get.snackbar('Error', msg, snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      for (final entry in changed.entries) {
        if (entry.key >= 0 && entry.key < items.length) {
          items[entry.key] = entry.value;
        }
      }
      unread.value += changed.length;
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.TOP);
    }
  }

  void removeById(String id) {
    final idx = items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final wasUnread = items[idx].read == false;
    items.removeAt(idx);
    if (wasUnread && unread.value > 0) unread.value -= 1;
    if (total.value > 0) total.value -= 1;
  }
}
