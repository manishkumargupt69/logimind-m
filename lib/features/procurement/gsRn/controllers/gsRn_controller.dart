import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/gsrn_model.dart';
import '../models/tyre_order_model.dart';
import '../repositories/gsrn_repository.dart';

class GsRnLineItem {
  final String uid;
  String? id;
  final RxnString itemSubGroupId = RxnString();
  final RxnString itemId = RxnString();
  final RxnString stockStatusId = RxnString();
  final RxnString inventoryStatusId = RxnString();

  final RxDouble gsrnQty = 0.0.obs;
  final TextEditingController gsrnQtyCtrl = TextEditingController();
  final TextEditingController gsrnRateCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController uomCtrl = TextEditingController();
  final TextEditingController gsrnUomCtrl = TextEditingController();
  final TextEditingController remarksCtrl = TextEditingController();
  final TextEditingController makeCtrl = TextEditingController();
  final TextEditingController itemCodeCtrl = TextEditingController();
  final TextEditingController itemDescriptionCtrl = TextEditingController();
  final TextEditingController serialNoCtrl = TextEditingController();
  final TextEditingController claimAmountCtrl = TextEditingController();
  final RxString tyreNumber = ''.obs;
  final RxBool isSelected = false.obs;
  final RxBool sameTyre = false.obs;
  double poQuantity = 0;
  double receivedQty = 0;
  double balanceQty = 0;

  final Rxn<TyreOrderLine> tyreOrderLine = Rxn<TyreOrderLine>();

  final RxBool needsSerial = false.obs;
  final RxList<String> serialNumbers = <String>[].obs;
  final RxList<SerialEntryData> rawSerialEntries = <SerialEntryData>[].obs;

  final RxBool isEditingStockStatus = false.obs;
  final RxBool isEditingInvStatus = false.obs;

  final RxMap<String, dynamic> selectedSubGroupData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedItemData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedStockStatusData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedInvStatusData = <String, dynamic>{}.obs;

  GsRnLineItem() : uid = UniqueKey().toString();

  void dispose() {
    gsrnQtyCtrl.dispose();
    gsrnRateCtrl.dispose();
    amountCtrl.dispose();
    uomCtrl.dispose();
    gsrnUomCtrl.dispose();
    remarksCtrl.dispose();
    makeCtrl.dispose();
    itemCodeCtrl.dispose();
    itemDescriptionCtrl.dispose();
    serialNoCtrl.dispose();
    claimAmountCtrl.dispose();
  }

  void calculateAmount() {
    final qtyStr = gsrnQtyCtrl.text.trim();
    final rateStr = gsrnRateCtrl.text.trim();

    if (qtyStr.isEmpty || rateStr.isEmpty) {
      amountCtrl.clear();
      return;
    }

    final qty = double.tryParse(qtyStr) ?? 0;
    final rate = double.tryParse(rateStr) ?? 0;
    double calculatedAmount = qty * rate;
    amountCtrl.text = calculatedAmount % 1 == 0 ? calculatedAmount.toInt().toString() : calculatedAmount.toStringAsFixed(2);
  }

  void resetItem() {
    itemId.value = null;
    selectedItemData.clear();
    itemCodeCtrl.clear();
    itemDescriptionCtrl.clear();
    uomCtrl.clear();
    gsrnUomCtrl.clear();
    needsSerial.value = false;
    serialNumbers.clear();
    rawSerialEntries.clear();
    tyreNumber.value = '';
    calculateAmount();
  }

  GsRnLineItem clone() {
    final newItem = GsRnLineItem();
    newItem.id = id;
    newItem.itemSubGroupId.value = itemSubGroupId.value;
    newItem.itemId.value = itemId.value;
    newItem.stockStatusId.value = stockStatusId.value;
    newItem.inventoryStatusId.value = inventoryStatusId.value;

    newItem.gsrnQty.value = gsrnQty.value;
    newItem.gsrnQtyCtrl.text = gsrnQtyCtrl.text;
    newItem.gsrnRateCtrl.text = gsrnRateCtrl.text;
    newItem.amountCtrl.text = amountCtrl.text;
    newItem.uomCtrl.text = uomCtrl.text;
    newItem.gsrnUomCtrl.text = gsrnUomCtrl.text;
    newItem.remarksCtrl.text = remarksCtrl.text;
    newItem.makeCtrl.text = makeCtrl.text;
    newItem.itemCodeCtrl.text = itemCodeCtrl.text;
    newItem.itemDescriptionCtrl.text = itemDescriptionCtrl.text;
    newItem.serialNoCtrl.text = serialNoCtrl.text;
    newItem.claimAmountCtrl.text = claimAmountCtrl.text;
    newItem.tyreNumber.value = tyreNumber.value;
    newItem.isSelected.value = isSelected.value;
    newItem.sameTyre.value = sameTyre.value;

    newItem.poQuantity = poQuantity;
    newItem.receivedQty = receivedQty;
    newItem.balanceQty = balanceQty;

    newItem.tyreOrderLine.value = tyreOrderLine.value;

    newItem.needsSerial.value = needsSerial.value;
    newItem.serialNumbers.assignAll(serialNumbers);
    newItem.rawSerialEntries.assignAll(rawSerialEntries);

    newItem.selectedSubGroupData.assignAll(Map<String, dynamic>.from(selectedSubGroupData));
    newItem.selectedItemData.assignAll(Map<String, dynamic>.from(selectedItemData));
    newItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(selectedStockStatusData));
    newItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(selectedInvStatusData));

    return newItem;
  }

  void resetSubGroup() {
    itemSubGroupId.value = null;
    selectedSubGroupData.clear();
    resetItem();
  }

  void resetAll() {
    resetSubGroup();
    gsrnQtyCtrl.clear();
    gsrnRateCtrl.clear();
    amountCtrl.clear();
    remarksCtrl.clear();
    makeCtrl.clear();
    gsrnQty.value = 0.0;
  }
}

