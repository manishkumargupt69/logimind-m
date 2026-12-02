import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/job_sheet_models.dart';
import '../repositories/job_sheet_repository.dart';

class JobSheetController extends GetxController with PaginationMixin<JobSheetRecord> {
  final JobSheetRepository _repository = Get.isRegistered<JobSheetRepository>()
      ? Get.find<JobSheetRepository>()
      : Get.put(JobSheetRepository());
  final RxString selectedJobSheetId = ''.obs;
  final RxString searchQuery = ''.obs;
  final FocusNode searchFocusNode = FocusNode();
  final RxBool isSearchVisible = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<JobSheetRecord> get jobSheets => items;

  // Sorting configurations
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList(); 
  }

  // Reset filtering
  void resetFilters() {
    activeFilters.clear();
    refreshList();
  }

  // Local fallback search filter
  List<JobSheetRecord> get filteredJobSheets {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return jobSheets;
    return jobSheets.where((item) {
      final jsNum = item.jobSheetNumber.toLowerCase();
      final vehNum = item.vehicleNumber?.toLowerCase() ?? '';
      return jsNum.contains(query) || vehNum.contains(query);
    }).toList();
  }

  // Apply sorting
  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
  }

  // Reset sorting
  void resetSorting() {
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    refreshList();
  }

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
    refreshList();

    // Debounce the search query to avoid spamming the API on every keypress
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  /// Backward-compatible bridge for existing callers of fetch()
  Future<void> fetch({required bool reset}) async {
    if (reset) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  @override
  Future<PaginationResult<JobSheetRecord>> fetchPage({
    required int page,
    required int limit,
  }) async {
    try {
      return await _repository.searchJobSheets(
        page: page,
        limit: limit,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        searchQuery: searchQuery.value,
        activeFilters: activeFilters,
      );
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      if (items.isEmpty) {
        showCommonDialog(title: 'Error', message: msg, isError: true);
      }
      rethrow;
    }
  }

  // Fetch detailed Job Sheet information (with materials)
  Future<Map<String, dynamic>?> fetchJobSheetDetails(String id) async {
    return _repository.fetchJobSheetDetails(id);
  }

  // Hit the operational close API using a PUT request with proper branch header mapping
  Future<bool> closeJobSheetOperationally(
      String id,
      List<Map<String, dynamic>> materials, {
        String? branchId,
      }) async {
    try {
      final responseData = await _repository.closeJobSheetOperationally(
        id,
        materials,
        branchId: branchId,
      );

      final status = responseData['status']?.toString().toLowerCase();
      final message = responseData['message']?.toString() ?? responseData['error']?.toString() ?? '';

      if (status == 'success') {
        Get.snackbar(
          'Success',
          message.isNotEmpty ? message : 'Job Sheet closed operationally.',
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        selectedJobSheetId.value = ''; // Deselect item
        refreshList();
        return true;
      } else {
        Get.snackbar(
          'Error',
          message.isNotEmpty ? message : 'Failed to close Job Sheet.',
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      debugPrint('API Exception: $e');
      Get.snackbar(
        'Request Exception',
        e.toString(),
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
      );
    }
    return false;
  }

  Future<bool> cancelJobSheet(
    String id,
    String remarks, {
    String? branchId,
  }) async {
    try {
      final responseData = await _repository.cancelJobSheet(
        id,
        remarks,
        branchId: branchId,
      );

      final status = responseData['status']?.toString().toLowerCase();
      final message = responseData['message']?.toString() ?? responseData['error']?.toString() ?? '';

      if (status == 'success') {
        Get.snackbar(
          'Success',
          message.isNotEmpty ? message : 'Job Sheet cancelled successfully.',
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        selectedJobSheetId.value = ''; // Deselect item
        refreshList();
        return true;
      } else {
        Get.snackbar(
          'Error',
          message.isNotEmpty ? message : 'Failed to cancel Job Sheet.',
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      debugPrint('API Exception: $e');
      Get.snackbar(
        'Request Exception',
        e.toString(),
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
      );
    }
    return false;
  }

  @override
  void onClose() {
    searchFocusNode.dispose();
    super.onClose();
  }
}