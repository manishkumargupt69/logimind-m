import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../models/material_request_model.dart';
import '../repositories/material_request_repository.dart';

class MaterialRequestController extends GetxController with PaginationMixin<MaterialRequestModel> {
  final MaterialRequestRepository _repository = Get.isRegistered<MaterialRequestRepository>()
      ? Get.find<MaterialRequestRepository>()
      : Get.put(MaterialRequestRepository());

  // Form State
  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;
  final RxString selectedStoreId = ''.obs;
  final RxString selectedStoreName = ''.obs;
  final RxString selectedRequestType = ''.obs;
  final RxString selectedEmployeeId = ''.obs;
  final RxString selectedEmployeeName = ''.obs;
  final RxString selectedVehicleId = ''.obs;
  final RxString selectedVehicleNumber = ''.obs;
  final RxString selectedOrmId = ''.obs;
  final RxString selectedOrmNumber = ''.obs;
  final Rxn<DateTime> mrDate = Rxn<DateTime>(DateTime.now());
  final RxString formRemarks = ''.obs;
  final RxList<Map<String, dynamic>> materialRequestDetails = <Map<String, dynamic>>[].obs;
  final RxBool isSavingForm = false.obs;

  // Details View State
  final RxBool isDetailsLoading = false.obs;
  final RxMap<String, dynamic> mrDetailsData = <String, dynamic>{}.obs;
  final RxnString detailsErrorMsg = RxnString();

  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  RxList<MaterialRequestModel> get materialRequests => items;

  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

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

  Future<void> initForm() async {
    selectedLocationId.value = '';
    selectedLocationName.value = '';
    selectedStoreId.value = '';
    selectedStoreName.value = '';
    selectedRequestType.value = '';
    selectedEmployeeId.value = '';
    selectedEmployeeName.value = '';
    selectedVehicleId.value = '';
    selectedVehicleNumber.value = '';
    selectedOrmId.value = '';
    selectedOrmNumber.value = '';
    mrDate.value = DateTime.now();
    formRemarks.value = '';
    materialRequestDetails.clear();

    try {
      final bId = await StorageHelper.getSelectedBranchId();
      final bName = await StorageHelper.getSelectedBranch();
      if (bId != null) {
        selectedLocationId.value = bId;
        selectedLocationName.value = bName ?? bId;
      }
    } catch (_) {}
  }

  Future<void> loadDetailsForEdit(String id) async {
    isSavingForm.value = true;
    try {
      final data = await _repository.fetchMaterialRequestDetails(id);
      if (data != null) {
        selectedLocationId.value = data['branchId']?.toString() ?? '';
        final bName = data['branch']?['branchName']?.toString() ?? '';
        final bCode = data['branch']?['nameCode']?.toString() ?? '';
        selectedLocationName.value = bName.isNotEmpty ? bName : (bCode.isNotEmpty ? bCode : selectedLocationId.value);

        selectedStoreId.value = data['storeId']?.toString() ?? '';
        selectedStoreName.value = data['store']?['storeName']?.toString() ?? '';

        selectedRequestType.value = data['requestType']?.toString().toUpperCase() ?? '';

        selectedEmployeeId.value = data['employeeId']?.toString() ?? '';
        selectedEmployeeName.value = data['employee']?['fullName']?.toString() ?? '';

        selectedVehicleId.value = data['vehicleId']?.toString() ?? '';
        selectedVehicleNumber.value = data['vehicle']?['vehicleNumber']?.toString() ?? '';

        selectedOrmId.value = data['ormId']?.toString() ?? '';
        selectedOrmNumber.value = data['orm']?['ormNumber']?.toString() ?? '';

        if (data['mrDate'] != null) {
          mrDate.value = DateTime.parse(data['mrDate'].toString());
        }

        formRemarks.value = data['remarks']?.toString() ?? '';

        final details = data['materialRequestDetails'] as List? ?? [];
        materialRequestDetails.assignAll(details.map((item) => {
          "id": item["id"],
          "itemGroupId": item["itemGroupId"],
          "itemSubGroupId": item["itemSubGroupId"],
          "itemId": item["itemId"],
          "itemName": item["itemName"],
          "itemDescription": item["itemDescription"],
          "uom": item["uom"],
          "requestedQty": item["requestedQty"],
          "stockStatusId": item["stockStatusId"],
          "inventoryStatusId": item["inventoryStatusId"],
          "needDate": item["needDate"],
          "remarks": item["remarks"],
          "itemGroupNameCode": item["itemGroup"]?["nameCode"],
          "itemSubGroupNameCode": item["itemSubGroup"]?["nameCode"],
          "stockStatusLabel": item["stockStatus"]?["nameCode"],
          "inventoryStatusLabel": item["inventoryStatus"]?["nameCode"],
        }).toList());
      }
    } catch (e) {
      debugPrint('Error loading details for edit: $e');
    } finally {
      isSavingForm.value = false;
    }
  }