class GsRnController extends GetxController with PaginationMixin<GSRNHeader> {
  final GsRnRepository _repository = Get.find<GsRnRepository>();

  final RxBool isPoAvailable = false.obs;
  final RxString gsrnTypeId = ''.obs;
  final RxMap<String, dynamic> selectedGsRnTypeData = <String, dynamic>{}.obs;
  final RxString poId = ''.obs;
  final RxString tyreOrderId = ''.obs;
  final RxString repairOrderId = ''.obs;
  final RxString vendorId = ''.obs;
  final RxString branchId = ''.obs;
  final RxString storeId = ''.obs;
  final RxString itemGroupId = ''.obs;
  final RxString gsrnBasisId = ''.obs;
  final Rx<DateTime?> gsrnDate = Rx(DateTime.now());
  final Rx<DateTime?> deliveryChallanDate = Rx(null);
  final Rx<DateTime?> invoiceDate = Rx(null);

  final TextEditingController deliveryChallanCtrl = TextEditingController();
  final TextEditingController invoiceCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();

  final RxBool isEditingVendor = false.obs;
  final RxBool isEditingItemGroup = false.obs;
  final RxBool isEditingBranch = false.obs;
  final RxBool isEditingStore = false.obs;
  final RxBool isEditingGsrnBasis = false.obs;

  final RxMap<String, dynamic> selectedPoData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedTyreOrderData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedRoData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedVendorData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedBranchData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedStoreData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedItemGroupData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedGsRnBasisData = <String, dynamic>{}.obs;

  final RxList<GsRnLineItem> lineItems = <GsRnLineItem>[].obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSubmittingFinal = false.obs;

  bool get isAnySubmitting => isSaving.value || isSubmittingFinal.value;

  final Rxn<Map<String, dynamic>> defaultInventoryStatus = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> defaultStockStatus = Rxn<Map<String, dynamic>>();

  bool get isFormValid {
    final gsrnType = selectedGsRnTypeData['codeValue'];
    final isRemouldOrClaim = gsrnType == 'Remould' || gsrnType == 'Claim';
    final isRo = gsrnType == 'RO';

    if (isPoAvailable.value && poId.value.isEmpty) return false;
    if (isRemouldOrClaim && tyreOrderId.value.isEmpty) return false;
    if (isRo && repairOrderId.value.isEmpty) return false;

    if (gsrnTypeId.value.isEmpty) return false;
    if (vendorId.value.isEmpty) return false;
    if (itemGroupId.value.isEmpty) return false;
    if (branchId.value.isEmpty) return false;
    if (storeId.value.isEmpty) return false;
    if (gsrnDate.value == null) return false;
    if (gsrnBasisId.value.isEmpty) return false;

    if (lineItems.isEmpty) return false;

    final activeItems = gsrnType == 'Claim' ? lineItems.where((item) => item.isSelected.value).toList() : lineItems;

    if (gsrnType == 'Claim' && activeItems.isEmpty) return false;

    for (var lineItem in activeItems) {
      if ((lineItem.itemId.value ?? '').isEmpty) return false;
      if ((lineItem.itemSubGroupId.value ?? '').isEmpty) return false;
      if ((lineItem.stockStatusId.value ?? '').isEmpty) return false;
      if ((lineItem.inventoryStatusId.value ?? '').isEmpty) return false;

      final qty = double.tryParse(lineItem.gsrnQtyCtrl.text) ?? 0;
      if (qty <= 0) return false;

      if (gsrnType == 'Claim') {
        if (lineItem.claimAmountCtrl.text.trim().isEmpty) return false;
        if (lineItem.serialNumbers.isEmpty) return false;
      } else {
        if (lineItem.gsrnRateCtrl.text.trim().isEmpty) return false;
        if (lineItem.needsSerial.value == true) {
          if (lineItem.serialNumbers.length != qty.toInt()) return false;
        }
      }
    }
    return true;
  }

  final Rxn<GSRNHeader> selectedItemDetails = Rxn<GSRNHeader>();
  final RxBool isLoadingDetails = false.obs;
  final RxString editId = ''.obs;
  final RxString currentStatus = ''.obs;
  bool get isEditMode => editId.value.isNotEmpty;

  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxString selectedGsrnId = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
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

