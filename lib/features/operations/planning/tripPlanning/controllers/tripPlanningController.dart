import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/tripPlanningModels.dart';
import '../models/bid_summary_model.dart';
import '../repositories/trip_planning_repository.dart';

class TripPlanningController extends GetxController with PaginationMixin<TripPlanningRecord> {
  final TripPlanningRepository _repository = Get.isRegistered<TripPlanningRepository>()
      ? Get.find<TripPlanningRepository>()
      : Get.put(TripPlanningRepository());

  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<TripPlanningRecord> get tripList => items;

  // Filters & Sorting parameters
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxList<String> selectedStatuses = <String>[].obs;
  final RxBool showCancelled = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Selection tracking
  final RxString selectedTripId = ''.obs;
  final Rxn<TripPlanningRecord> selectedTrip = Rxn<TripPlanningRecord>();

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  /// Backward-compatible bridge for existing callers of fetchTrips()
  Future<void> fetchTrips({required bool reset}) async {
    if (reset) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  @override
  Future<PaginationResult<TripPlanningRecord>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final parsed = await _repository.searchTrips(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      showCancelled: showCancelled.value,
      activeFilters: activeFilters,
    );

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'Failed to load Trip Planning data';
      showCommonDialog(title: 'Error', message: msg, isError: true);
      throw Exception(msg);
    }

    final data = parsed.data;
    if (data == null) {
      throw Exception(parsed.message ?? 'No data received');
    }

    return PaginationResult<TripPlanningRecord>(
      items: data.data,
      totalPages: data.totalPages,
      totalRecords: data.totalRecords,
    );
  }


  void applyFilters({
    required String sortBy,
    required String sortOrder,
    List<String>? statuses,
    bool? cancelled,
  }) {
    this.sortBy.value = sortBy;
    this.sortOrder.value = sortOrder;
    if (statuses != null) {
      selectedStatuses.assignAll(statuses);
    }
    if (cancelled != null) {
      showCancelled.value = cancelled;
    }
    fetchTrips(reset: true);
  }

  void resetFilters() {
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    selectedStatuses.clear();
    showCancelled.value = false;
    fetchTrips(reset: true);
    activeFilters.clear();
    fetchTrips(reset: true);

  }

  List<TripPlanningRecord> get filteredTripList {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return tripList;
    return tripList.where((item) {
      final tripNum = item.tripNumber.toLowerCase();
      final route = (item.routeName ?? '').toLowerCase();
      final vehicle = (item.vehicleNumber ?? '').toLowerCase();
      final driver = (item.driverName ?? '').toLowerCase();
      final status = (item.status?.codeValue ?? '').toLowerCase();
      return tripNum.contains(query) ||
          route.contains(query) ||
          vehicle.contains(query) ||
          driver.contains(query) ||
          status.contains(query);
    }).toList();
  }

  // --- ADD THIS METHOD ---
  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    fetchTrips(reset: true);
  }

  Future<bool> startTrip(String tripId, DateTime startDate, String remark) async {
    isLoading.value = true;
    try {
      final response = await _repository.startTrip(
        tripId: tripId,
        startDate: startDate,
        remark: remark,
      );
      if (response['status'] == 'success') {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        Future.delayed(const Duration(milliseconds: 100), () {
          Get.snackbar("Success", response['message'] ?? "Trip started successfully", backgroundColor: Colors.green, colorText: Colors.white);
        });
        return true;
      } else {
        Get.snackbar("Error", response['message'] ?? "Failed to start trip", backgroundColor: Colors.redAccent, colorText: Colors.white);
        return false;
      }
    } catch (e) {
      debugPrint("Start Trip Error: $e");
      Get.snackbar("Error", "Network Error: ${e.toString()}", backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> endTrip(String tripId, DateTime endDate, String remark) async {
    isLoading.value = true;
    try {
      final response = await _repository.endTrip(
        tripId: tripId,
        endDate: endDate,
        remark: remark,
      );
      if (response['status'] == 'success') {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        Future.delayed(const Duration(milliseconds: 100), () {
          Get.snackbar("Success", response['message'] ?? "Trip ended successfully", backgroundColor: Colors.green, colorText: Colors.white);
        });
        return true;
      } else {
        Get.snackbar("Error", response['message'] ?? "Failed to end trip", backgroundColor: Colors.redAccent, colorText: Colors.white);
        return false;
      }
    } catch (e) {
      debugPrint("End Trip Error: $e");
      Get.snackbar("Error", "Network Error: ${e.toString()}", backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> cancelTrip(String tripId, String reason) async {
    isLoading.value = true;
    try {
      final response = await _repository.cancelTrip(
        tripId: tripId,
        reason: reason,
      );
      if (response['status'] == 'success') {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        Future.delayed(const Duration(milliseconds: 100), () {
          Get.snackbar("Success", response['message'] ?? "Trip cancelled successfully", backgroundColor: Colors.green, colorText: Colors.white);
        });
        return true;
      } else {
        Get.snackbar("Error", response['message'] ?? "Failed to cancel trip", backgroundColor: Colors.redAccent, colorText: Colors.white);
        return false;
      }
    } catch (e) {
      debugPrint("Cancel Trip Error: $e");
      Get.snackbar("Error", "Network Error: ${e.toString()}", backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> releaseTrip(String tripId) async {
    isLoading.value = true;
    try {
      final response = await _repository.releaseTrip(tripId);
      if (response != null && (response['status'] == 'success' || response['status'] == true)) {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        Future.delayed(const Duration(milliseconds: 100), () {
          Get.snackbar(
            "Success",
            response['message'] ?? "Trip released successfully",
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        });
        return true;
      } else {
        Get.snackbar(
          "Error",
          response?['message'] ?? "Failed to release trip",
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      debugPrint("Release Trip Error: $e");
      Get.snackbar(
        "Error",
        "Network Error: ${e.toString()}",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<({BidSummaryModel? model, String? message})> fetchBidSummary(String tripId) {
    return _repository.fetchBidSummary(tripId);
  }

  Future<({bool success, String message})> confirmSupplierSelection({
    required String tripId,
    required Map<String, dynamic> payload,
  }) async {
    final result = await _repository.confirmSupplierSelection(
      tripId: tripId,
      payload: payload,
    );
    if (result.success) {
      refreshList();
    }
    return result;
  }
}