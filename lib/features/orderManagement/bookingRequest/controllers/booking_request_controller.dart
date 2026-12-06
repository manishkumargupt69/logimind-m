import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/booking_request_model.dart';
import '../repositories/booking_request_repository.dart';

class BookingRequestController extends GetxController
    with PaginationMixin<BookingRequestModel> {
  late final BookingRequestRepository _repository;

  final RxString searchQuery = ''.obs;
  final RxString sortBy = ''.obs;
  final RxString sortOrder = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxBool isConfirming = false.obs;

  /// Alias getter for backward-compatibility with existing views
  RxList<BookingRequestModel> get bookings => items;

  BookingRequestController({BookingRequestRepository? repository}) {
    _repository = repository ??
        (Get.isRegistered<BookingRequestRepository>()
            ? Get.find<BookingRequestRepository>()
            : BookingRequestRepository());
  }

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  /// Implementation of [PaginationMixin.fetchPage].
  @override
  Future<PaginationResult<BookingRequestModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchBookingList(
      page: page,
      limit: limit,
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
    );
  }

  /// Backward-compatible alias for refreshing the booking list.
  Future<void> fetchBookingList() => refreshList();

  /// Handles search query update.
  void onSearch(String query) {
    searchQuery.value = query;
    refreshList();
  }

  /// Clears active search.
  void clearSearch() {
    searchQuery.value = '';
    refreshList();
  }

  /// Applies sorting criteria and reloads.
  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
  }

  /// Resets sorting to default and reloads.
  void resetSorting() {
    sortBy.value = '';
    sortOrder.value = '';
    refreshList();
  }

  /// Applies dynamic filters and reloads.
  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  /// Resets dynamic filters and reloads.
  void resetFilters() {
    activeFilters.clear();
    refreshList();
  }

  /// Clears all search, sorting, and filters.
  void clearFilters() {
    activeFilters.clear();
    sortBy.value = '';
    sortOrder.value = '';
    searchQuery.value = '';
    refreshList();
  }

  /// Confirms a booking request and refreshes on success.
  Future<bool> confirmBooking(String id) async {
    if (isConfirming.value) return false;
    try {
      isConfirming.value = true;
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final result = await _repository.confirmBooking(id);

      if (Get.isDialogOpen ?? false) Get.back();

      if (result.isSuccess) {
        SnackbarHelper.showSuccess(result.message, title: "Success");
        await refreshList();
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      SnackbarHelper.showError(e.toString(), title: "Error");
      return false;
    } finally {
      isConfirming.value = false;
    }
  }
}