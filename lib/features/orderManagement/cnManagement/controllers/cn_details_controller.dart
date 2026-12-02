import '../models/cn_deps_model.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/cn_model.dart';
import '../repositories/cn_repository.dart';

class CnDetailsController extends GetxController with PaginationMixin<CnModel> {
  late final CnRepository _repository;

  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxBool isConfirming = false.obs;
  final RxBool isDueTripFilterActive = false.obs;
  final RxBool isLoadingDepsDetails = false.obs;

  static const Map<String, dynamic> dueTripFilterPayload = {
    "booking": {
      "bookingJobs": {
        "some": {
          "jobType": "TRANSPORT",
          "status": "Due",
        }
      }
    }
  };

  void toggleDueTripFilter() {
    isDueTripFilterActive.value = !isDueTripFilterActive.value;
    final updated = Map<String, dynamic>.from(activeFilters);
    if (isDueTripFilterActive.value) {
      updated['booking'] = dueTripFilterPayload['booking'];
    } else {
      updated.remove('booking');
    }
    activeFilters.assignAll(updated);
    refreshList();
  }

  /// Alias getter for backward-compatibility with existing views
  RxList<CnModel> get gcs => items;

  CnDetailsController({CnRepository? repository}) {
    _repository = repository ??
        (Get.isRegistered<CnRepository>()
            ? Get.find<CnRepository>()
            : CnRepository());
  }

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  /// Implementation of [PaginationMixin.fetchPage].
  @override
  Future<PaginationResult<CnModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchCnList(
      page: page,
      limit: limit,
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
    );
  }

  /// Backward-compatible alias for refreshing the CN list.
  Future<void> fetchGcList() => refreshList();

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
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    refreshList();
  }

  /// Applies dynamic filters and reloads.
  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  /// Resets dynamic filters and reloads.
  void resetFilters() {
    isDueTripFilterActive.value = false;
    activeFilters.clear();
    refreshList();
  }

  /// Clears all search, sorting, and filters.
  void clearFilters() {
    isDueTripFilterActive.value = false;
    activeFilters.clear();
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    searchQuery.value = '';
    refreshList();
  }

  /// Confirms a GC by ID with standard feedback snackbar.
  Future<void> confirmGc(String id, {String? gcNumber}) async {
    if (isConfirming.value || id.isEmpty) return;

    try {
      isConfirming.value = true;
      final result = await _repository.confirmGc(id, gcNumber: gcNumber);

      if (result.isSuccess) {
        SnackbarHelper.showSuccess(
          result.message,
          title: 'Success',
        );
        await refreshList();
      } else {
        SnackbarHelper.showError(
          result.message,
          title: 'Error',
        );
      }
    } catch (e) {
      SnackbarHelper.showError(
        'Failed to confirm Consignment Note: ${e.toString()}',
        title: 'Error',
      );
    } finally {
      isConfirming.value = false;
    }
  }

  /// Fetches DEPS details through repository.
  Future<CnDepsDetailsResult?> getCnDepsDetails(
    String cnId, [
    String fallbackGcNumber = '',
  ]) async {
    try {
      isLoadingDepsDetails.value = true;
      return await _repository.fetchCnDepsDetails(cnId, fallbackGcNumber);
    } catch (e) {
      SnackbarHelper.showError('Failed to load DEPS details: $e', title: 'Error');
      return null;
    } finally {
      isLoadingDepsDetails.value = false;
    }
  }

}
