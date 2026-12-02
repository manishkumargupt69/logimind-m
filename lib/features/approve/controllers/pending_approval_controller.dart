import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/approval_model.dart';
import '../models/details_model.dart';
import '../repositories/approval_repository.dart';

class PendingApprovalController extends GetxController with PaginationMixin<ApprovalModel> {
  final ApprovalRepository _repository = Get.find<ApprovalRepository>();

  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Material Flow state
  final RxList<MaterialRequirement> materialRequirements = <MaterialRequirement>[].obs;
  final RxBool isLoadingMaterials = false.obs;
  final RxString loadedDocumentId = ''.obs;

  // Single Item Detail state
  final Rxn<ApprovalModel> selectedApprovalDetails = Rxn<ApprovalModel>();
  final RxBool isLoadingDetails = false.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  void clearMaterials() {
    materialRequirements.clear();
    loadedDocumentId.value = '';
    isLoadingMaterials.value = false;
  }

  @override
  Future<PaginationResult<ApprovalModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchApprovals(
      page: page,
      limit: limit,
      isPending: true,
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

  Future<void> fetchJobSheetMaterials(String jobSheetId) async {
    if (jobSheetId.isEmpty || jobSheetId == 'null') return;
    if (isLoadingMaterials.value && loadedDocumentId.value == jobSheetId) return;

    isLoadingMaterials.value = true;
    materialRequirements.clear();
    loadedDocumentId.value = jobSheetId;
    try {
      final items = await _repository.fetchJobSheetMaterials(jobSheetId);
      materialRequirements.assignAll(items);
    } catch (e) {
      debugPrint('Error fetching job sheet materials: $e');
    } finally {
      isLoadingMaterials.value = false;
    }
  }

  Future<void> fetchMaterialRequestDetails(String mrId) async {
    if (mrId.isEmpty || mrId == 'null') return;
    if (isLoadingMaterials.value && loadedDocumentId.value == mrId) return;

    isLoadingMaterials.value = true;
    materialRequirements.clear();
    loadedDocumentId.value = mrId;
    try {
      final items = await _repository.fetchMaterialRequestDetails(mrId);
      materialRequirements.assignAll(items);
    } catch (e) {
      debugPrint('Error fetching MR details: $e');
    } finally {
      isLoadingMaterials.value = false;
    }
  }

  Future<void> fetchApprovalDetails(String id) async {
    isLoadingDetails.value = true;
    selectedApprovalDetails.value = null;
    try {
      final details = await _repository.fetchApprovalDetails(id, isWorkflowLog: false);
      selectedApprovalDetails.value = details;
    } catch (e) {
      debugPrint('Error fetching approval details: $e');
    } finally {
      isLoadingDetails.value = false;
    }
  }

  Future<bool> processApproval({
    required String id,
    required String status,
    required String remarks,
    double? approvedAmount,
    List<Map<String, dynamic>>? materialApprovals,
    VoidCallback? onSuccess,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final result = await _repository.processApproval(
        id: id,
        status: status,
        remarks: remarks,
        approvedAmount: approvedAmount,
        materialApprovals: materialApprovals,
      );

      if (Get.isDialogOpen ?? false) Get.back();

      if (result.isSuccess) {
        clearMaterials();
        showCommonDialog(
          title: 'Success',
          message: result.message,
          isError: false,
          onConfirm: () {
            onSuccess?.call();
          },
        );
        refreshList();
        return true;
      } else {
        showCommonDialog(
          title: 'Error',
          message: result.message,
          isError: true,
        );
        return false;
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      showCommonDialog(
        title: 'Error',
        message: e.toString(),
        isError: true,
      );
      return false;
    }
  }
}
