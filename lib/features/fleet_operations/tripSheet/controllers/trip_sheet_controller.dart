import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../models/trip_sheet_model.dart';
import '../repositories/trip_sheet_repository.dart';

class TripSheetController extends GetxController with PaginationMixin<TripSheetModel> {
  final TripSheetRepository _repository = Get.find<TripSheetRepository>();

  // List Data
  RxList<TripSheetModel> get tripSheetList => items;

  // Search & Filter Data
  final RxString searchQuery = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Form Selections
  var selectedVehicleId = ''.obs;
  var selectedDriverId = ''.obs;
  var selectedBranchId = ''.obs;
  var selectedVehicleData = Rxn<Map<String, dynamic>>();
  var selectedDriverData = Rxn<Map<String, dynamic>>();
  var selectedBranchData = Rxn<Map<String, dynamic>>();
  var fromDate = Rxn<DateTime>();
  var toDate = Rxn<DateTime>();

  final RxBool isSubmitting = false.obs;

  // Date Text Controllers
  final fromDateController = TextEditingController();
  final toDateController = TextEditingController();

  // Edit Mode
  var isEditMode = false.obs;
  String? editingId;
  var selectedTripSheet = Rxn<TripSheetModel>();

  var sortBy = "createdAt".obs;
  var sortOrder = "desc".obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
    refreshList();
  }

  @override
  void onClose() {
    fromDateController.dispose();
    toDateController.dispose();
    super.onClose();
  }

  void applyFilterSort({
    required Map<String, dynamic> filters,
    required String newSortBy,
    required String newSortOrder,
  }) {
    activeFilters.assignAll(filters);
    sortBy.value = newSortBy;
    sortOrder.value = newSortOrder;
    refreshList();
  }

  void resetFilters() {
    activeFilters.clear();
    sortBy.value = "createdAt";
    sortOrder.value = "desc";
    refreshList();
  }

  @override
  Future<PaginationResult<TripSheetModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchTripSheets(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      searchQuery: searchQuery.value,
      activeFilters: activeFilters,
    );
  }

  void setFromDate(DateTime date) {
    fromDate.value = date;
    fromDateController.text = DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  void setToDate(DateTime date) {
    toDate.value = date;
    toDateController.text = DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  void clearToDate() {
    toDate.value = null;
    toDateController.clear();
  }

  Future<void> saveTripSheet() async {
    if (selectedVehicleId.value.isEmpty) {
      showCommonDialog(
        title: "Validation Error",
        message: "Please select Vehicle",
        isError: true,
      );
      return;
    }

    if (selectedDriverId.value.isEmpty) {
      showCommonDialog(
        title: "Validation Error",
        message: "Please select Driver",
        isError: true,
      );
      return;
    }

    if (fromDate.value == null) {
      showCommonDialog(
        title: "Validation Error",
        message: "Please select From Date",
        isError: true,
      );
      return;
    }

    if (toDate.value != null && fromDate.value != null && toDate.value!.isBefore(fromDate.value!)) {
      showCommonDialog(
        title: "Validation Error",
        message: "To Date cannot be before From Date",
        isError: true,
      );
      return;
    }

    if (selectedBranchId.value.isEmpty) {
      showCommonDialog(
        title: "Validation Error",
        message: "Please select Location",
        isError: true,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final body = {
        "vehicleId": selectedVehicleId.value,
        "driverId": selectedDriverId.value,
        "branchId": selectedBranchId.value,
        "fromDate": fromDate.value?.toUtc().toIso8601String(),
        "toDate": toDate.value?.toUtc().toIso8601String(),
      };

      final response = await _repository.saveTripSheet(
        body: body,
        isEdit: isEditMode.value,
        editingId: editingId,
      );

      if (response != null && response['status'] == 'success') {
        Get.back();
        refreshList();
        SnackbarHelper.showSuccess(
          isEditMode.value ? "Trip Sheet updated successfully" : "Trip Sheet created successfully",
          title: "Success",
        );
        resetForm();
      } else {
        showCommonDialog(
          title: "Error",
          message: response?['message'] ?? "Failed to save Trip Sheet",
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: "Error",
        message: "Something went wrong: $e",
        isError: true,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void _populateFormFields(TripSheetModel data) {
    selectedTripSheet.value = data;
    selectedVehicleId.value = data.vehicleId ?? data.vehicle?.id ?? '';
    selectedDriverId.value = data.driverId ?? data.driver?.id ?? '';
    selectedBranchId.value = data.branchId ?? data.branch?.id ?? '';
    selectedVehicleData.value = data.vehicle?.toJson();
    selectedDriverData.value = data.driver?.toJson();
    selectedBranchData.value = data.branch?.toJson();

    if (data.fromDate != null) {
      try {
        final parsed = DateTime.parse(data.fromDate!).toLocal();
        fromDate.value = parsed;
        fromDateController.text = DateFormat('dd/MM/yyyy HH:mm').format(parsed);
      } catch (e) {
        debugPrint("Error parsing date: $e");
      }
    }

    if (data.toDate != null) {
      try {
        final parsed = DateTime.parse(data.toDate!).toLocal();
        toDate.value = parsed;
        toDateController.text = DateFormat('dd/MM/yyyy HH:mm').format(parsed);
      } catch (e) {
        debugPrint("Error parsing date: $e");
      }
    }
  }

  // --- Edit Flow ---
  void setEditData(TripSheetModel data) {
    resetForm();
    isEditMode.value = true;
    editingId = data.id;
    _populateFormFields(data);
    Get.toNamed(AppRoutes.tripSheetForm, arguments: {"type": "TRIPSHEET_EDIT"});
  }

  void resetForm() {
    selectedVehicleId.value = '';
    selectedDriverId.value = '';
    selectedBranchId.value = '';
    selectedVehicleData.value = null;
    selectedDriverData.value = null;
    selectedBranchData.value = null;
    fromDate.value = null;
    toDate.value = null;
    fromDateController.clear();
    toDateController.clear();
    isEditMode.value = false;
    editingId = null;
    selectedTripSheet.value = null;
  }
}
