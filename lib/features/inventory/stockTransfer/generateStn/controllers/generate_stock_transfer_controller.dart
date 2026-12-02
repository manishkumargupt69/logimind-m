import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/utils/stn_controller_utils.dart';
import '../repositories/generate_stock_transfer_repository.dart';

class StnLineItem {
  String? lineId;
  String? itemSubGroupId;
  String? itemSubGroupLabel;
  String? itemId;
  String? itemLabel;
  String? stockStatusId;
  String? stockStatusLabel;
  String? inventoryStatusId;
  String? inventoryStatusLabel;

  final RxBool needsSerial = false.obs;
  final RxList<String> serialNumbers = <String>[].obs;
  final RxList<SerialEntryData> rawSerialEntries = <SerialEntryData>[].obs;

  final TextEditingController requestedQtyCtrl;
  final TextEditingController availableQtyCtrl;
  final TextEditingController uomCtrl;

  StnLineItem()
    : requestedQtyCtrl = TextEditingController(text: '1'),
      availableQtyCtrl = TextEditingController(text: '0'),
      uomCtrl = TextEditingController();

  void dispose() {
    requestedQtyCtrl.dispose();
    availableQtyCtrl.dispose();
    uomCtrl.dispose();
  }

  StnLineItem clone() {
    final copy = StnLineItem();
    copy.lineId = lineId;
    copy.itemSubGroupId = itemSubGroupId;
    copy.itemSubGroupLabel = itemSubGroupLabel;
    copy.itemId = itemId;
    copy.itemLabel = itemLabel;
    copy.stockStatusId = stockStatusId;
    copy.stockStatusLabel = stockStatusLabel;
    copy.inventoryStatusId = inventoryStatusId;
    copy.inventoryStatusLabel = inventoryStatusLabel;
    copy.needsSerial.value = needsSerial.value;
    copy.serialNumbers.assignAll(serialNumbers);
    copy.rawSerialEntries.assignAll(rawSerialEntries);
    copy.requestedQtyCtrl.text = requestedQtyCtrl.text;
    copy.availableQtyCtrl.text = availableQtyCtrl.text;
    copy.uomCtrl.text = uomCtrl.text;
    return copy;
  }
}

