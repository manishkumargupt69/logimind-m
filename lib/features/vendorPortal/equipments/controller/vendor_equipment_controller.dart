import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/vendor_equipment_search_response.dart';
import '../repositories/vendor_equipment_repository.dart';

class VendorEquipmentController extends GetxController with PaginationMixin<VendorEquipment> {
  final VendorEquipmentRepository _repository;

  VendorEquipmentController({VendorEquipmentRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<VendorEquipmentRepository>()
                ? Get.find<VendorEquipmentRepository>()
                : Get.put(VendorEquipmentRepository()));

  final RxBool isUpdating = false.obs;
  final RxBool lastUpdateSuccess = false.obs;
  final RxString lastUpdateMessage = ''.obs;

  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<VendorEquipment> get equipments => items;

  // Local fallback search filter for instant response
  List<VendorEquipment> get filteredEquipments {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return equipments;
    return equipments.where((item) {
      final vName = item.vendor?.nameCode.toLowerCase() ?? '';
      final eqName = item.equipment?.nameCode.toLowerCase() ?? '';
      final eqItemName = item.equipment?.itemName.toLowerCase() ?? '';
      final eqCode = item.equipment?.itemCode.toLowerCase() ?? '';
      final eqId = item.equipmentId.toLowerCase();
      final created = item.createdBy.toLowerCase();
      final serialsMatch =
          item.serials.any((s) => s.serialNumber.toLowerCase().contains(query));

      return vName.contains(query) ||
          eqName.contains(query) ||
          eqItemName.contains(query) ||
          eqCode.contains(query) ||
          eqId.contains(query) ||
          created.contains(query) ||
          serialsMatch;
    }).toList();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
  }

  void resetSorting() {
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    refreshList();
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  void resetFilters() {
    activeFilters.clear();
    refreshList();
  }

  @override
  void onInit() {
    super.onInit();
    refreshList();

    // Debounce search query to avoid spamming the API
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  /// Backward-compatible bridge for existing callers of fetch()
  Future<void> fetch({required bool reset}) async {
    if (reset) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  @override
  Future<PaginationResult<VendorEquipment>> fetchPage({
    required int page,
    required int limit,
  }) async {
    try {
      return await _repository.fetchVendorEquipmentPage(
        page: page,
        limit: limit,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        searchQuery: searchQuery.value,
        activeFilters: activeFilters,
      );
    } catch (e) {
      if (items.isEmpty) {
        showCommonDialog(title: 'Error', message: e.toString().replaceFirst('Exception: ', ''), isError: true);
      }
      rethrow;
    }
  }

  Future<bool> updateVendorEquipment({
    required String id,
    required Map<String, dynamic> data,
    bool showDialog = true,
  }) async {
    if (isUpdating.value) return false;
    isUpdating.value = true;
    lastUpdateSuccess.value = false;
    lastUpdateMessage.value = '';
    try {
      final payload = Map<String, dynamic>.from(data);
      final current = equipments.firstWhereOrNull((e) => e.id == id);
      if (current != null) {
        payload.putIfAbsent('vendorId', () => current.vendorId);
        payload.putIfAbsent('equipmentId', () => current.equipmentId);
        payload.putIfAbsent(
          'serials',
          () => current.serials.map((e) => e.serialNumber).toList(),
        );
      }

      final response = await _repository.updateVendorEquipment(id: id, data: payload);

      final status = response?['status']?.toString();
      final msg = response?['message']?.toString();

      if (status?.toLowerCase() == 'success') {
        lastUpdateSuccess.value = true;
        lastUpdateMessage.value = msg ?? 'Vendor equipment updated successfully';

        final updated = response?['data'] is Map
            ? VendorEquipment.fromJson(
                Map<String, dynamic>.from(response!['data'] as Map),
              )
            : null;
        if (updated != null) {
          final index = equipments.indexWhere((e) => e.id == updated.id);
          if (index >= 0) {
            equipments[index] = updated;
          }
        }

        if (showDialog) {
          showCommonDialog(
            title: 'Success',
            message: lastUpdateMessage.value,
            isError: false,
          );
        }
        return true;
      }

      lastUpdateSuccess.value = false;
      lastUpdateMessage.value = msg ?? 'Failed to update vendor equipment';
      if (showDialog) {
        showCommonDialog(
          title: 'Error',
          message: lastUpdateMessage.value,
          isError: true,
        );
      }
      return false;
    } catch (e) {
      lastUpdateSuccess.value = false;
      lastUpdateMessage.value = e.toString().replaceFirst('Exception: ', '');
      if (showDialog) {
        showCommonDialog(title: 'Error', message: lastUpdateMessage.value, isError: true);
      }
      return false;
    } finally {
      isUpdating.value = false;
    }
  }
}
