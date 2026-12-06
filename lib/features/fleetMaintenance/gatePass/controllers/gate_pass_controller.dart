import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/gate_pass_models.dart';

class GatePassController extends GetxController with PaginationMixin<GatePassRecord> {
  final ApiService _apiService = Get.find<ApiService>();

  final RxString selectedGatePassId = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxString selectedOrderType = ''.obs; // '', 'Remould', 'Scrap', 'Claim'

  // Backward-compatible alias to PaginationMixin.items
  RxList<GatePassRecord> get gatePasses => items;

  // Sorting
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
    refreshList();

    // Debounce search query to reload if query changes
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  // Local fallback / responsive search filter
  List<GatePassRecord> get filteredGatePasses {
    var list = gatePasses.toList();

    // Filter by quick order type if selected
    if (selectedOrderType.value.isNotEmpty) {
      list = list
          .where((o) => (o.orderType ?? '').toLowerCase() == selectedOrderType.value.toLowerCase())
          .toList();
    }

    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return list;

    return list.where((item) {
      final gpNo = (item.gpNumber ?? '').toLowerCase();
      final vendor = (item.vendorNameCode ?? '').toLowerCase();
      final loc = (item.locationNameCode ?? '').toLowerCase();
      final store = (item.storeName ?? '').toLowerCase();
      final orderType = (item.orderType ?? '').toLowerCase();
      final status = (item.statusCodeValue ?? '').toLowerCase();
      final createdBy = (item.createdBy ?? '').toLowerCase();
      final dispatchBy = (item.dispatchBy ?? '').toLowerCase();
      final remarks = (item.remarks ?? '').toLowerCase();

      return gpNo.contains(query) ||
          vendor.contains(query) ||
          loc.contains(query) ||
          store.contains(query) ||
          orderType.contains(query) ||
          status.contains(query) ||
          createdBy.contains(query) ||
          dispatchBy.contains(query) ||
          remarks.contains(query);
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
    selectedOrderType.value = '';
    refreshList();
  }

  void setOrderTypeFilter(String type) {
    if (selectedOrderType.value == type) {
      selectedOrderType.value = '';
    } else {
      selectedOrderType.value = type;
    }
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
  Future<PaginationResult<GatePassRecord>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy.value,
      'sortOrder': sortOrder.value,
      if (activeFilters.isNotEmpty) 'filters': activeFilters,
      if (searchQuery.value.trim().isNotEmpty)
        'search': {'name': searchQuery.value.trim()},
      'include': {
        'location': {
          'select': {'nameCode': true}
        },
        'store': {
          'select': {'storeName': true}
        },
        'vendor': {
          'select': {'nameCode': true}
        },
        'purpose': {
          'select': {'codeValue': true}
        },
        'status': {
          'select': {'codeValue': true}
        }
      }
    };

    final response = await _apiService.postJson(
      Endpoints.searchGatePass(),
      body,
    );

    final parsed = GatePassSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'gatePass.failedToLoad'.tr;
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
}