  Future<void> fetchDetails(String mrId) async {
    isDetailsLoading.value = true;
    detailsErrorMsg.value = null;
    mrDetailsData.clear();

    try {
      final data = await _repository.fetchMaterialRequestDetails(mrId);
      if (data != null) {
        mrDetailsData.value = data;
      } else {
        detailsErrorMsg.value = 'Failed to load details data.';
      }
    } catch (e) {
      detailsErrorMsg.value = e.toString();
    } finally {
      isDetailsLoading.value = false;
    }
  }

  Future<bool> saveOrSubmitMR({required bool isFinal, String? editId}) async {
    if (selectedLocationId.value.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'Location is required.', isError: true);
      return false;
    }
    if (selectedStoreId.value.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'Store is required.', isError: true);
      return false;
    }
    if (selectedRequestType.value.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'Request Type is required.', isError: true);
      return false;
    }
    if (selectedRequestType.value == 'EMPLOYEE' && selectedEmployeeId.value.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'Employee selection is required.', isError: true);
      return false;
    }
    if (selectedRequestType.value == 'VEHICLE' && selectedVehicleId.value.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'Vehicle selection is required.', isError: true);
      return false;
    }
    if (selectedRequestType.value == 'ORM' && selectedOrmId.value.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'ORM selection is required.', isError: true);
      return false;
    }
    if (materialRequestDetails.isEmpty) {
      showCommonDialog(title: 'Validation Error', message: 'Please add at least one material detail item.', isError: true);
      return false;
    }

    isSavingForm.value = true;
    try {
      final payload = <String, dynamic>{
        "mrDate": mrDate.value?.toUtc().toIso8601String(),
        "requestType": selectedRequestType.value.toLowerCase(),
        "branchId": selectedLocationId.value,
        "storeId": selectedStoreId.value,
        "vehicleId": selectedRequestType.value == 'VEHICLE' ? selectedVehicleId.value : null,
        "employeeId": selectedRequestType.value == 'EMPLOYEE' ? selectedEmployeeId.value : null,
        "ormId": selectedRequestType.value == 'ORM' ? selectedOrmId.value : null,
        "remarks": formRemarks.value,
        "submit": isFinal,
        "materialRequestDetails": materialRequestDetails.map((item) {
          // Normalize needDate to ISO format
          String? formattedNeedDate;
          if (item["needDate"] != null) {
            try {
              formattedNeedDate = DateTime.parse(item["needDate"].toString()).toUtc().toIso8601String();
            } catch (_) {
              formattedNeedDate = item["needDate"].toString();
            }
          }

          return {
            if (item["id"] != null) "id": item["id"],
            "itemGroupId": item["itemGroupId"],
            "itemSubGroupId": item["itemSubGroupId"],
            "itemId": item["itemId"],
            "itemName": item["itemName"],
            "itemDescription": item["itemDescription"],
            "uom": item["uom"],
            "requestedQty": item["requestedQty"],
            "stockStatusId": item["stockStatusId"],
            "inventoryStatusId": item["inventoryStatusId"],
            "needDate": formattedNeedDate,
            "remarks": item["remarks"]
          };
        }).toList()
      };

      final response = await _repository.saveOrSubmitMR(payload: payload, editId: editId);

      if (response != null && response['status'] == 'success') {
        Get.back();
        refreshList();
        final successMsg = response['message']?.toString() ?? (isFinal ? 'Material Request submitted successfully.' : 'Material Request saved successfully.');
        SnackbarHelper.clearAll();
        SnackbarHelper.showSuccess(successMsg);
        return true;
      } else {
        final msg = response?['message'] ?? 'Failed to save material request';
        showCommonDialog(title: 'Error', message: msg, isError: true);
        return false;
      }
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
      return false;
    } finally {
      isSavingForm.value = false;
    }
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  void resetFilters() {
    activeFilters.clear();
    refreshList();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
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
  Future<PaginationResult<MaterialRequestModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchMaterialRequests(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      searchQuery: searchQuery.value,
      activeFilters: activeFilters,
    );
  }
}
