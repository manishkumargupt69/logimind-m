import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/routes/app_routes.dart';
import 'package:transportation/features/operations/planning/tripPlanning/controllers/tripPlanningController.dart';
import '../models/empty_trip_model.dart';
import '../repositories/empty_trip_repository.dart';

class EmptyTripController extends GetxController with PaginationMixin<EmptyTripModel> {
  final EmptyTripRepository _repository = Get.isRegistered<EmptyTripRepository>()
      ? Get.find<EmptyTripRepository>()
      : Get.put(EmptyTripRepository());

  // List Data
  RxList<EmptyTripModel> get emptyTripList => items;
  var isDetailsLoading = false.obs;

  // Search & Filter Data
  final RxString searchQuery = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Form Data List
  var vehicleTypesList = <Map<String, dynamic>>[].obs;

  // Form Selections
  var selectedSource = ''.obs;
  var selectedDestination = ''.obs;
  var selectedRouteId = ''.obs;
  var selectedRouteName = ''.obs;
  final Rxn<Map<String, dynamic>> selectedRouteData = Rxn<Map<String, dynamic>>();
  var routeKm = Rxn<int>();
  var selectedTripSheetId = ''.obs;
  final Rxn<Map<String, dynamic>> selectedTripSheetData = Rxn<Map<String, dynamic>>();
  var selectedVehicleId = ''.obs;
  var vehicleTypeId = ''.obs;
  var vehicleTypeName = ''.obs;
  var selectedDriverId = ''.obs;
  var driverName = ''.obs;
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();

  // Text Controllers for auto-fill and date fields
  final routeKmController = TextEditingController();
  final driverController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();

