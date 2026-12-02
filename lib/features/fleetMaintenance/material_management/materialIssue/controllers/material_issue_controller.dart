import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import '../models/material_issue_model.dart';
import '../repositories/material_issue_repository.dart';
import '../views/material_issue_action_screen.dart';

class MaterialIssueController extends GetxController with PaginationMixin<MaterialIssueModel> {
  final MaterialIssueRepository _repository = Get.find<MaterialIssueRepository>();

  final RxString selectedCategory = 'Issue'.obs;

  RxList<MaterialIssueModel> get materials => items;

  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxBool isSearchVisible = false.obs;
  final RxString searchQuery = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  final List<String> categories = [
    'Issue',
    'Consume',
    'Return',
    'Completed',
  ];

  // Dialog State
  final RxBool isDialogLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final Rxn<dynamic> stockQty = Rxn<dynamic>();
  final RxBool isSerialRequired = false.obs;
  final RxList<String> selectedSerials = <String>[].obs;
  final RxList<SerialEntryData> serialEntries = <SerialEntryData>[].obs;
  final RxString currentDialogQty = '0'.obs;
  final RxList<String> selectedItemIds = <String>[].obs;

  final issueQtyController = TextEditingController();
  final consumeQtyController = TextEditingController();
  final returnQtyController = TextEditingController();
  final remarkController = TextEditingController();

  // Maps for inline dialog state
  final Map<String, TextEditingController> qtyControllers = {};
  final Map<String, TextEditingController> remarkControllers = {};
  final Map<String, RxList<String>> itemSerials = {};
  final Map<String, RxDouble> itemStockQtys = {};

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  void setCategory(String category) {
    if (selectedCategory.value != category) {
      selectedCategory.value = category;
      refreshList();
    }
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

  Future<void> fetchMaterials({bool resetPage = false}) async {
    if (resetPage) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  @override
  Future<PaginationResult<MaterialIssueModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchMaterials(
      page: page,
      limit: limit,
      selectedCategory: selectedCategory.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      searchQuery: searchQuery.value,
      activeFilters: activeFilters,
    );
  }

  Future<void> showIssueDialog(MaterialIssueModel mrHeader) async {
    _fetchItemsAndShowSelection(mrHeader, 'Issue');
  }

  Future<void> showConsumeDialog(MaterialIssueModel mrHeader) async {
    _fetchItemsAndShowSelection(mrHeader, 'Consume');
  }

  Future<void> showReturnDialog(MaterialIssueModel mrHeader) async {
    _fetchItemsAndShowSelection(mrHeader, 'Return');
  }

  Future<void> _fetchItemsAndShowSelection(MaterialIssueModel mrHeader, String actionType) async {
    isDialogLoading.value = true;
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final items = await _repository.fetchMaterialDetails(mrHeader.id);

      if (items.isEmpty) {
        Get.back();
        showCommonDialog(message: "No items found in this request", isError: true);
        return;
      }

      // Initialize state for items
      selectedItemIds.clear();
      for (var item in items) {
        final initialQty = actionType == 'Issue'
            ? ((item.approvedQty ?? 0) - (item.issuedQty ?? 0))
            : ((actionType == 'Consume' || actionType == 'Return')
            ? ((item.issuedQty ?? 0) - ((item.consumedQty ?? 0) + (item.returnedQty ?? 0)))
            : (item.issuedQty ?? 0));
        qtyControllers[item.id] = TextEditingController(text: initialQty.toString());
        remarkControllers[item.id] = TextEditingController();
        itemSerials[item.id] = <String>[].obs;
        itemStockQtys[item.id] = 0.0.obs;
      }

      // Fetch Inventory
      if (actionType == 'Issue' && mrHeader.storeId != null) {
        final stockMap = await _repository.fetchOnHandInventory(items: items, storeId: mrHeader.storeId!);
        stockMap.forEach((itemId, qty) {
          itemStockQtys[itemId]?.value = qty;
        });
      }

      Get.back(); // Close loading
      Get.to(() => MaterialIssueActionScreen(
        items: items,
        header: mrHeader,
        actionType: actionType,
        controller: this,
      ));
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      showCommonDialog(message: "Error: $e", isError: true);
    } finally {
      isDialogLoading.value = false;
    }
  }

