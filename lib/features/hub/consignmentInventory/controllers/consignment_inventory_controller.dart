import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/features/hub/consignmentInventory/models/consignment_inventory_model.dart';
import 'package:transportation/features/hub/consignmentInventory/repositories/consignment_inventory_repository.dart';

class ConsignmentInventoryController extends GetxController
    with PaginationMixin<ConsignmentData> {
  final ConsignmentInventoryRepository _repository;

  ConsignmentInventoryController({ConsignmentInventoryRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<ConsignmentInventoryRepository>()
                ? Get.find<ConsignmentInventoryRepository>()
                : Get.put(ConsignmentInventoryRepository()));

  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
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

  void onSearch(String value) {
    searchQuery.value = value;
    refreshList();
  }

  void clearSearch() {
    searchQuery.value = '';
    refreshList();
  }

  void resetFiltersAndSort() {
    activeFilters.clear();
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    clearSearch();
  }

  @override
  Future<PaginationResult<ConsignmentData>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchConsignmentInventoryPage(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      searchQuery: searchQuery.value,
      activeFilters: activeFilters,
    );
  }
}

