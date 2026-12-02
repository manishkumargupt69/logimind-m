import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/models/job_sheet_models.dart';

class TyreJobSheetController extends GetxController with PaginationMixin<JobSheetRecord> {
  final ApiService _apiService = Get.find<ApiService>();

  // State selection and search
  final RxString selectedJobSheetId = ''.obs;
  final RxString searchQuery = ''.obs;
  final FocusNode searchFocusNode = FocusNode();
  final RxBool isSearchVisible = false.obs;

  // Filters & Sorting
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<JobSheetRecord> get tyreJobSheets => items;

  // Local fallback search filter for instant reactivity
  List<JobSheetRecord> get filteredTyreJobSheets {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return tyreJobSheets;
    return tyreJobSheets.where((item) {
      final jsNum = item.jobSheetNumber.toLowerCase();
      final vehNum = item.vehicleNumber?.toLowerCase() ?? '';
      final driver = item.driverName?.toLowerCase() ?? '';
      final loc = item.locationName?.toLowerCase() ?? '';
      return jsNum.contains(query) ||
          vehNum.contains(query) ||
          driver.contains(query) ||
          loc.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    limit.value = 20;
    refreshList();

    // Debounce search query to reload from backend when user stops typing
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  @override
  void onClose() {
    searchFocusNode.dispose();
    super.onClose();
  }

  // Apply dynamic filters
  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  // Reset filtering
  void resetFilters() {
    activeFilters.clear();
    refreshList();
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

  // Backward-compatible bridge for existing callers of fetchTyreJobSheets()
  Future<void> fetchTyreJobSheets({required bool reset}) async {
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
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy.value,
      'sortOrder': sortOrder.value,
      'search': searchQuery.value.isNotEmpty ? {'name': searchQuery.value} : '',
      'filters': activeFilters.isNotEmpty ? activeFilters : <String, dynamic>{},
      'include': {
        'location': {
          'select': {
            'id': true,
            'locationName': true,
            'nameCode': true,
          },
        },
        'tyreSupervisor': {
          'select': {
            'id': true,
            'name': true,
            'nameCode': true,
          },
        },
      },
    };

    final response = await _apiService.postJson(
      Endpoints.searchTyreJobSheet(),
      body,
    );

    final parsed = JobSheetSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'Failed to load Tyre Job Sheets';
      if (items.isEmpty) {
        showCommonDialog(title: 'Error', message: msg, isError: true);
      }
      throw Exception(msg);
    }

    final data = parsed.data;
    return PaginationResult(
      items: data?.data ?? [],
      totalPages: data?.totalPages ?? 1,
      totalRecords: data?.totalRecords ?? 0,
    );
  }
}
