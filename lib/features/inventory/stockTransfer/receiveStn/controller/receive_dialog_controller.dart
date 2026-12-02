import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/utils/stn_controller_utils.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/repositories/receive_stn_repository.dart';

class ReceiveDialogController extends GetxController {
  final ReceiveStnRepository _repository;

  ReceiveDialogController({ReceiveStnRepository? repository})
      : _repository = repository ?? ReceiveStnRepository();

  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final Rxn<StnItem> stnItem = Rxn<StnItem>();

  final Rx<DateTime> receiveDate = DateTime.now().obs;
  late final TextEditingController dateController;

  final RxList<TextEditingController> receiveQtyCtrls = <TextEditingController>[].obs;
  final RxList<List<String>> lineSerials = <List<String>>[].obs;
  final RxList<List<SerialEntryData>> lineRawSerialEntries = <List<SerialEntryData>>[].obs;

  final RxList<String?> lineStockStatusIds = <String?>[].obs;
  final RxList<String?> lineStockStatusLabels = <String?>[].obs;
  final RxList<String?> lineInventoryStatusIds = <String?>[].obs;
  final RxList<String?> lineInventoryStatusLabels = <String?>[].obs;

  String? stnId;

  @override
  void onInit() {
    super.onInit();
    dateController = TextEditingController(
      text: DateFormat('dd-MMM-yyyy').format(receiveDate.value),
    );
  }

  void updateDate(DateTime date) {
    receiveDate.value = date;
    dateController.text = DateFormat('dd-MMM-yyyy').format(date);
  }

  void _disposeLineControllers() {
    for (final ctrl in receiveQtyCtrls) {
      ctrl.dispose();
    }
    receiveQtyCtrls.clear();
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
      final details = await _repository.fetchReceiveDetails(targetStnId);
      if (details != null) {
        stnItem.value = details;
        _disposeLineControllers();
        lineSerials.clear();
        lineRawSerialEntries.clear();
        lineStockStatusIds.clear();
        lineStockStatusLabels.clear();
        lineInventoryStatusIds.clear();
        lineInventoryStatusLabels.clear();

        for (final line in details.lines) {
          final defaultQty = line.dispatchedQty > 0 ? line.dispatchedQty : line.requestedQty;
          final ctrl = TextEditingController(
            text: defaultQty.toString(),
          );
          receiveQtyCtrls.add(ctrl);

          lineStockStatusIds.add(line.stockStatusId);
          lineStockStatusLabels.add(line.stockStatus);
          lineInventoryStatusIds.add(line.inventoryStatusId);
          lineInventoryStatusLabels.add(line.inventoryStatus);

          lineSerials.add(<String>[]);
          lineRawSerialEntries.add(<SerialEntryData>[]);
        }
      }
      isLoading.value = false;
    } catch (e) {
      debugPrint('[ReceiveDialogController] Error fetching details: $e');
      isLoading.value = false;
    }
  }

  Future<bool> handleReceiveSubmit() async {
    final item = stnItem.value;
    final currentStnId = stnId;
    if (item == null || currentStnId == null) return false;

    for (var i = 0; i < item.lines.length; i++) {
      final line = item.lines[i];
      final rq = int.tryParse(receiveQtyCtrls[i].text.trim()) ?? 0;
      final maxAllowed = line.dispatchedQty > 0 ? line.dispatchedQty : line.requestedQty;

      if (rq <= 0) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Receive Qty must be greater than 0.',
          isError: true,
        );
        return false;
      }

      if (rq > maxAllowed) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message: 'Item ${i + 1}: Receive Qty ($rq) cannot be greater than Dispatched Qty ($maxAllowed).',
          isError: true,
        );
        return false;
      }

      if (line.serialNumber && lineSerials[i].length != rq) {
        SnackbarHelper.clearAll();
        showCommonDialog(
          title: 'Validation Error',
          message:
              'Item ${i + 1}: Please assign $rq serial number(s) matching Receive Qty (current: ${lineSerials[i].length}).',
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
        final rq = int.tryParse(receiveQtyCtrls[i].text.trim()) ?? 0;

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
          'availableQty': line.availableQty,
          'requestedQty': line.requestedQty,
          'dispatchedQty': line.dispatchedQty,
          'receivedQty': rq,
          if (lineSerials[i].isNotEmpty) 'serialNo': lineSerials[i],
        });
      }

      final body = {
        'receiveDate': receiveDate.value.toUtc().toIso8601String(),
        'lines': linesPayload,
      };

      final result = await _repository.receiveStockTransfer(
        stnId: currentStnId,
        requestBody: body,
      );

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
