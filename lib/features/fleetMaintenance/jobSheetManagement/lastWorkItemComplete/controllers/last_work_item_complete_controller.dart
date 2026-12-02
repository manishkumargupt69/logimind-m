import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import '../models/last_work_item_complete_model.dart';
import '../repositories/last_work_item_complete_repository.dart';

class LastWorkItemCompleteController extends GetxController with PaginationMixin<LastWorkItemCompleteModel> {
  final LastWorkItemCompleteRepository _repository = Get.find<LastWorkItemCompleteRepository>();

  RxList<LastWorkItemCompleteModel> get workItems => items;
  final RxString selectedVehicleId = ''.obs;

  final RxString sortBy = 'currentDate'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxBool isSearchVisible = false.obs;
  final RxString searchQuery = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  bool get isSelectionMade => selectedVehicleId.value.isNotEmpty;

  @override
  Future<PaginationResult<LastWorkItemCompleteModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchWorkItems(
      page: page,
      limit: limit,
      vehicleId: selectedVehicleId.value,
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
    );
  }

  Future<void> fetchWorkItems(String vehicleId, {bool isRefresh = true}) async {
    if (vehicleId.isEmpty) return;
    selectedVehicleId.value = vehicleId;
    if (isRefresh) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  void resetSelection() {
    selectedVehicleId.value = '';
    resetPaginationState();
    activeFilters.clear();
    searchQuery.value = '';
    isSearchVisible.value = false;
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

  void onSearch(String value) {
    searchQuery.value = value;
    refreshList();
  }

  void clearSearch() {
    searchQuery.value = '';
    refreshList();
  }
}
