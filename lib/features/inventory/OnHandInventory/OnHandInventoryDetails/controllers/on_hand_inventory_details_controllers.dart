import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import '../model/on_hand_inventory_details_model.dart';
import '../repositories/on_hand_inventory_details_repository.dart';

class OnHandInventoryController extends GetxController with PaginationMixin<OnHandInventoryModel> {
  final OnHandInventoryRepository _repository = Get.find<OnHandInventoryRepository>();

  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'locationId'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  final RxBool isLoadingDetails = false.obs;
  final Rxn<OnHandInventoryModel> selectedItemDetails = Rxn<OnHandInventoryModel>();

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
    refreshList();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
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

  @override
  Future<PaginationResult<OnHandInventoryModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchOnHandInventoryPage(
      page: page,
      limit: limit,
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
    );
  }

  Future<void> onHandInventoryDetailsfetchDetails(String id) async {
    isLoadingDetails.value = true;
    selectedItemDetails.value = null;
    try {
      final details = await _repository.fetchOnHandInventoryDetails(id);
      if (details != null) {
        selectedItemDetails.value = details;
      }
    } catch (e) {
      debugPrint('Error fetching inventory details: $e');
    } finally {
      isLoadingDetails.value = false;
    }
  }
}