  Color getActionColor(String type) {
    switch (type) {
      case 'Issue':
        return Colors.indigo;
      case 'Return':
        return const Color(0xFFC2410C);
      case 'Consume':
        return const Color(0xFF047857);
      default:
        return Colors.grey;
    }
  }

  Future<void> handleInlineAction(MaterialIssueDetailModel item, MaterialIssueModel header, String actionType) async {
    final qty = double.tryParse(qtyControllers[item.id]?.text ?? '');
    if (qty == null || qty < 0) {
      showCommonDialog(title: "Validation Error", message: "Enter valid quantity", isError: true);
      return;
    }

    if (actionType != 'Consume' && qty > 0 && item.serialNumber == true && (itemSerials[item.id]?.isEmpty ?? true)) {
      showCommonDialog(title: "Validation Error", message: "Select serial numbers", isError: true);
      return;
    }

    final remarks = remarkControllers[item.id]?.text.trim() ?? '';
    if (remarks.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Remarks are mandatory for ${item.itemName}", isError: true);
      return;
    }

    isSubmitting.value = true;
    try {
      if (actionType == 'Issue') {
        final payload = {
          "mrIssueId": item.id,
          "issueQty": qty,
          "remarks": remarks,
          if (item.serialNumber == true) "serialNos": itemSerials[item.id]?.toList()
        };
        debugPrint("Issue Material Payload: $payload");
        final res = await _repository.issueMaterial(payload);
        _handleResponse(res, "Issued");
      } else if (actionType == 'Return') {
        final payload = {
          "mrDetailId": item.id,
          "returnQty": qty,
          "remarks": remarks,
          if (item.serialNumber == true) "serialNos": itemSerials[item.id]?.toList()
        };
        debugPrint("Return Material Payload: $payload");
        final res = await _repository.returnMaterial(payload);
        _handleResponse(res, "Returned");
      } else if (actionType == 'Consume') {
        final totalConsumeQty = (item.consumedQty ?? 0) + qty;
        final payload = {
          "materials": [
            {
              "mrDetailId": item.id,
              "consumeQty": totalConsumeQty,
              "remarks": remarks,
            }
          ]
        };
        debugPrint("Consume Material Payload: $payload");
        final res = await _repository.consumeMaterial(payload);
        _handleResponse(res, "Consumed");
      }
    } catch (e) {
      showCommonDialog(title: "Error", message: "Error: $e", isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }

  void _handleResponse(dynamic res, String action) {
    if (res != null && res['status'] == 'success') {
      Get.back(); // Close Dialog
      SnackbarHelper.clearAll();
      SnackbarHelper.showSuccess(res['message'] ?? "Material $action successfully");
      refreshList();
    } else {
      showCommonDialog(title: "Error", message: res?['message'] ?? "Failed to $action material", isError: true);
    }
  }

  Future<void> handleBulkIssue(List<MaterialIssueDetailModel> allItems, MaterialIssueModel header) async {
    debugPrint("---------------- BULK ISSUE STARTED ----------------");
    List<Map<String, dynamic>> materialsList = [];

    for (var id in selectedItemIds) {
      final item = allItems.firstWhere((element) => element.id == id);
      final qtyText = qtyControllers[item.id]?.text;
      final qty = double.tryParse(qtyText ?? '');
      final remarks = remarkControllers[item.id]?.text.trim() ?? '';

      if (qty == null || qty < 0) {
        showCommonDialog(title: "Validation Error", message: "Enter valid quantity for ${item.itemName}", isError: true);
        return;
      }
      if (remarks.isEmpty) {
        showCommonDialog(title: "Validation Error", message: "Remarks are mandatory for ${item.itemName}", isError: true);
        return;
      }
      if (qty > 0 && item.serialNumber == true && (itemSerials[item.id]?.isEmpty ?? true)) {
        showCommonDialog(title: "Validation Error", message: "Select serial numbers for ${item.itemName}", isError: true);
        return;
      }

      materialsList.add({
        "mrIssueId": item.id,
        "issueQty": qty,
        "remarks": remarks,
        if (item.serialNumber == true) "serialNos": itemSerials[item.id]?.toList()
      });
    }

    if (materialsList.isEmpty) return;

    isSubmitting.value = true;
    try {
      final payload = {"materials": materialsList};
      debugPrint("Bulk Issue Payload: $payload");
      final res = await _repository.issueMaterial(payload);
      _handleResponse(res, "Issued");
    } catch (e) {
      showCommonDialog(title: "Error", message: "Error: $e", isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> handleBulkConsume(List<MaterialIssueDetailModel> allItems, MaterialIssueModel header) async {
    List<Map<String, dynamic>> materialsList = [];

    for (var id in selectedItemIds) {
      final item = allItems.firstWhere((element) => element.id == id);
      final qtyText = qtyControllers[item.id]?.text;
      final qty = double.tryParse(qtyText ?? '');
      final remarks = remarkControllers[item.id]?.text.trim() ?? '';

      if (qty == null || qty < 0) {
        showCommonDialog(title: "Validation Error", message: "Enter valid quantity for ${item.itemName}", isError: true);
        return;
      }
      final maxQty = (item.issuedQty ?? 0) - ((item.consumedQty ?? 0) + (item.returnedQty ?? 0));
      if (qty > maxQty) {
        showCommonDialog(title: "Validation Error", message: "Quantity cannot exceed Max $maxQty for ${item.itemName}", isError: true);
        return;
      }
      if (remarks.isEmpty) {
        showCommonDialog(title: "Validation Error", message: "Remarks are mandatory for ${item.itemName}", isError: true);
        return;
      }

      final totalConsumeQty = (item.consumedQty ?? 0) + qty;
      materialsList.add({
        "mrDetailId": item.id,
        "consumeQty": totalConsumeQty,
        "remarks": remarks,
      });
    }

    if (materialsList.isEmpty) return;

    isSubmitting.value = true;
    try {
      final payload = {"materials": materialsList};
      debugPrint("Bulk Consume Payload: $payload");
      final res = await _repository.consumeMaterial(payload);
      _handleResponse(res, "Consumed");
    } catch (e) {
      showCommonDialog(message: "Error: $e", isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> handleBulkReturn(List<MaterialIssueDetailModel> allItems, MaterialIssueModel header) async {
    debugPrint("---------------- BULK RETURN STARTED ----------------");
    List<Map<String, dynamic>> materialsList = [];

    for (var id in selectedItemIds) {
      final item = allItems.firstWhere((element) => element.id == id);
      final qtyText = qtyControllers[item.id]?.text;
      final qty = double.tryParse(qtyText ?? '');
      final remarks = remarkControllers[item.id]?.text.trim() ?? '';

      if (qty == null || qty < 0) {
        showCommonDialog(message: "Enter valid quantity for ${item.itemName}", isError: true);
        return;
      }
      final maxQty = (item.issuedQty ?? 0) - ((item.consumedQty ?? 0) + (item.returnedQty ?? 0));
      if (qty > maxQty) {
        showCommonDialog(message: "Quantity cannot exceed Max $maxQty for ${item.itemName}", isError: true);
        return;
      }
      if (remarks.isEmpty) {
        showCommonDialog(message: "Remarks are mandatory for ${item.itemName}", isError: true);
        return;
      }
      if (qty > 0 && item.serialNumber == true && (itemSerials[item.id]?.isEmpty ?? true)) {
        showCommonDialog(message: "Select serial numbers for ${item.itemName}", isError: true);
        return;
      }

      materialsList.add({
        "mrDetailId": item.id,
        "returnQty": qty,
        "remarks": remarks,
        if (item.serialNumber == true) "serialNos": itemSerials[item.id]?.toList()
      });
    }

    if (materialsList.isEmpty) return;

    isSubmitting.value = true;
    try {
      final payload = {"materials": materialsList};
      final res = await _repository.returnMaterial(payload);
      _handleResponse(res, "Returned");
    } catch (e) {
      showCommonDialog(message: "Error: $e", isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }
}
