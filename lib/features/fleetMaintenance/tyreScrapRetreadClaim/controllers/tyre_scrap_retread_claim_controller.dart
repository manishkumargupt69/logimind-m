import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/tyre_order_models.dart';

class TyreScrapRetreadClaimController extends GetxController with PaginationMixin<TyreOrderRecord> {
  final ApiService _apiService = Get.find<ApiService>();

  final RxString selectedOrderId = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxString selectedOrderType = ''.obs; // '', 'Claim', 'Remould', 'Scrap'

  // Backward-compatible alias to PaginationMixin.items
  RxList<TyreOrderRecord> get orders => items;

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
  List<TyreOrderRecord> get filteredOrders {
    var list = orders.toList();

    // Filter by quick order type if selected
    if (selectedOrderType.value.isNotEmpty) {
      list = list
          .where((o) => (o.orderType ?? '').toLowerCase() == selectedOrderType.value.toLowerCase())
          .toList();
    }

    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return list;

    return list.where((item) {
      final bill = (item.billNo ?? '').toLowerCase();
      final vendor = (item.vendorNameCode ?? '').toLowerCase();
      final loc = (item.locationNameCode ?? '').toLowerCase();
      final store = (item.storeName ?? '').toLowerCase();
      final orderType = (item.orderType ?? '').toLowerCase();
      final status = (item.statusCodeValue ?? '').toLowerCase();
      final createdBy = (item.createdBy ?? '').toLowerCase();

      final matchesTyre = item.tyres.any((t) {
        final tyreNo = (t.tyre?.tyreNumber ?? '').toLowerCase();
        final make = (t.tyre?.make ?? '').toLowerCase();
        final model = (t.tyre?.model ?? '').toLowerCase();
        return tyreNo.contains(query) || make.contains(query) || model.contains(query);
      });

      return bill.contains(query) ||
          vendor.contains(query) ||
          loc.contains(query) ||
          store.contains(query) ||
          orderType.contains(query) ||
          status.contains(query) ||
          createdBy.contains(query) ||
          matchesTyre;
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
  Future<PaginationResult<TyreOrderRecord>> fetchPage({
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
        'status': {
          'select': {'codeValue': true}
        },
        'vendor': {
          'select': {'id': true, 'nameCode': true}
        },
        'location': {
          'select': {'id': true, 'nameCode': true}
        },
        'store': {
          'select': {'id': true, 'storeName': true}
        },
        'tyres': {
          'select': {
            'id': true,
            'tyreId': true,
            'remarks': true,
            'saleAmount': true,
            'currentDepth': true,
            'initialDepth': true,
            'currentKm': true,
            'initialKm': true,
            'tyre': {
              'select': {
                'id': true,
                'tyreNumber': true,
                'make': true,
                'model': true,
                'size': true,
                'totalKms': true,
                'currentDepth': true,
                'initialDepth': true,
                'currentKm': true,
                'initialKm': true,
                'purchaseDate': true,
                'currentCost': true,
                'purchaseCost': true,
                'life': true,
                'stockStatus': {
                  'select': {'id': true, 'status': true, 'nameCode': true}
                },
                'inventoryStatus': {
                  'select': {'id': true, 'status': true, 'nameCode': true}
                }
              }
            }
          }
        }
      }
    };

    final response = await _apiService.postJson(
      Endpoints.searchOrderTyre(),
      body,
    );

    final parsed = TyreOrderSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'Failed to load Tyre Orders';
      if (items.isEmpty) {
        showCommonDialog(title: 'Error', message: msg, isError: true);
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

  /// Dispatches the given tyre order to the vendor after confirmation.
  Future<void> dispatchOrder({
    required BuildContext context,
    required TyreOrderRecord record,
  }) async {
    final confirmed = await showCommonConfirmationDialog(
      context: context,
      title: 'Confirm Send to Vendor Header',
      message: 'Confirm Send to Vendor',
      cancelText: 'No',
      confirmText: 'Yes',
      confirmColor: Theme.of(context).primaryColor,
      icon: Icons.warning_amber_rounded,
    );

    if (confirmed != true) return;

    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await _apiService.postJson(
        Endpoints.closeTyreOrder(record.id),
        {},
      );

      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      if (response != null &&
          (response['status']?.toString().toLowerCase() == 'success' ||
              response['success'] == true)) {
        final successMsg = response['message']?.toString() ??
            'Tyre order closed successfully';
        Get.snackbar(
          'Success',
          successMsg,
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF047857),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        selectedOrderId.value = '';
        await refreshList();
      } else {
        final errMsg = response?['message']?.toString() ??
            'Failed to dispatch tyre order';
        Get.snackbar(
          'Error',
          errMsg,
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFDC2626),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }
}
