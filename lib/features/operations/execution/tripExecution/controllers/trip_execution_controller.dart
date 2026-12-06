import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import '../repositories/trip_execution_repository.dart';

class TripExecutionController extends GetxController with PaginationMixin<TripPlanningRecord> {
  late final TripExecutionRepository _repository;

  final RxString searchQuery = ''.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<TripPlanningRecord> get tripList => items;

  // Filters & Sorting parameters
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxString selectedStatusTab = 'All'.obs; // 'All', 'Started', 'Released'
  final RxBool showCancelled = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Selection tracking
  final RxString selectedTripId = ''.obs;
  final Rxn<TripPlanningRecord> selectedTrip = Rxn<TripPlanningRecord>();

  TripExecutionController({TripExecutionRepository? repository}) {
    _repository = repository ??
        (Get.isRegistered<TripExecutionRepository>()
            ? Get.find<TripExecutionRepository>()
            : TripExecutionRepository());
  }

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
    return _repository.fetchTrips(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      selectedStatusTab: selectedStatusTab.value,
      showCancelled: showCancelled.value,
      activeFilters: activeFilters,
    );
  }

  void setStatusTab(String tab) {
    if (selectedStatusTab.value != tab) {
      selectedStatusTab.value = tab;
      fetchTrips(reset: true);
    }
  }

  void toggleCancelled() {
    showCancelled.value = !showCancelled.value;
    fetchTrips(reset: true);
  }

  void applyFilterSort({
    required Map<String, dynamic> filters,
    required String newSortBy,
    required String newSortOrder,
  }) {
    activeFilters.assignAll(filters);
    sortBy.value = newSortBy;
    sortOrder.value = newSortOrder;
    fetchTrips(reset: true);
  }

  void resetFilters() {
    activeFilters.clear();
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    fetchTrips(reset: true);
  }

  List<TripPlanningRecord> get filteredTrips {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return tripList;

    return tripList.where((trip) {
      final tripNo = trip.tripNumber.toLowerCase();
      final vehicle = (trip.vehicleNumber ?? trip.vehicle?.vehicleNumber ?? '').toLowerCase();
      final driver = (trip.driverName ?? trip.driver?.nameCode ?? '').toLowerCase();
      final customer = (trip.customerName ?? '').toLowerCase();
      final source = trip.source.toLowerCase();
      final destination = trip.destination.toLowerCase();
      final status = (trip.status?.codeValue ?? '').toLowerCase();

      return tripNo.contains(query) ||
          vehicle.contains(query) ||
          driver.contains(query) ||
          customer.contains(query) ||
          source.contains(query) ||
          destination.contains(query) ||
          status.contains(query);
    }).toList();
  }

  Future<bool> startTrip(String tripId, DateTime startDate, String remark) async {
    isLoading.value = true;
    try {
      final result = await _repository.startTrip(
        tripId: tripId,
        startDate: startDate,
        remark: remark,
      );

      if (result.isSuccess) {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        SnackbarHelper.showSuccess(result.message, title: "Success");
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> endTrip(String tripId, DateTime endDate, String remark) async {
    isLoading.value = true;
    try {
      final result = await _repository.endTrip(
        tripId: tripId,
        endDate: endDate,
        remark: remark,
      );

      if (result.isSuccess) {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        SnackbarHelper.showSuccess(result.message, title: "Success");
        return true;
      } else {
        if (result.message.toLowerCase().contains('already ended')) {
          refreshList();
          SnackbarHelper.showWarning(result.message, title: "Warning");
        } else {
          SnackbarHelper.showError(result.message, title: "Error");
        }
        return false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> cancelTrip(String tripId, String reason) async {
    isLoading.value = true;
    try {
      final result = await _repository.cancelTrip(
        tripId: tripId,
        reason: reason,
      );

      if (result.isSuccess) {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        SnackbarHelper.showSuccess(result.message, title: "Success");
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> releaseTrip(String tripId) async {
    isLoading.value = true;
    try {
      final result = await _repository.releaseTrip(tripId);

      if (result.isSuccess) {
        selectedTripId.value = '';
        selectedTrip.value = null;
        isLoading.value = false;
        refreshList();
        SnackbarHelper.showSuccess(result.message, title: "Success");
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } finally {
      isLoading.value = false;
    }
  }
}