class GenerateStockTransferController extends GetxController
    with PaginationMixin<StnItem> {
  final GenerateStockTransferRepository _repository;

  GenerateStockTransferController({GenerateStockTransferRepository? repository})
      : _repository = repository ?? GenerateStockTransferRepository();

  // ── List View States ──────────────────────────────────────────────
  final RxString query = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

  final RxBool isLoadingDetails = false.obs;
  final Rxn<StnItem> selectedItemDetails = Rxn<StnItem>();
  final RxString detailsErrorMessage = ''.obs;

  // ── Form View States ──────────────────────────────────────────────
  final RxBool isSubmitting = false.obs;

  final Rx<DateTime?> stockTransferDate = Rx(null);
  final RxString fromLocationId = ''.obs;
  final RxString fromLocationName = ''.obs;
  final RxString toLocationId = ''.obs;
  final RxString toLocationName = ''.obs;
  final RxString fromStoreId = ''.obs;
  final RxString fromStoreName = ''.obs;
  final RxString toStoreId = ''.obs;
  final RxString toStoreName = ''.obs;
  final RxString itemGroupId = ''.obs;
  final RxString itemGroupName = ''.obs;

  final TextEditingController reasonCtrl = TextEditingController();
  final TextEditingController remarksCtrl = TextEditingController();

  final RxList<StnLineItem> lineItems = <StnLineItem>[].obs;

  final RxString stnId = ''.obs;
  final RxBool loadingEdit = false.obs;
  bool get isEditMode => stnId.value.isNotEmpty;

  void clearLineItems() {
    for (final l in lineItems) {
      l.dispose();
    }
    lineItems.clear();
  }

  void resetForm() {
    stnId.value = '';
    loadingEdit.value = false;
    isSubmitting.value = false;

    stockTransferDate.value = DateTime.now();

    fromLocationId.value = '';
    fromLocationName.value = '';
    toLocationId.value = '';
    toLocationName.value = '';
    fromStoreId.value = '';
    fromStoreName.value = '';
    toStoreId.value = '';
    toStoreName.value = '';
    itemGroupId.value = '';
    itemGroupName.value = '';

    reasonCtrl.clear();
    remarksCtrl.clear();

    clearLineItems();
  }

  void initForm() {
    resetForm();
    _checkFormArguments();
  }

  bool _isListInitialized = false;

  void ensureListLoaded() {
    if (!_isListInitialized) {
      _isListInitialized = true;
      refreshList();
    }
  }

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;

    debounce(
      query,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  void _checkFormArguments() {
    final args = Get.arguments;
    if (args is String && args.isNotEmpty) {
      stnId.value = args;
      _initEdit();
      return;
    }
    if (args is Map) {
      final id = args['id']?.toString() ?? args['stnId']?.toString() ?? '';
      if (id.isNotEmpty) {
        stnId.value = id;
        _initEdit();
        return;
      }
    }
  }

  Future<void> _initEdit() async {
    loadingEdit.value = true;
    await _fetchAndPopulate(stnId.value);
    loadingEdit.value = false;
  }

  Future<void> _fetchAndPopulate(String id) async {
    try {
      final res = await _repository.fetchDetailsRaw(id);
      if (res == null) return;

      final dateStr = res['stockTransferDate']?.toString() ?? '';
      if (dateStr.isNotEmpty) {
        try {
          stockTransferDate.value = DateTime.parse(
            dateStr.replaceFirst(' ', 'T'),
          ).toLocal();
        } catch (_) {}
      }

      final fromLoc = res['fromLocation'] is Map ? res['fromLocation'] as Map : {};
      final toLoc = res['toLocation'] is Map ? res['toLocation'] as Map : {};
      final fromSt = res['fromStore'] is Map ? res['fromStore'] as Map : {};
      final toSt = res['toStore'] is Map ? res['toStore'] as Map : {};
      final ig = res['itemGroup'] is Map ? res['itemGroup'] as Map : {};

      fromLocationId.value = res['fromLocationId']?.toString() ?? fromLoc['id']?.toString() ?? '';
      fromLocationName.value = fromLoc['nameCode']?.toString() ?? fromLoc['branchName']?.toString() ?? '';

      toLocationId.value = res['toLocationId']?.toString() ?? toLoc['id']?.toString() ?? '';
      toLocationName.value = toLoc['nameCode']?.toString() ?? toLoc['branchName']?.toString() ?? '';

      fromStoreId.value = res['fromStoreId']?.toString() ?? fromSt['id']?.toString() ?? '';
      fromStoreName.value = fromSt['storeName']?.toString() ?? '';

      toStoreId.value = res['toStoreId']?.toString() ?? toSt['id']?.toString() ?? '';
      toStoreName.value = toSt['storeName']?.toString() ?? '';

      itemGroupId.value = res['itemGroupId']?.toString() ?? ig['id']?.toString() ?? '';
      itemGroupName.value = ig['nameCode']?.toString() ?? '';

      reasonCtrl.text = res['reason']?.toString() ?? '';
      remarksCtrl.text = res['remarks']?.toString() ?? '';

      final linesRaw = res['lines'];
      final rootSerials = res['internalStockSerial'] is List ? res['internalStockSerial'] as List : [];

      if (linesRaw is List && linesRaw.isNotEmpty) {
        clearLineItems();
        for (final ld in linesRaw.whereType<Map>()) {
          final item = ld['item'] is Map ? ld['item'] as Map : {};
          final subGroup = ld['itemSubGroup'] is Map ? ld['itemSubGroup'] as Map : {};
          final stockSt = ld['stockStatus'] is Map ? ld['stockStatus'] as Map : {};
          final invSt = ld['inventoryStatus'] is Map ? ld['inventoryStatus'] as Map : {};

          final line = StnLineItem();
          line.lineId = ld['id']?.toString();
          line.itemSubGroupId = ld['itemSubGroupId']?.toString() ?? subGroup['id']?.toString();
          line.itemSubGroupLabel = subGroup['nameCode']?.toString();
          line.itemId = ld['itemId']?.toString() ?? item['id']?.toString();
          line.itemLabel = item['nameCode']?.toString() ?? item['itemName']?.toString();
          line.stockStatusId = ld['stockStatusId']?.toString() ?? stockSt['id']?.toString();
          line.stockStatusLabel = stockSt['nameCode']?.toString() ?? stockSt['codeValue']?.toString() ?? stockSt['status']?.toString();
          line.inventoryStatusId = ld['inventoryStatusId']?.toString() ?? invSt['id']?.toString();
          line.inventoryStatusLabel = invSt['status']?.toString() ?? invSt['nameCode']?.toString();
          line.uomCtrl.text = ld['uom']?.toString() ?? '';
          line.requestedQtyCtrl.text = (ld['requestedQty'] ?? 1).toString();
          line.availableQtyCtrl.text = (ld['availableQty'] ?? 0).toString();

          final lineSerialsRaw = ld['internalStockSerial'] ?? ld['serials'] ?? ld['serialNo'];
          final List<String> parsedSerials = [];

          if (lineSerialsRaw is List && lineSerialsRaw.isNotEmpty) {
            parsedSerials.addAll(
              lineSerialsRaw
                  .map((e) => e is Map ? (e['serialNo']?.toString() ?? '') : e.toString())
                  .where((s) => s.isNotEmpty),
            );
          } else if (rootSerials.isNotEmpty) {
            final matching = rootSerials.whereType<Map>().where(
                  (s) => line.lineId == null ||
                         s['internalStockTransferLineId']?.toString() == line.lineId ||
                         s['lineId']?.toString() == line.lineId,
                );
            for (final m in matching) {
              final sn = m['serialNo']?.toString() ?? '';
              if (sn.isNotEmpty && !parsedSerials.contains(sn)) parsedSerials.add(sn);
            }
          }

          line.needsSerial.value = ld['serialNumber'] == true || item['serialNumber'] == true || parsedSerials.isNotEmpty;
          if (parsedSerials.isNotEmpty) {
            line.serialNumbers.assignAll(parsedSerials);
            line.rawSerialEntries.assignAll(
              parsedSerials.map((s) => SerialEntryData(type: SerialEntryType.single, from: s)).toList(),
            );
          }

          lineItems.add(line);
        }

        if (lineItems.isNotEmpty) {
          await Future.wait(
            lineItems.map((line) => fetchAvailableQtyForLine(line)),
          );
        }
      }
    } catch (e) {
      debugPrint('[GenerateStockTransferController] _fetchAndPopulate error: $e');
    }
  }

  @override
  void onClose() {
    reasonCtrl.dispose();
    remarksCtrl.dispose();
    clearLineItems();
    super.onClose();
  }

  // ── List Methods ──────────────────────────────────────────────────
  void onSearch(String val) {
    query.value = val;
  }

  void clearSearch() {
    query.value = '';
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  void resetFilters() {
    activeFilters.clear();
    refreshList();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
  }

  void applyFiltersAndSort({
    required Map<String, dynamic> filters,
    required String sortBy,
    required String sortOrder,
  }) {
    activeFilters.assignAll(filters);
    this.sortBy.value = sortBy;
    this.sortOrder.value = sortOrder;
    refreshList();
  }

  @override
  Future<PaginationResult<StnItem>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final result = await _repository.fetchStockTransferPage(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      searchQuery: query.value,
      filters: activeFilters.isNotEmpty ? activeFilters : {},
    );

    return PaginationResult(
      items: result.items,
      totalPages: result.totalPages,
      totalRecords: result.totalRecords,
    );
  }

  Future<void> fetchDetails(String id) async {
    isLoadingDetails.value = true;
    selectedItemDetails.value = null;
    detailsErrorMessage.value = '';
    try {
      final details = await _repository.fetchDetails(id);
      if (details != null) {
        selectedItemDetails.value = details;
      } else {
        detailsErrorMessage.value = 'Failed to load details. Item not found.';
      }
    } catch (e) {
      debugPrint('Error fetching STN details: $e');
      detailsErrorMessage.value = e.toString().replaceAll('Exception:', '').trim();
    } finally {
      isLoadingDetails.value = false;
    }
  }

  // ── Form Methods ──────────────────────────────────────────────────
  void addLineItem() => lineItems.add(StnLineItem());

  void removeLineItem(int index) {
    if (index < lineItems.length) {
      lineItems[index].dispose();
      lineItems.removeAt(index);
    }
  }

  Future<void> fetchAvailableQtyForLine(StnLineItem line) async {
    final stockStatusId = line.stockStatusId ?? '';
    final inventoryStatusId = line.inventoryStatusId ?? '';
    final locationId = fromLocationId.value;
    final storeId = fromStoreId.value;
    final itemId = line.itemId ?? '';

    if (stockStatusId.isEmpty || 
        inventoryStatusId.isEmpty ||
        locationId.isEmpty ||
        storeId.isEmpty ||
        itemId.isEmpty) {
      line.availableQtyCtrl.text = '0';
      return;
    }

    final qty = await _repository.fetchAvailableQty(
      stockStatusId: stockStatusId,
      inventoryStatusId: inventoryStatusId,
      locationId: locationId,
      storeId: storeId,
      itemId: itemId,
    );

    line.availableQtyCtrl.text = qty.toString();
  }

  Map<String, dynamic> _buildBody({required bool submit}) {
    final lines = <Map<String, dynamic>>[];
    for (var i = 0; i < lineItems.length; i++) {
      final l = lineItems[i];
      final req = int.tryParse(l.requestedQtyCtrl.text) ?? 0;
      final avl = int.tryParse(l.availableQtyCtrl.text) ?? 0;

      if (req > avl) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Request Qty ($req) cannot exceed Available Qty ($avl)',
          isError: true,
        );
        return {};
      }

      if (l.needsSerial.value && l.serialNumbers.length != req) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Please add $req serial number(s) (current: ${l.serialNumbers.length})',
          isError: true,
        );
        return {};
      }

      lines.add({
        'srNo': i + 1,
        if (l.lineId != null && l.lineId!.isNotEmpty) 'id': l.lineId,
        if (l.itemSubGroupId != null && l.itemSubGroupId!.isNotEmpty)
          'itemSubGroupId': l.itemSubGroupId,
        if (l.itemId != null && l.itemId!.isNotEmpty) 'itemId': l.itemId,
        if (l.stockStatusId != null && l.stockStatusId!.isNotEmpty)
          'stockStatusId': l.stockStatusId,
        if (l.inventoryStatusId != null && l.inventoryStatusId!.isNotEmpty)
          'inventoryStatusId': l.inventoryStatusId,
        'uom': l.uomCtrl.text.trim(),
        'availableQty': int.tryParse(l.availableQtyCtrl.text.trim()) ?? 0,
        'requestedQty': int.tryParse(l.requestedQtyCtrl.text.trim()) ?? 0,
        if (l.needsSerial.value) 'serialNo': l.serialNumbers,
      });
    }

    return {
      'stockTransferDate': (stockTransferDate.value ?? DateTime.now()).toUtc().toIso8601String(),
      'fromLocationId': fromLocationId.value,
      'fromStoreId': fromStoreId.value,
      'toLocationId': toLocationId.value,
      'toStoreId': toStoreId.value,
      'itemGroupId': itemGroupId.value,
      'reason': reasonCtrl.text.trim(),
      'remarks': remarksCtrl.text.trim(),
      'lines': lines,
      if (submit) 'submit': true,
    };
  }

  void _refreshStockTransferList() {
    refreshList();
    StnControllerUtils.refreshAllStnControllers();
  }

  Future<void> submit() async {
    if (stockTransferDate.value == null ||
        fromLocationId.value.isEmpty ||
        toLocationId.value.isEmpty ||
        fromStoreId.value.isEmpty ||
        toStoreId.value.isEmpty ||
        itemGroupId.value.isEmpty) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Validation Error', message: 'Please fill all required fields', isError: true);
      return;
    }
    if (fromLocationId.value == toLocationId.value) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Validation Error', message: 'From and To location cannot be the same', isError: true);
      return;
    }
    if (lineItems.isEmpty) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Validation Error', message: 'Please add at least one line item', isError: true);
      return;
    }

    isSubmitting.value = true;
    try {
      final body = _buildBody(submit: true);
      if (body.isEmpty) return;

      final result = await _repository.saveStockTransfer(
        requestBody: body,
        isEditMode: isEditMode,
        stnId: stnId.value.isNotEmpty ? stnId.value : null,
      );

      if (result.isSuccess) {
        SnackbarHelper.clearAll();
        Get.back();
        _refreshStockTransferList();
        SnackbarHelper.showSuccess(result.message);
      } else {
        SnackbarHelper.clearAll();
        showCommonDialog(title: 'Error', message: result.message, isError: true);
      }
    } catch (e) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Error', message: e.toString().replaceAll('Exception:', '').trim(), isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> saveAsDraft() async {
    if (stockTransferDate.value == null ||
        fromLocationId.value.isEmpty ||
        toLocationId.value.isEmpty ||
        fromStoreId.value.isEmpty ||
        toStoreId.value.isEmpty ||
        itemGroupId.value.isEmpty) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Validation Error', message: 'Please fill all required fields', isError: true);
      return;
    }
    if (fromLocationId.value == toLocationId.value) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Validation Error', message: 'From and To location cannot be the same', isError: true);
      return;
    }

    isSubmitting.value = true;
    try {
      final body = _buildBody(submit: false);
      if (body.isEmpty) return;

      final result = await _repository.saveStockTransfer(
        requestBody: body,
        isEditMode: isEditMode,
        stnId: stnId.value.isNotEmpty ? stnId.value : null,
      );

      if (result.isSuccess) {
        SnackbarHelper.clearAll();
        Get.back();
        _refreshStockTransferList();
        SnackbarHelper.showSuccess(result.message);
      } else {
        SnackbarHelper.clearAll();
        showCommonDialog(title: 'Error', message: result.message, isError: true);
      }
    } catch (e) {
      SnackbarHelper.clearAll();
      showCommonDialog(title: 'Error', message: e.toString().replaceAll('Exception:', '').trim(), isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }
}

/// Backwards compatibility alias
typedef StnFormController = GenerateStockTransferController;
