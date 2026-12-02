import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/utils/stn_controller_utils.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/repository/dispatch_stn_repository.dart';

class DispatchDialogController extends GetxController {
  final DispatchStnRepository _repository;

  DispatchDialogController({DispatchStnRepository? repository})
      : _repository = repository ?? DispatchStnRepository();

  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final Rxn<StnItem> stnItem = Rxn<StnItem>();

  final Rx<DateTime> dispatchDate = DateTime.now().obs;
  late final TextEditingController dateController;

  final RxList<TextEditingController> dispatchQtyCtrls = <TextEditingController>[].obs;
  final RxList<List<String>> lineSerials = <List<String>>[].obs;
  final RxList<List<SerialEntryData>> lineRawSerialEntries = <List<SerialEntryData>>[].obs;

  final RxList<String?> lineStockStatusIds = <String?>[].obs;
  final RxList<String?> lineStockStatusLabels = <String?>[].obs;
  final RxList<String?> lineInventoryStatusIds = <String?>[].obs;
  final RxList<String?> lineInventoryStatusLabels = <String?>[].obs;
  final RxList<int> lineAvailableQtys = <int>[].obs;
  final RxList<bool> isFetchingQty = <bool>[].obs;

  String? stnId;

  @override
  void onInit() {
    super.onInit();
    dateController = TextEditingController(
      text: DateFormat('dd-MMM-yyyy').format(dispatchDate.value),
    );
  }

  void updateDate(DateTime date) {
    dispatchDate.value = date;
    dateController.text = DateFormat('dd-MMM-yyyy').format(date);
  }

  void _disposeLineControllers() {
    for (final ctrl in dispatchQtyCtrls) {
      ctrl.dispose();
    }
    dispatchQtyCtrls.clear();
  }

  @override
  void onClose() {
    dateController.dispose();
    _disposeLineControllers();
    super.onClose();
  }

  Future<void> fetchDetails(String targetStnId) async {
    stnId = targetStnId;
    isLoading.value = true;
    try {
      final details = await _repository.fetchDetails(targetStnId);
      if (details != null) {
        stnItem.value = details;
        _disposeLineControllers();
        lineSerials.clear();
        lineRawSerialEntries.clear();
        lineStockStatusIds.clear();
        lineStockStatusLabels.clear();
        lineInventoryStatusIds.clear();
        lineInventoryStatusLabels.clear();
        lineAvailableQtys.clear();
        isFetchingQty.clear();

        for (final line in details.lines) {
          final ctrl = TextEditingController(
            text: line.requestedQty.toString(),
          );
          dispatchQtyCtrls.add(ctrl);

          lineStockStatusIds.add(line.stockStatusId);
          lineStockStatusLabels.add(line.stockStatus);
          lineInventoryStatusIds.add(line.inventoryStatusId);
          lineInventoryStatusLabels.add(line.inventoryStatus);
          lineAvailableQtys.add(line.availableQty);
          isFetchingQty.add(false);

          lineSerials.add(<String>[]);
          lineRawSerialEntries.add(<SerialEntryData>[]);
        }
      }
      isLoading.value = false;

      // Fetch Real-time On-Hand Available Qty for all lines
      if (details != null && details.lines.isNotEmpty) {
        for (var i = 0; i < details.lines.length; i++) {
          fetchAvailableQtyForLine(i);
        }
      }
    } catch (e) {
      debugPrint('[DispatchDialogController] Error fetching details: $e');
      isLoading.value = false;
    }
  }

  Future<void> fetchAvailableQtyForLine(int idx) async {
    final item = stnItem.value;
    if (item == null || idx >= item.lines.length) return;

    final line = item.lines[idx];
    final stockStatusId = lineStockStatusIds[idx] ?? '';
    final inventoryStatusId = lineInventoryStatusIds[idx] ?? '';
    final locationId = item.fromLocationId;
    final storeId = item.fromStoreId;
    final itemId = line.itemId ?? '';

    if (stockStatusId.isEmpty ||
        inventoryStatusId.isEmpty ||
        locationId.isEmpty ||
        storeId.isEmpty ||
        itemId.isEmpty) {
      return;
    }

    if (idx < isFetchingQty.length) {
      isFetchingQty[idx] = true;
    }

    final realTimeQty = await _repository.fetchAvailableQty(
      stockStatusId: stockStatusId,
      inventoryStatusId: inventoryStatusId,
      locationId: locationId,
      storeId: storeId,
      itemId: itemId,
    );

    if (idx < lineAvailableQtys.length && idx < isFetchingQty.length) {
      lineAvailableQtys[idx] = realTimeQty;
      isFetchingQty[idx] = false;
    }
  }