  void onItemGroupChanged(String? groupId, dynamic groupData) {
    if (itemGroupId.value == groupId) return;
    itemGroupId.value = groupId ?? '';
    if (groupData != null) {
      selectedItemGroupData.assignAll(Map<String, dynamic>.from(groupData));
    } else {
      selectedItemGroupData.clear();
    }

    for (var lineItem in lineItems) {
      lineItem.dispose();
    }
    lineItems.clear();
  }

  void onBranchChanged(String? selectedBranchId, dynamic branchData) {
    if (branchId.value == selectedBranchId) return;
    branchId.value = selectedBranchId ?? '';
    if (branchData != null) {
      selectedBranchData.assignAll(Map<String, dynamic>.from(branchData));
    } else {
      selectedBranchData.clear();
    }

    storeId.value = '';
    selectedStoreData.clear();
  }

  @override
  void onInit() {
    super.onInit();
    refreshList();
  }

  Future<void> fetchDefaultInventoryStatus() async {
    final type = selectedGsRnTypeData['codeValue'];
    final isRemouldOrClaim = type == 'Remould' || type == 'Claim';
    try {
      final result = await _repository.fetchDefaultInventoryStatus(
        isRemouldOrClaim: isRemouldOrClaim,
      );
      if (result != null) {
        defaultInventoryStatus.value = result;
        for (var lineItem in lineItems) {
          lineItem.inventoryStatusId.value = result['id'];
          lineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(result));
        }
        lineItems.refresh();
      } else {
        debugPrint("Inventory Status API returned empty data list");
      }
    } catch (e) {
      debugPrint("Error fetching default inventory status: $e");
      showCommonDialog(title: "Error", message: "Something went wrong while fetching inventory status: $e", isError: true);
    }
  }

  Future<void> fetchDefaultStockStatus() async {
    try {
      final result = await _repository.fetchDefaultStockStatus();
      if (result != null) {
        defaultStockStatus.value = result;
        for (var lineItem in lineItems) {
          lineItem.stockStatusId.value = result['id'];
          lineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(result));
        }
        lineItems.refresh();
      }
    } catch (e) {
      debugPrint("Error fetching default stock status: $e");
      showCommonDialog(title: "Error", message: "Something went wrong while fetching stock status: $e", isError: true);
    }
  }

  @override
  Future<PaginationResult<GSRNHeader>> fetchPage({
    required int page,
    required int limit,
  }) async {
    return _repository.fetchGsrnPage(
      page: page,
      limit: limit,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      filters: activeFilters,
      searchQuery: searchQuery.value,
    );
  }

  Future<void> fetchGsrn({bool resetPage = false}) async {
    if (resetPage) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  Future<void> fetchDetails(String gsrnId) async {
    isLoadingDetails.value = true;
    selectedItemDetails.value = null;
    try {
      final result = await _repository.fetchDetails(gsrnId);
      if (result != null) {
        selectedItemDetails.value = result;
      } else {
        showCommonDialog(title: "Error", message: "Failed to load details", isError: true);
      }
    } catch (e) {
      debugPrint('Error: $e');
      showCommonDialog(title: "Error", message: "Something went wrong: $e", isError: true);
    } finally {
      isLoadingDetails.value = false;
    }
  }

  void onPoSelected(dynamic poData) {
    if (defaultInventoryStatus.value == null) fetchDefaultInventoryStatus();
    if (defaultStockStatus.value == null) fetchDefaultStockStatus();
    if (poData == null) return;
    if (poData is String) {
      poId.value = poData;
      return;
    }
    poId.value = poData['id'] ?? '';
    selectedPoData.assignAll(Map<String, dynamic>.from(poData));

    vendorId.value = poData['vendorId'] ?? '';
    if (poData['vendor'] != null) {
      selectedVendorData.assignAll(Map<String, dynamic>.from(poData['vendor']));
    }

    itemGroupId.value = poData['itemGroupId'] ?? '';
    if (poData['itemGroup'] != null) {
      selectedItemGroupData.assignAll(Map<String, dynamic>.from(poData['itemGroup']));
    }

    final poBranchId = poData['branchId'] ?? poData['branch']?['id'];
    if (poBranchId != null && poBranchId.toString().isNotEmpty) {
      branchId.value = poBranchId.toString();
      selectedBranchData.assignAll(poData['branch'] is Map ? Map<String, dynamic>.from(poData['branch']) : {});
    }

    storeId.value = poData['deliveryStoreId'] ?? '';
    if (poData['deliveryStore'] != null) {
      selectedStoreData.assignAll(Map<String, dynamic>.from(poData['deliveryStore']));
    } else if (poData['store'] != null) {
      selectedStoreData.assignAll(Map<String, dynamic>.from(poData['store']));
    }

    final poDetails = poData['PODetails'] as List?;
    if (poDetails != null) {
      lineItems.clear();
      for (var detailJson in poDetails) {
        final newLineItem = GsRnLineItem();
        newLineItem.itemSubGroupId.value = detailJson['itemSubGroupId'];
        if (detailJson['itemSubGroup'] != null) {
          newLineItem.selectedSubGroupData.assignAll(Map<String, dynamic>.from(detailJson['itemSubGroup']));
        }

        if (detailJson['item'] != null) {
          newLineItem.selectedItemData.assignAll(Map<String, dynamic>.from(detailJson['item']));
          newLineItem.needsSerial.value = detailJson['item']['serialNumber'] ?? false;
        }

        newLineItem.itemId.value = detailJson['itemId'];
        newLineItem.itemCodeCtrl.text = detailJson['itemCode'] ?? '';
        newLineItem.itemDescriptionCtrl.text = detailJson['itemName'] ?? '';
        newLineItem.makeCtrl.text = detailJson['make'] ?? '';
        newLineItem.poQuantity = (detailJson['orderedQuantity'] ?? 0).toDouble();
        newLineItem.receivedQty = (detailJson['receivedQuantity'] ?? 0).toDouble();
        newLineItem.balanceQty = (detailJson['balanceQuantity'] ?? 0).toDouble();
        newLineItem.uomCtrl.text = detailJson['Uom'] ?? '';
        newLineItem.gsrnUomCtrl.text = detailJson['Uom'] ?? '';
        double unitRate = (detailJson['unitRate'] ?? 0).toDouble();
        newLineItem.gsrnRateCtrl.text = unitRate % 1 == 0 ? unitRate.toInt().toString() : unitRate.toString();
        newLineItem.gsrnQtyCtrl.text = newLineItem.balanceQty % 1 == 0 ? newLineItem.balanceQty.toInt().toString() : newLineItem.balanceQty.toString();
        newLineItem.gsrnQty.value = newLineItem.balanceQty;

        if (defaultInventoryStatus.value != null) {
          newLineItem.inventoryStatusId.value = defaultInventoryStatus.value!['id'];
          newLineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(defaultInventoryStatus.value!));
        }

        if (defaultStockStatus.value != null) {
          newLineItem.stockStatusId.value = defaultStockStatus.value!['id'];
          newLineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(defaultStockStatus.value!));
        }

        newLineItem.calculateAmount();
        lineItems.add(newLineItem);
      }
      lineItems.refresh();
    }
  }

  void onTyreOrderSelected(dynamic orderData) async {
    if (defaultInventoryStatus.value == null) await fetchDefaultInventoryStatus();
    if (defaultStockStatus.value == null) await fetchDefaultStockStatus();
    if (orderData == null) return;
    final id = orderData is String ? orderData : orderData['id'] ?? '';
    if (id.isEmpty) return;

    isLoadingDetails.value = true;
    try {
      final details = await _repository.fetchTyreOrderDetails(id);
      if (details != null) {
          tyreOrderId.value = details.id;
          selectedTyreOrderData.assignAll({"id": details.id, "billNo": details.billNo});

          vendorId.value = details.vendorId;
          selectedVendorData.assignAll({"id": details.vendor.id, "nameCode": details.vendor.name});

          branchId.value = details.locationId;
          selectedBranchData.assignAll({"id": details.location.id, "nameCode": details.location.name});

          storeId.value = details.storeId;
          selectedStoreData.assignAll({"id": details.store.id, "storeName": details.store.name});

          if (details.tyres.isNotEmpty) {
            lineItems.clear();
            for (var entry in details.tyres) {
              final tyre = entry.tyre;

              final newLineItem = GsRnLineItem();
              newLineItem.tyreOrderLine.value = entry;
              newLineItem.tyreNumber.value = tyre.tyreNumber;

              if (tyre.itemGroup != null) {
                if (lineItems.isEmpty) {
                  itemGroupId.value = tyre.itemGroup!.id;
                  selectedItemGroupData.assignAll({"id": tyre.itemGroup!.id, "nameCode": tyre.itemGroup!.name});
                }
              }

              if (tyre.itemSubGroup != null) {
                newLineItem.itemSubGroupId.value = tyre.itemSubGroup!.id;
                newLineItem.selectedSubGroupData.assignAll({"id": tyre.itemSubGroup!.id, "nameCode": tyre.itemSubGroup!.name});
              }

              newLineItem.itemId.value = tyre.itemMasterId;
              newLineItem.itemCodeCtrl.text = tyre.itemCode;
              newLineItem.selectedItemData.assignAll({
                "id": tyre.itemMasterId,
                "itemCode": tyre.itemCode,
                "nameCode": tyre.itemCode
              });

              newLineItem.itemDescriptionCtrl.text = tyre.itemName.isNotEmpty
                  ? tyre.itemName
                  : "${tyre.tyreNumber} - ${tyre.make} ${tyre.model}";
              newLineItem.uomCtrl.text = tyre.uom ;
              newLineItem.gsrnUomCtrl.text = tyre.uom;
              newLineItem.gsrnQtyCtrl.text = "1";
              newLineItem.gsrnQty.value = 1.0;

              final isClaim = selectedGsRnTypeData['codeValue'] == 'Claim';
              if (isClaim) {
                newLineItem.isSelected.value = true;
                newLineItem.claimAmountCtrl.text = (entry.claimAmount ?? 0).toString();
              }

              if (entry.saleAmount != null && entry.saleAmount! > 0) {
                newLineItem.gsrnRateCtrl.text = entry.saleAmount.toString();
              } else {
                newLineItem.gsrnRateCtrl.text = "0";
              }

              newLineItem.remarksCtrl.text = entry.remarks ?? '';

              if (defaultInventoryStatus.value != null) {
                newLineItem.inventoryStatusId.value = defaultInventoryStatus.value!['id'];
                newLineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(defaultInventoryStatus.value!));
              }
              if (defaultStockStatus.value != null) {
                newLineItem.stockStatusId.value = defaultStockStatus.value!['id'];
                newLineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(defaultStockStatus.value!));
              }

              newLineItem.calculateAmount();
              lineItems.add(newLineItem);
            }
            lineItems.refresh();
          }
      } else {
        showCommonDialog(title: "Error", message: "Failed to fetch tyre order details", isError: true);
      }
    } catch (e) {
      debugPrint("Error fetching tyre order details: $e");
      showCommonDialog(title: "Error", message: "Something went wrong: $e", isError: true);
    } finally {
      isLoadingDetails.value = false;
    }
  }

  void onRoSelected(dynamic roData) async {
    if (defaultInventoryStatus.value == null) await fetchDefaultInventoryStatus();
    if (defaultStockStatus.value == null) await fetchDefaultStockStatus();
    if (roData == null) return;

    final id = roData is String ? roData : roData['id'] ?? '';
    if (id.isEmpty) return;

    isLoadingDetails.value = true;
    try {
      final dataMap = await _repository.fetchRepairOrderDetails(id);
      if (dataMap != null) {
          repairOrderId.value = dataMap['id'] ?? '';
          selectedRoData.assignAll(Map<String, dynamic>.from(dataMap));

          vendorId.value = dataMap['vendorId'] ?? dataMap['vendor']?['id'] ?? '';
          if (dataMap['vendor'] != null) {
            selectedVendorData.assignAll(Map<String, dynamic>.from(dataMap['vendor']));
          }

          branchId.value = dataMap['locationId'] ?? dataMap['location']?['id'] ?? '';
          if (dataMap['location'] != null) {
            selectedBranchData.assignAll(Map<String, dynamic>.from(dataMap['location']));
          }

          storeId.value = dataMap['storeId'] ?? dataMap['store']?['id'] ?? '';
          if (dataMap['store'] != null) {
            selectedStoreData.assignAll(Map<String, dynamic>.from(dataMap['store']));
          }

          final roItems = dataMap['repairOrderItems'] as List?;
          final roSerials = dataMap['repairOrderSerials'] as List?;

          if (roItems != null) {
            lineItems.clear();
            for (var itemJson in roItems) {
              final newLineItem = GsRnLineItem();
              final itemInfo = itemJson['item'];

              if (itemInfo != null) {
                if (lineItems.isEmpty) {
                  final group = itemInfo['itemGroup'];
                  itemGroupId.value = group?['id'] ?? '';
                  selectedItemGroupData.assignAll({
                    "id": itemGroupId.value,
                    "nameCode": group?['itemGroupName'] ?? "--"
                  });
                }

                newLineItem.itemId.value = itemInfo['id'];
                newLineItem.itemCodeCtrl.text = itemInfo['itemCode'] ?? '';
                newLineItem.selectedItemData.assignAll(Map<String, dynamic>.from(itemInfo));
                newLineItem.itemSubGroupId.value = itemInfo['itemSubGroupId'];
                newLineItem.needsSerial.value = itemInfo['serialNumber'] ?? false;
              }

              newLineItem.itemDescriptionCtrl.text = itemJson['itemName'] ?? '';
              newLineItem.uomCtrl.text = itemJson['uom'] ?? '';
              newLineItem.gsrnUomCtrl.text = itemJson['uom'] ?? '';
              newLineItem.remarksCtrl.text = itemJson['remark'] ?? '';

              double balQty = (itemJson['dispatchQty'] ?? 0).toDouble() - (itemJson['receivedQty'] ?? 0).toDouble();
              newLineItem.gsrnQtyCtrl.text = balQty % 1 == 0 ? balQty.toInt().toString() : balQty.toString();
              newLineItem.gsrnQty.value = balQty;
              newLineItem.balanceQty = balQty;
              newLineItem.receivedQty = (itemJson['receivedQty'] ?? 0).toDouble();
              newLineItem.poQuantity = (itemJson['plannedQty'] ?? 0).toDouble();

              if (roSerials != null && roSerials.isNotEmpty) {
                newLineItem.serialNumbers.assignAll(roSerials.map((s) => s['serialNo'].toString()).toList());
                newLineItem.rawSerialEntries.assignAll(roSerials.map((s) => SerialEntryData(type: SerialEntryType.single, from: s['serialNo'].toString())).toList());
              }

              if (defaultInventoryStatus.value != null) {
                newLineItem.inventoryStatusId.value = defaultInventoryStatus.value!['id'];
                newLineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(defaultInventoryStatus.value!));
              }
              if (defaultStockStatus.value != null) {
                newLineItem.stockStatusId.value = defaultStockStatus.value!['id'];
                newLineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(defaultStockStatus.value!));
              }

              newLineItem.calculateAmount();
              lineItems.add(newLineItem);
            }
            lineItems.refresh();
          }
      } else {
        showCommonDialog(title: "Error", message: "Failed to fetch RO details", isError: true);
      }
    } catch (e) {
      debugPrint("Error fetching RO details: $e");
      showCommonDialog(title: "Error", message: "Something went wrong: $e", isError: true);
    } finally {
      isLoadingDetails.value = false;
    }
  }

  void addLine() {
    if (defaultInventoryStatus.value == null) fetchDefaultInventoryStatus();
    if (defaultStockStatus.value == null) fetchDefaultStockStatus();
    final newLineItem = GsRnLineItem();
    if (defaultInventoryStatus.value != null) {
      newLineItem.inventoryStatusId.value = defaultInventoryStatus.value!['id'];
      newLineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(defaultInventoryStatus.value!));
    }
    if (defaultStockStatus.value != null) {
      newLineItem.stockStatusId.value = defaultStockStatus.value!['id'];
      newLineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(defaultStockStatus.value!));
    }
    lineItems.add(newLineItem);
  }

  void removeLine(int itemLineIndex) {
    lineItems[itemLineIndex].dispose();
    lineItems.removeAt(itemLineIndex);
  }

  Future<void> submit({bool isFinal = true}) async {
    if (isAnySubmitting) return;

    if (gsrnTypeId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select GSRN Type", isError: true);
      return;
    }
    if (isPoAvailable.value && poId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select PO Number", isError: true);
      return;
    }
    final gsrnType = selectedGsRnTypeData['codeValue'];
    if ((gsrnType == 'Remould' || gsrnType == 'Claim') && tyreOrderId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Tyre Order", isError: true);
      return;
    }
    if (gsrnType == 'RO' && repairOrderId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Repair Order", isError: true);
      return;
    }
    if (vendorId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Vendor", isError: true);
      return;
    }
    if (itemGroupId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Item Group", isError: true);
      return;
    }
    if (branchId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Branch", isError: true);
      return;
    }
    if (storeId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select Store", isError: true);
      return;
    }
    if (gsrnBasisId.value.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please select GSRN Basis", isError: true);
      return;
    }
    if (gsrnDate.value == null) {
      showCommonDialog(title: "Validation Error", message: "Please select GSRN Date", isError: true);
      return;
    }

    if (lineItems.isEmpty) {
      showCommonDialog(title: "Validation Error", message: "Please add at least one line item", isError: true);
      return;
    }

    for (int i = 0; i < lineItems.length; i++) {
      final lineItem = lineItems[i];
      final itemLabel = "Item #${i + 1}";

      if ((lineItem.itemId.value ?? '').isEmpty) {
        showCommonDialog(title: "Validation Error", message: "Please select an item for $itemLabel", isError: true);
        return;
      }

      final qty = double.tryParse(lineItem.gsrnQtyCtrl.text) ?? 0;
      if (qty <= 0) {
        showCommonDialog(title: "Validation Error", message: "Please enter a valid GSRN Quantity for $itemLabel", isError: true);
        return;
      }

      if (gsrnType != 'Claim' && lineItem.gsrnRateCtrl.text.trim().isEmpty) {
        showCommonDialog(title: "Validation Error", message: "Please enter GSRN Rate for $itemLabel", isError: true);
        return;
      }

      if ((lineItem.stockStatusId.value ?? '').isEmpty) {
        showCommonDialog(title: "Validation Error", message: "Please select Stock Status for $itemLabel", isError: true);
        return;
      }
      if ((lineItem.inventoryStatusId.value ?? '').isEmpty) {
        showCommonDialog(title: "Validation Error", message: "Please select Inventory Status for $itemLabel", isError: true);
        return;
      }

      if (gsrnType == 'Claim') {
        if (lineItem.serialNumbers.isEmpty) {
          showCommonDialog(title: "Validation Error", message: "Please enter Serial Number for $itemLabel", isError: true);
          return;
        }
        if (lineItem.claimAmountCtrl.text.trim().isEmpty) {
          showCommonDialog(title: "Validation Error", message: "Please enter Claim Amount for $itemLabel", isError: true);
          return;
        }
      } else if (lineItem.needsSerial.value == true) {
        if (lineItem.serialNumbers.length != qty.toInt()) {
          showCommonDialog(title: "Validation Error", message: "Please add all required serial numbers for $itemLabel", isError: true);
          return;
        }
      }
    }

    if (isFinal) {
      isSubmittingFinal.value = true;
    } else {
      isSaving.value = true;
    }
    isSubmitting.value = true;
    try {
      final gsrnTypeCode = selectedGsRnTypeData['codeValue'];
      final isRemould = gsrnTypeCode == 'Remould';
      final isClaim = gsrnTypeCode == 'Claim';
      final isRo = gsrnTypeCode == 'RO';

      final activeLineItems = isClaim ? lineItems.where((item) => item.isSelected.value).toList() : lineItems;

      if (activeLineItems.isEmpty && (isRemould || isClaim || isRo || isPoAvailable.value)) {
        showCommonDialog(title: "Validation Error", message: "Please select at least one item", isError: true);
        isSubmitting.value = false;
        isSaving.value = false;
        isSubmittingFinal.value = false;
        return;
      }

      final lineItemsPayload = activeLineItems.asMap().entries.map((entry) {
        final index = entry.key;
        final lineItem = entry.value;
        final tyre = lineItem.tyreOrderLine.value?.tyre;
        final srNo = index + 1;
        final gsrnQtyValue = double.tryParse(lineItem.gsrnQtyCtrl.text) ?? 0;

        return {
          if (lineItem.id != null) "id": lineItem.id,
          "srNo": srNo,
          "itemId": lineItem.itemId.value,
          if (!isClaim && !isRo) "itemLabel": lineItem.selectedItemData['nameCode'] ?? "",
          "itemCode": lineItem.itemCodeCtrl.text,
          "itemSubGroupId": lineItem.itemSubGroupId.value,
          "itemGroupId": (isRemould || isClaim || isRo)
              ? (lineItem.selectedItemData['itemGroup']?['id'] ?? itemGroupId.value)
              : itemGroupId.value,
          "itemDescription": lineItem.itemDescriptionCtrl.text,
          if (!isClaim && !isRo) "make": lineItem.makeCtrl.text,
          if (isRemould || isClaim) ...{
            "tyreId": tyre?.id,
            "sameTyre": isClaim ? lineItem.sameTyre.value : false,
            "poUom": tyre?.uom ?? lineItem.uomCtrl.text,
            "poQuantity": 1,
            "receivedQty": 1,
            "balanceQty": 0,
            "claimAmount": isClaim ? (double.tryParse(lineItem.claimAmountCtrl.text) ?? 0) : 0,
            "serialNo": lineItem.serialNumbers,
          } else if (isRo) ...{
            "poQuantity": lineItem.poQuantity,
            "receivedQty": lineItem.receivedQty + gsrnQtyValue,
            "balanceQty": lineItem.balanceQty - gsrnQtyValue,
            "poUom": lineItem.uomCtrl.text,
            "serialNo": lineItem.serialNumbers,
          } else ...{
            "poQuantity": lineItem.poQuantity,
            "receivedQty": lineItem.receivedQty,
            "balanceQty": lineItem.balanceQty,
            "poUom": lineItem.uomCtrl.text,
            "serialNo": lineItem.serialNumbers,
          },
          "gsrnQty": gsrnQtyValue,
          "gsrnUom": lineItem.gsrnUomCtrl.text,
          "gsrnRate": isClaim ? 0 : (double.tryParse(lineItem.gsrnRateCtrl.text) ?? 0),
          "amount": isClaim ? 0 : (double.tryParse(lineItem.amountCtrl.text) ?? 0),
          "itemStatusId": lineItem.stockStatusId.value,
          "invStatusId": lineItem.inventoryStatusId.value,
          "remarks": lineItem.remarksCtrl.text,
        };
      }).toList();

      final requestBody = {
        "gsrnTypeId": gsrnTypeId.value,
        "isPo": isPoAvailable.value,
        "poId": isPoAvailable.value ? poId.value : null,
        "tyreOrderId": (isRemould || isClaim) ? tyreOrderId.value : null,
        "repairOrderId": isRo ? repairOrderId.value : null,
        "vendorId": vendorId.value,
        "branchId": branchId.value,
        "storeId": storeId.value,
        "itemGroupId": itemGroupId.value,
        "gsrnDate": _formatDate(gsrnDate.value),
        "gsrnBasisId": gsrnBasisId.value,
        "deliveryChallan": deliveryChallanCtrl.text,
        "deliveryChallanDate": _formatDate(deliveryChallanDate.value),
        "invoice": invoiceCtrl.text,
        "invoiceDate": _formatDate(invoiceDate.value),
        "description": descriptionCtrl.text,
        "gsrnDetails": lineItemsPayload,
        "submit": isFinal
      };

      final result = await _repository.submitGsrn(
        requestBody: requestBody,
        isEditMode: isEditMode,
        editId: editId.value,
      );

      if (result.isSuccess) {
        Get.back();
        fetchGsrn(resetPage: true);
        SnackbarHelper.clearAll();
        SnackbarHelper.showSuccess(result.message);
      } else {
        showCommonDialog(title: "Error", message: result.message, isError: true);
      }
    } catch (e) {
      showCommonDialog(title: "Error", message: "Something went wrong: $e", isError: true);
    } finally {
      isSubmitting.value = false;
      isSaving.value = false;
      isSubmittingFinal.value = false;
    }
  }

  void initEdit(GSRNHeader gsrnItem) {
    editId.value = gsrnItem.id;
    currentStatus.value = gsrnItem.status;
    isPoAvailable.value = gsrnItem.isPo;

    gsrnTypeId.value = gsrnItem.gsrnTypeId;
    selectedGsRnTypeData.assignAll({
      "id": gsrnItem.gsrnTypeId,
      "codeValue": gsrnItem.gsrnType,
    });

    poId.value = gsrnItem.poId ?? '';
    tyreOrderId.value = gsrnItem.id; // Or mapping from model if available
    vendorId.value = gsrnItem.vendorId;
    branchId.value = gsrnItem.branchId;
    storeId.value = gsrnItem.storeId;
    itemGroupId.value = gsrnItem.itemGroupId;
    gsrnBasisId.value = gsrnItem.gsrnBasisId;

    try { gsrnDate.value = DateTime.parse(gsrnItem.gsrnDate); } catch (_) {}
    deliveryChallanCtrl.text = gsrnItem.deliveryChallan;
    if (gsrnItem.deliveryChallanDate != null) {
      try { deliveryChallanDate.value = DateTime.parse(gsrnItem.deliveryChallanDate!); } catch (_) {}
    }
    invoiceCtrl.text = gsrnItem.invoice;
    if (gsrnItem.invoiceDate != null) {
      try { invoiceDate.value = DateTime.parse(gsrnItem.invoiceDate!); } catch (_) {}
    }
    descriptionCtrl.text = gsrnItem.description;

    if (gsrnItem.isPo && gsrnItem.poId != null) {
      selectedPoData.assignAll({"id": gsrnItem.poId, "poNumber": gsrnItem.poNumber});
    }
    selectedVendorData.assignAll({"id": gsrnItem.vendorId, "nameCode": gsrnItem.vendorNameCode});
    selectedBranchData.assignAll({"id": gsrnItem.branchId, "nameCode": gsrnItem.branchNameCode});
    selectedStoreData.assignAll({"id": gsrnItem.storeId, "storeName": gsrnItem.storeName});
    selectedItemGroupData.assignAll({"id": gsrnItem.itemGroupId, "nameCode": gsrnItem.itemGroupNameCode});
    selectedGsRnBasisData.assignAll({"id": gsrnItem.gsrnBasisId, "codeValue": gsrnItem.gsrnBasis});

    lineItems.assignAll(gsrnItem.details.map((detail) {
      final lineItem = GsRnLineItem();
      lineItem.id = detail.id;
      lineItem.itemSubGroupId.value = detail.itemSubGroupId;
      lineItem.selectedSubGroupData.assignAll({"id": detail.itemSubGroupId, "nameCode": detail.itemSubGroupNameCode});
      lineItem.itemId.value = detail.itemId;
      lineItem.selectedItemData.assignAll({"id": detail.itemId, "nameCode": detail.itemNameCode, "itemCode": detail.itemCode, "description": detail.itemDescription, "uom": detail.poUom});
      lineItem.itemCodeCtrl.text = detail.itemCode;
      lineItem.itemDescriptionCtrl.text = detail.itemDescription;
      lineItem.poQuantity = detail.poQuantity;
      lineItem.receivedQty = detail.receivedQty;
      lineItem.balanceQty = detail.balanceQty;
      lineItem.gsrnQty.value = detail.gsrnQty;
      lineItem.gsrnQtyCtrl.text = detail.gsrnQty % 1 == 0 ? detail.gsrnQty.toInt().toString() : detail.gsrnQty.toString();
      lineItem.gsrnRateCtrl.text = detail.gsrnRate % 1 == 0 ? detail.gsrnRate.toInt().toString() : detail.gsrnRate.toString();
      lineItem.amountCtrl.text = detail.amount % 1 == 0 ? detail.amount.toInt().toString() : detail.amount.toString();
      lineItem.gsrnUomCtrl.text = detail.gsrnUom;
      lineItem.uomCtrl.text = detail.poUom;
      lineItem.stockStatusId.value = detail.stockStatusId;
      lineItem.selectedStockStatusData.assignAll({"id": detail.stockStatusId, "status": detail.stockStatus});
      lineItem.inventoryStatusId.value = detail.invStatusId;
      lineItem.selectedInvStatusData.assignAll({"id": detail.invStatusId, "status": detail.invStatus});
      lineItem.remarksCtrl.text = detail.remarks;
      lineItem.makeCtrl.text = detail.make;
      lineItem.needsSerial.value = detail.needsSerial;
      lineItem.serialNumbers.assignAll(detail.serialNumbers);
      lineItem.tyreNumber.value = detail.tyreNumber;

      lineItem.rawSerialEntries.assignAll(detail.serialNumbers.map((s) =>
          SerialEntryData(type: SerialEntryType.single, from: s)
      ).toList());


      return lineItem;
    }).toList());
  }

  void resetForm() {
    editId.value = '';
    currentStatus.value = '';
    isPoAvailable.value = false;
    gsrnTypeId.value = '';
    selectedGsRnTypeData.clear();
    poId.value = '';
    tyreOrderId.value = '';
    repairOrderId.value = '';
    vendorId.value = '';
    branchId.value = '';
    storeId.value = '';
    itemGroupId.value = '';
    gsrnBasisId.value = '';
    gsrnDate.value = DateTime.now();
    deliveryChallanDate.value = null;
    invoiceDate.value = null;
    deliveryChallanCtrl.clear();
    invoiceCtrl.clear();
    descriptionCtrl.clear();
    selectedPoData.clear();
    selectedTyreOrderData.clear();
    selectedRoData.clear();
    selectedVendorData.clear();
    selectedBranchData.clear();
    selectedStoreData.clear();
    selectedItemGroupData.clear();
    selectedGsRnBasisData.clear();

    for (var lineItem in lineItems) {
      lineItem.serialNumbers.clear();
      lineItem.rawSerialEntries.clear();
      lineItem.dispose();
    }
    lineItems.clear();
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return date.toUtc().toIso8601String();
  }
}