  // Edit Mode
  var isEditMode = false.obs;
  String? editingId;
  var selectedTrip = Rxn<EmptyTripModel>();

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
    routeKmController.dispose();
    driverController.dispose();
    startDateController.dispose();
    endDateController.dispose();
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
  Future<PaginationResult<EmptyTripModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchEmptyTrips(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      searchQuery: searchQuery.value,
      activeFilters: activeFilters,
    );
  }

  Future<void> fetchFormData() async {
    isLoading.value = true;
    try {
      final res = await _repository.fetchFormData();
      vehicleTypesList.assignAll(res);
    } finally {
      isLoading.value = false;
    }
  }

  void onSourceSelected(String? source) {
    selectedSource.value = source ?? '';
    _resetRouteSelection();
  }

  void onDestinationSelected(String? destination) {
    selectedDestination.value = destination ?? '';
    _resetRouteSelection();
  }

  void _resetRouteSelection() {
    selectedRouteId.value = '';
    selectedRouteName.value = '';
    selectedRouteData.value = null;
    routeKm.value = null;
    routeKmController.clear();
  }

  void onRouteSelected(String? id) {
    selectedRouteId.value = id ?? '';
  }

  int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString());
  }

  void onRouteOptionSelected(Map<String, dynamic> route) {
    selectedRouteId.value = route['id']?.toString() ?? '';
    selectedRouteName.value = route['name']?.toString() ?? '';
    selectedRouteData.value = route;
    routeKm.value = _parseInt(route['routeKm'] ?? route['googleKm']);
    routeKmController.text = routeKm.value?.toString() ?? '';
  }

  void onTripSheetSelected(String? id) {
    selectedTripSheetId.value = id ?? '';
  }

  void onTripSheetOptionSelected(Map<String, dynamic> ts) {
    selectedTripSheetId.value = ts['id']?.toString() ?? '';
    selectedTripSheetData.value = ts;
    selectedVehicleId.value = (ts['vehicleId'] ?? ts['vehicle']?['id'])?.toString() ?? '';
    selectedDriverId.value = (ts['driverId'] ?? ts['driver']?['id'])?.toString() ?? '';
    driverName.value = ts['driver']?['nameCode'] ?? '';
    driverController.text = driverName.value;

    // Lookup Vehicle Type Info
    final vTypeId = ts['vehicle']?['vehicleTypeId']?.toString() ?? '';
    vehicleTypeId.value = vTypeId;

    final vt = vehicleTypesList.firstWhereOrNull((v) => v['id'].toString() == vTypeId);
    vehicleTypeName.value = vt?['vehicleType']?.toString() ?? '';
  }

  Future<void> saveEmptyTrip() async {
    if (selectedSource.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Source", isError: true);
      return;
    }
    if (selectedDestination.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Destination", isError: true);
      return;
    }
    if (selectedRouteId.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Route", isError: true);
      return;
    }
    if (selectedTripSheetId.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Vehicle", isError: true);
      return;
    }

    isLoading.value = true;
    try {
      String routeName = selectedRouteName.value;

      final body = {
        "vehicleTypeId": vehicleTypeId.value,
        "vehicleTypeName": vehicleTypeName.value,
        "source": selectedSource.value,
        "via": [],
        "destination": selectedDestination.value,
        "transportMode": "Road",
        "ownershipType": "Own",
        "loadStatus": "EMPTY",
        "tripSheetId": selectedTripSheetId.value,
        "vehicleId": selectedVehicleId.value,
        "driverId": selectedDriverId.value,
        "legBehavior": [],
        "startDate": startDate.value?.toUtc().toIso8601String(),
        "endDate": endDate.value?.toUtc().toIso8601String(),
        "routeName": routeName,
        "routeId": selectedRouteId.value,
        "routeKm": routeKm.value ?? 0,
      };

      final response = await _repository.saveEmptyTrip(
        body: body,
        isEdit: isEditMode.value,
        editingId: editingId,
      );

      if (response != null && response['status'] == 'success') {
        Get.back();
        refreshList();
        try {
          if (Get.isRegistered<TripPlanningController>()) {
            Get.find<TripPlanningController>().refreshList();
          }
        } catch (e) {
          debugPrint("Error refreshing planning list: $e");
        }
        SnackbarHelper.showSuccess(
          isEditMode.value ? "Trip updated successfully" : "Trip allocated successfully",
          title: "Success",
        );
        resetForm(forceClear: true);
      } else {
        showCommonDialog(title: "Error", message: response?['message'] ?? "Failed to save trip", isError: true);
      }
    } catch (e) {
      showCommonDialog(title: "Error", message: "Network Error: ${e.toString()}", isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelTrip(String id) async {
    isLoading.value = true;
    try {
      final response = await _repository.cancelTrip(id);
      if (response != null && response['status'] == 'success') {
        SnackbarHelper.showSuccess(
          response['message'] ?? "Trip cancelled successfully",
          title: "Success",
        );
        refreshList();
      } else {
        SnackbarHelper.showError(
          response?['message'] ?? "Failed to cancel trip",
          title: "Error",
        );
      }
    } catch (e) {
      SnackbarHelper.showError("Network Error: ${e.toString()}", title: "Error");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> releaseTrip(String id) async {
    isLoading.value = true;
    try {
      final response = await _repository.releaseTrip(id);

      if (response != null && response['status'] == 'success') {
        SnackbarHelper.showSuccess(
          response['message'] ?? "Trip released successfully",
          title: "Success",
        );
        refreshList();
      } else {
        SnackbarHelper.showError(
          response?['message'] ?? "Failed to release trip",
          title: "Error",
        );
      }
    } catch (e) {
      SnackbarHelper.showError("Network Error: ${e.toString()}", title: "Error");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setTripStartDate(String id, DateTime date, String remark) async {
    isLoading.value = true;
    try {
      final response = await _repository.setTripStartDate(id, date, remark);
      if (response != null && response['status'] == 'success') {
        SnackbarHelper.showSuccess(
          response['message'] ?? "Start date updated successfully",
          title: "Success",
        );
        refreshList();
      } else {
        SnackbarHelper.showError(
          response?['message'] ?? "Failed to set start date",
          title: "Error",
        );
      }
    } catch (e) {
      SnackbarHelper.showError("Network Error: ${e.toString()}", title: "Error");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setTripEndDate(String id, DateTime date, String remark) async {
    isLoading.value = true;
    try {
      final response = await _repository.setTripEndDate(id, date, remark);
      if (response != null && response['status'] == 'success') {
        SnackbarHelper.showSuccess(
          response['message'] ?? "End date updated successfully",
          title: "Success",
        );
        refreshList();
      } else {
        SnackbarHelper.showError(
          response?['message'] ?? "Failed to set end date",
          title: "Error",
        );
      }
    } catch (e) {
      SnackbarHelper.showError("Network Error: ${e.toString()}", title: "Error");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDetails(String id) async {
    isDetailsLoading.value = true;
    try {
      final model = await _repository.fetchTripDetails(id);

      if (model != null) {
        selectedTrip.value = model;
        _populateFieldsFromModel(model);
      } else {
        SnackbarHelper.showError("Failed to load details", title: "Error");
      }
    } catch (e) {
      debugPrint("Error fetching details: $e");
    } finally {
      isDetailsLoading.value = false;
    }
  }

  Future<void> setEditData(EmptyTripModel trip) async {
    resetForm(forceClear: true);
    isEditMode.value = true;
    selectedTrip.value = trip;
    editingId = trip.id;
    await fetchFormData();
    _populateFieldsFromModel(trip);
    Get.toNamed(AppRoutes.emptyTripForm, arguments: {"type": "EDIT"});
  }

  void _populateFieldsFromModel(EmptyTripModel trip) {
    selectedSource.value = trip.source ?? '';
    selectedDestination.value = trip.destination ?? '';
    selectedRouteId.value = trip.route?.id ?? '';
    selectedRouteName.value = trip.routeName ?? trip.route?.name ?? '';
    selectedRouteData.value = trip.route?.toJson();
    routeKm.value = trip.routeKm?.toInt();
    selectedTripSheetId.value = trip.tripSheet?.id ?? '';
    selectedTripSheetData.value = trip.tripSheet?.toJson();
    selectedVehicleId.value = trip.vehicle?.id ?? '';

    final vTypeId = trip.vehicle?.vehicleTypeId ?? '';
    vehicleTypeId.value = vTypeId;

    var vTypeName = trip.vehicle?.vehicleTypeName ?? '';
    if (vTypeName.isEmpty && vTypeId.isNotEmpty) {
      final vt = vehicleTypesList.firstWhereOrNull((v) => v['id'].toString() == vTypeId);
      vTypeName = vt?['vehicleType']?.toString() ?? '';
    }
    vehicleTypeName.value = vTypeName;

    selectedDriverId.value = trip.driver?.id ?? '';
    driverName.value = trip.driver?.nameCode ?? '';
    driverController.text = driverName.value;
    routeKmController.text = routeKm.value?.toString() ?? '';

    if (trip.startDate != null) {
      final parsed = DateTime.tryParse(trip.startDate!);
      if (parsed != null) {
        final localDate = parsed.toLocal();
        startDate.value = localDate;
        startDateController.text = DateFormat('dd/MM/yyyy HH:mm').format(localDate);
      }
    } else {
      startDate.value = null;
      startDateController.clear();
    }
    if (trip.endDate != null) {
      final parsed = DateTime.tryParse(trip.endDate!);
      if (parsed != null) {
        final localDate = parsed.toLocal();
        endDate.value = localDate;
        endDateController.text = DateFormat('dd/MM/yyyy HH:mm').format(localDate);
      }
    } else {
      endDate.value = null;
      endDateController.clear();
    }
  }

  void resetForm({bool forceClear = false}) {
    if (!forceClear && isEditMode.value && selectedTrip.value != null) {
      _populateFieldsFromModel(selectedTrip.value!);
      return;
    }
    selectedSource.value = '';
    selectedDestination.value = '';
    selectedRouteId.value = '';
    selectedRouteName.value = '';
    selectedRouteData.value = null;
    routeKm.value = null;
    selectedTripSheetId.value = '';
    selectedTripSheetData.value = null;
    selectedVehicleId.value = '';
    vehicleTypeId.value = '';
    vehicleTypeName.value = '';
    selectedDriverId.value = '';
    driverName.value = '';
    startDate.value = null;
    endDate.value = null;
    isEditMode.value = false;
    editingId = null;
    selectedTrip.value = null;
    routeKmController.clear();
    driverController.clear();
    startDateController.clear();
    endDateController.clear();
  }
}
