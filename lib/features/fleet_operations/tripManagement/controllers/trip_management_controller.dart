import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import '../models/trip_management_model.dart';
import '../repositories/trip_management_repository.dart';

class TripManagementController extends GetxController
    with PaginationMixin<TripManagementModel> {
  final TripManagementRepository _repository;

  TripManagementController({TripManagementRepository? repository})
      : _repository = repository ?? Get.put(TripManagementRepository());

  // Search & Filter state
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusTab = 'All'.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxBool showCancelled = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Selected trip for details / quick preview
  final RxString selectedTripId = ''.obs;
  final Rxn<TripManagementModel> selectedTrip = Rxn<TripManagementModel>();

  // Available status filter tabs
  final List<String> statusTabs = const [
    'All',
    'Created',
    'Started',
    'Released',
    'Ended',
    'Cancelled',
  ];

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  @override
  Future<PaginationResult<TripManagementModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final Map<String, dynamic> filters = {};

    // Handle status filtering from tabs
    if (selectedStatusTab.value == 'Cancelled') {
      filters['isCancelled'] = true;
    } else if (selectedStatusTab.value != 'All') {
      filters['status'] = {
        'codeValue': selectedStatusTab.value,
      };
      if (!showCancelled.value) {
        filters['isCancelled'] = false;
      }
    } else {
      if (showCancelled.value) {
        filters['isCancelled'] = true;
      }
    }

    // Include additional active filters
    if (activeFilters.isNotEmpty) {
      filters.addAll(activeFilters);
    }

    final response = await _repository.searchTrips(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      filters: filters,
    );

    final data = response.data;
    if (data != null) {
      return PaginationResult<TripManagementModel>(
        items: data.data,
        totalPages: data.totalPages,
        totalRecords: data.totalRecords,
      );
    }

    return const PaginationResult<TripManagementModel>(
      items: [],
      totalPages: 1,
      totalRecords: 0,
    );
  }

  /// Locally filtered trips matching the instant search bar query
  List<TripManagementModel> get filteredList {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      return items;
    }

    return items.where((trip) {
      final tripNo = trip.tripNumber.toLowerCase();
      final vehicleNo = trip.effectiveVehicleNumber.toLowerCase();
      final driverName = trip.effectiveDriverName.toLowerCase();
      final source = trip.source.toLowerCase();
      final dest = trip.destination.toLowerCase();
      final routeName = (trip.routeName ?? '').toLowerCase();
      final customer = trip.effectiveCustomerName.toLowerCase();
      final branch = trip.effectiveBranch.toLowerCase();
      final status = trip.effectiveStatus.toLowerCase();
      final tripSheet = (trip.tripSheet?.tripSheetNumber ?? '').toLowerCase();

      return tripNo.contains(query) ||
          vehicleNo.contains(query) ||
          driverName.contains(query) ||
          source.contains(query) ||
          dest.contains(query) ||
          routeName.contains(query) ||
          customer.contains(query) ||
          branch.contains(query) ||
          status.contains(query) ||
          tripSheet.contains(query);
    }).toList();
  }

  void onStatusTabChanged(String tab) {
    if (selectedStatusTab.value == tab) return;
    selectedStatusTab.value = tab;
    refreshList();
  }

  void resetFilters() {
    searchQuery.value = '';
    selectedStatusTab.value = 'All';
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    showCancelled.value = false;
    activeFilters.clear();
    selectedTripId.value = '';
    selectedTrip.value = null;
    refreshList();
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

  void selectTrip(TripManagementModel trip) {
    if (selectedTripId.value == trip.id) {
      selectedTripId.value = '';
      selectedTrip.value = null;
    } else {
      selectedTripId.value = trip.id;
      selectedTrip.value = trip;
    }
  }

  void clearSelection() {
    selectedTripId.value = '';
    selectedTrip.value = null;
  }
}
