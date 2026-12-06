import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/tyre_master_model.dart';
import '../repositories/tyre_master_repository.dart';

class TyreMasterController extends GetxController with PaginationMixin<TyreMasterModel> {
  final TyreMasterRepository _repository = Get.find<TyreMasterRepository>();

  RxList<TyreMasterModel> get tyreList => items;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final Rxn<TyreMasterModel> selectedTyreForTrace = Rxn<TyreMasterModel>();

  // Sorting & Filtering
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    refreshList();
  }

  @override
  Future<PaginationResult<TyreMasterModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchTyreMasterPage(
      page: page,
      limit: limit,
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
    );
  }

  Future<void> fetchTyreMasterData({bool isRefresh = true}) async {
    if (isRefresh) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  void onSearch(String query) {
    searchQuery.value = query;
    refreshList();
  }

  void clearSearch() {
    searchQuery.value = '';
    selectedTyreForTrace.value = null;
    refreshList();
  }

  void applySorting(String by, String order) {
    sortBy.value = by;
    sortOrder.value = order;
    refreshList();
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  Future<bool> updateInventoryStatus({
    required String tyreId,
    required String inventoryStatusId,
    required String remarks,
  }) async {
    isLoading.value = true;
    try {
      final result = await _repository.updateInventoryStatus(
        tyreId: tyreId,
        inventoryStatusId: inventoryStatusId,
        remarks: remarks,
      );

      if (result.isSuccess) {
        refreshList();
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('An error occurred: $e', title: "Error");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