  Future<bool> handleDispatchSubmit() async {
    final item = stnItem.value;
    final currentStnId = stnId;
    if (item == null || currentStnId == null) return false;

    for (var i = 0; i < item.lines.length; i++) {
      final line = item.lines[i];
      final dq = int.tryParse(dispatchQtyCtrls[i].text.trim()) ?? 0;
      final rq = line.requestedQty;
      final avl = lineAvailableQtys[i];

      if (dq <= 0) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Dispatch Qty must be greater than 0.',
          isError: true,
        );
        return false;
      }

      if (dq > rq) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Dispatch Qty ($dq) cannot be greater than Requested Qty ($rq).',
          isError: true,
        );
        return false;
      }

      if (dq > avl) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Dispatch Qty ($dq) cannot exceed Available Qty ($avl).',
          isError: true,
        );
        return false;
      }

      final isSerialNeeded = line.serialNumber;
      if (isSerialNeeded && lineSerials[i].length != dq) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message:
              'Item ${i + 1}: Please assign $dq serial number(s) matching Dispatch Qty (current: ${lineSerials[i].length}).',
          isError: true,
        );
        return false;
      }
    }

    isSubmitting.value = true;

    try {
      final linesPayload = <Map<String, dynamic>>[];
      for (var i = 0; i < item.lines.length; i++) {
        final line = item.lines[i];
        final dq = int.tryParse(dispatchQtyCtrls[i].text.trim()) ?? 0;

        linesPayload.add({
          if (line.id.isNotEmpty) 'id': line.id,
          'srNo': i + 1,
          if (line.itemSubGroupId != null && line.itemSubGroupId!.isNotEmpty)
            'itemSubGroupId': line.itemSubGroupId,
          if (line.itemId != null && line.itemId!.isNotEmpty)
            'itemId': line.itemId,
          'uom': line.uom,
          if (lineStockStatusIds[i] != null && lineStockStatusIds[i]!.isNotEmpty)
            'stockStatusId': lineStockStatusIds[i],
          if (lineInventoryStatusIds[i] != null && lineInventoryStatusIds[i]!.isNotEmpty)
            'inventoryStatusId': lineInventoryStatusIds[i],
          'availableQty': lineAvailableQtys[i],
          'requestedQty': line.requestedQty,
          'dispatchedQty': dq,
          'receivedQty': 0,
          if (lineSerials[i].isNotEmpty) 'serialNo': lineSerials[i],
        });
      }

      final body = {
        'dispatchDate': dispatchDate.value.toUtc().toIso8601String(),
        'lines': linesPayload,
      };

      debugPrint("===> [Dispatch Button Pressed]");
      debugPrint("===> [Dispatch STN ID]: $currentStnId");
      debugPrint("===> [Dispatch Request Payload]: ${jsonEncode(body)}");

      final result = await _repository.dispatchStockTransfer(
        stnId: currentStnId,
        requestBody: body,
      );

      debugPrint("===> [Dispatch Response Result]: isSuccess=${result.isSuccess}, message=${result.message}");

      if (result.isSuccess) {
        SnackbarHelper.clearAll();
        StnControllerUtils.refreshAllStnControllers();
        SnackbarHelper.showSuccess(result.message);
        return true;
      } else {
        SnackbarHelper.clearAll();
        showCommonDialog(title: 'Error', message: result.message, isError: true);
        return false;
      }
    } catch (e) {
      SnackbarHelper.clearAll();
      showCommonDialog(
        title: 'Error',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
