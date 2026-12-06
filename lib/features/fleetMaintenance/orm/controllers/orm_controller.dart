import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/orm_models.dart';
import '../repositories/orm_repository.dart';

class OrmController extends GetxController with PaginationMixin<OrmRecord> {
  final OrmRepository _repository = Get.isRegistered<OrmRepository>()
      ? Get.find<OrmRepository>()
      : Get.put(OrmRepository());

  final RxString searchQuery = ''.obs;
  final RxString selectedOrmId = ''.obs;
  final RxString completingOrmId = ''.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<OrmRecord> get ormList => items;

  // Filter & Sorting states
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxnString selectedStatus = RxnString();
  final Rxn<DateTime> startDate = Rxn<DateTime>();
  final Rxn<DateTime> endDate = Rxn<DateTime>();
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
    refreshList();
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
  Future<PaginationResult<OrmRecord>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final parsed = await _repository.searchOnRoadMaintenance(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      filters: activeFilters.isNotEmpty
          ? Map<String, dynamic>.from(activeFilters)
          : null,
    );

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'orm.failedToLoad'.tr;
      if (items.isEmpty) {
        showCommonDialog(title: 'label.error'.tr, message: msg, isError: true);
      }
      throw Exception(msg);
    }

    final data = parsed.data;
    return PaginationResult(
      items: data?.data ?? [],
      totalPages: data?.totalPages ?? 1,
      totalRecords: data?.totalRecords ?? 0,
    );
  }

  void applyFilters({
    required String sortBy,
    required String sortOrder,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    this.sortBy.value = sortBy;
    this.sortOrder.value = sortOrder;
    selectedStatus.value = status;
    this.startDate.value = startDate;
    this.endDate.value = endDate;
    fetch(reset: true);
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    fetch(reset: true);
  }

  void resetFilters() {
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    selectedStatus.value = null;
    startDate.value = null;
    endDate.value = null;
    activeFilters.clear();
    searchQuery.value = '';
    fetch(reset: true);
  }

  List<OrmRecord> get filteredOrmList {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return ormList;
    return ormList.where((item) {
      final ormNum = item.ormNumber.toLowerCase();
      final vehNum = item.vehicle?.vehicleNumber.toLowerCase() ?? '';
      final driver = item.driverName?.toLowerCase() ?? '';
      return ormNum.contains(query) ||
          vehNum.contains(query) ||
          driver.contains(query);
    }).toList();
  }

  Future<List<dynamic>> fetchApprovalHistory() async {
    if (selectedOrmId.value.isEmpty) return [];
    try {
      return await _repository.fetchApprovalHistory(selectedOrmId.value);
    } catch (e) {
      debugPrint('Error loading approval history: $e');
      return [];
    }
  }

  Future<void> completeOrm(String id) async {
    if (id.isEmpty || completingOrmId.value.isNotEmpty) return;
    completingOrmId.value = id;
    try {
      final res = await _repository.completeOrm(id);
      if (res is Map && res['status']?.toString().toLowerCase() == 'success') {
        final msg = res['message']?.toString() ?? 'info.ormCompleted'.tr;
        await refreshList();
        showCommonDialog(
          title: 'common.success'.tr,
          message: msg,
        );
      } else {
        final msg = res is Map
            ? (res['message']?.toString() ?? 'errorMessages.failedToCompleteORM'.tr)
            : 'errorMessages.failedToCompleteORM'.tr;
        showCommonDialog(
          title: 'label.error'.tr,
          message: msg,
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'label.error'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      completingOrmId.value = '';
    }
  }
}
