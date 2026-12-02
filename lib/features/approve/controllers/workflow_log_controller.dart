import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import '../models/approval_model.dart';
import '../repositories/approval_repository.dart';

class WorkflowLogController extends GetxController with PaginationMixin<ApprovalModel> {
  final ApprovalRepository _repository = Get.find<ApprovalRepository>();

  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  final Rxn<ApprovalModel> selectedApprovalDetails = Rxn<ApprovalModel>();
  final RxBool isLoadingDetails = false.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  @override
  Future<PaginationResult<ApprovalModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchApprovals(
      page: page,
      limit: limit,
      isPending: false, // History flow!
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
    );
  }

  void onSearch(String value) {
    searchQuery.value = value;
    refreshList();
  }

  void clearSearch() {
    searchQuery.value = '';
    refreshList();
  }

  void applySorting(String sortField, String order) {
    sortBy.value = sortField;
    sortOrder.value = order;
    refreshList();
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  void clearFilters() {
    activeFilters.clear();
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    searchQuery.value = '';
    refreshList();
  }

  Future<void> fetchApprovalDetails(String id) async {
    isLoadingDetails.value = true;
    selectedApprovalDetails.value = null;
    try {
      final details = await _repository.fetchApprovalDetails(id, isWorkflowLog: true);
      selectedApprovalDetails.value = details;
    } catch (e) {
      debugPrint('Error fetching workflow log details: $e');
    } finally {
      isLoadingDetails.value = false;
    }
  }
}
