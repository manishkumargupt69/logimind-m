// dispatch_stn_controller.dart
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/repository/dispatch_stn_repository.dart';

class DispatchStnController extends GetxController with PaginationMixin<StnItem> {
  final DispatchStnRepository _repository;

  DispatchStnController({DispatchStnRepository? repository})
      : _repository = repository ?? DispatchStnRepository();

  final RxBool isLoadingDetails = false.obs;
  final Rxn<StnItem> selectedItemDetails = Rxn<StnItem>();

  final RxString query = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();

    debounce(
      query,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  void onSearch(String val) {
    query.value = val;
    refreshList();
  }

  void clearSearch() {
    query.value = '';
    refreshList();
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
  }

  @override
  Future<PaginationResult<StnItem>> fetchPage({
    required int page,
    required int limit,
  }) async {
    try {
      final filters = <String, dynamic>{
        ...activeFilters,
      };

      if (query.value.trim().isNotEmpty) {
        filters['stnNo'] = {'contains': query.value.trim()};
      }

      final result = await _repository.fetchDispatchStnPage(
        page: page,
        limit: limit,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        filters: filters,
      );

      return PaginationResult(
        items: result.items,
        totalPages: result.totalPages,
        totalRecords: result.totalRecords,
      );
    } catch (e) {
      debugPrint('[DispatchStnController] fetchPage error: $e');
      rethrow;
    }
  }

  Future<void> fetchDetails(String id) async {
    isLoadingDetails.value = true;
    selectedItemDetails.value = null;
    try {
      final details = await _repository.fetchDetails(id);
      if (details != null) {
        selectedItemDetails.value = details;
      }
    } catch (e) {
      debugPrint('Error fetching STN details: $e');
    } finally {
      isLoadingDetails.value = false;
    }
  }
}
