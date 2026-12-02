import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import '../../controllers/generate_stock_transfer_controller.dart';

void showAddLineDialog(
  BuildContext context,
  StnFormController c, {
  StnLineItem? existingLine,
  int? index,
}) {
  if (c.fromLocationId.value.isEmpty || c.fromStoreId.value.isEmpty) {
    SnackbarHelper.clearAll();
    showCommonDialog(
      title: 'Validation Required'.tr,
      message: 'Please select From Location and From Store first'.tr,
      isError: true,
    );
    return;
  }

  showDialog(
    context: context,
    builder: (context) => StnLineItemDialog(
      existingLine: existingLine,
      controller: c,
      isEditing: existingLine != null,
      index: index,
    ),
  );
}

class StnLineItemDialog extends StatefulWidget {
  final StnLineItem? existingLine;
  final StnFormController controller;
  final bool isEditing;
  final int? index;

  const StnLineItemDialog({
    super.key,
    this.existingLine,
    required this.controller,
    required this.isEditing,
    this.index,
  });

  @override
  State<StnLineItemDialog> createState() => _StnLineItemDialogState();
}

class _StnLineItemDialogState extends State<StnLineItemDialog> {
  late StnLineItem line;
  bool _isSaved = false;
  bool _isFetchingQty = false;

  StnFormController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    line = widget.isEditing ? widget.existingLine!.clone() : StnLineItem();
  }

  @override
  void dispose() {
    if (!_isSaved) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchAvailableQty() async {
    if (line.stockStatusId != null &&
        line.stockStatusId!.isNotEmpty &&
        line.inventoryStatusId != null &&
        line.inventoryStatusId!.isNotEmpty &&
        line.itemId != null &&
        line.itemId!.isNotEmpty) {
      if (mounted) setState(() => _isFetchingQty = true);
      await c.fetchAvailableQtyForLine(line);
      if (mounted) setState(() => _isFetchingQty = false);
    }
  }

  void _onSaveItem() {
    if (line.itemSubGroupId == null || line.itemSubGroupId!.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Please select Item Sub Group'.tr);
      return;
    }
    if (line.itemId == null || line.itemId!.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Please select Item Name'.tr);
      return;
    }

    // Duplicate Check
    final isDuplicate = c.lineItems.any((item) {
      final itemIdx = c.lineItems.indexOf(item);
      return item.itemId == line.itemId && (widget.isEditing ? itemIdx != widget.index : true);
    });

    if (isDuplicate) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('This item is already added to the list.'.tr);
      return;
    }

    final req = int.tryParse(line.requestedQtyCtrl.text) ?? 0;
    final avl = int.tryParse(line.availableQtyCtrl.text) ?? 0;
    if (req <= 0) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Please enter Request Qty'.tr);
      return;
    }
    if (req > avl) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Request Quantity cannot be greater than Available Quantity ($avl).'.tr);
      return;
    }
    if (line.stockStatusId == null || line.stockStatusId!.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Please select Stock Status'.tr);
      return;
    }
    if (line.inventoryStatusId == null || line.inventoryStatusId!.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Please select Inventory Status'.tr);
      return;
    }

    if (line.needsSerial.value) {
      final req = int.tryParse(line.requestedQtyCtrl.text) ?? 1;
      if (line.serialNumbers.length != req) {
        SnackbarHelper.clearAll();
        SnackbarHelper.showError('Please add $req serial number(s) (added: ${line.serialNumbers.length})'.tr);
        return;
      }
    }

    _isSaved = true;
    if (!widget.isEditing) {
      c.lineItems.add(line);
      SnackbarHelper.clearAll();
      SnackbarHelper.showSuccess('1 item added successfully'.tr);
      setState(() {
        line = StnLineItem();
        _isSaved = false;
      });
    } else {
      if (widget.index != null && widget.index! >= 0 && widget.index! < c.lineItems.length) {
        c.lineItems[widget.index!].dispose();
        c.lineItems[widget.index!] = line;
      } else if (widget.existingLine != null) {
        final idx = c.lineItems.indexOf(widget.existingLine!);
        if (idx != -1) {
          c.lineItems[idx].dispose();
          c.lineItems[idx] = line;
        }
      }
      c.lineItems.refresh();
      Get.back();
      SnackbarHelper.clearAll();
      SnackbarHelper.showSuccess('Item updated successfully'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CommonFormDialog(
      title: widget.isEditing ? "Edit Item".tr : "Add Item".tr,
      showCloseButton: true,
      closeButtonText: "Cancel".tr,
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: widget.isEditing ? 'Update'.tr : 'Add'.tr,
      onSaveAndClose: _onSaveItem,
      children: [
        LazyMockupSearchableDropdown<String>(
          label: 'Item Sub Group *'.tr,
          hint: 'Select Item Sub Group'.tr,
          value: line.itemSubGroupId,
          endpoint: Endpoints.searchItemSubGroup(),
          optionLabel: 'nameCode',
          optionValue: 'id',
          labelField: 'nameCode',
          selectedOptionData: line.itemSubGroupId == null
              ? null
              : {'id': line.itemSubGroupId, 'nameCode': line.itemSubGroupLabel},
          payload: {
            "page": 1,
            "limit": 50,
            "sortBy": "nameCode",
            "sortOrder": "asc",
            "select": {"id": true, "nameCode": true},
            if (c.itemGroupId.value.isNotEmpty)
              "filters": {"itemGroupId": c.itemGroupId.value}
          },
          onChanged: (v) {},
          onOptionSelected: (opt) {
            if (opt == null) return;
            setState(() {
              line.itemSubGroupId = opt['id']?.toString();
              line.itemSubGroupLabel = opt['nameCode']?.toString();
              line.itemId = null;
              line.itemLabel = null;
            });
          },
        ),
        const SizedBox(height: 12),
        LazyMockupSearchableDropdown<String>(
          label: 'Item Name *'.tr,
          hint: 'Select Item'.tr,
          value: line.itemId,
          endpoint: Endpoints.searchItem(),
          optionLabel: 'nameCode',
          optionValue: 'id',
          labelField: 'nameCode',
          selectedOptionData: line.itemId == null
              ? null
              : {'id': line.itemId, 'nameCode': line.itemLabel},
          payload: {
            "page": 1,
            "limit": 50,
            "sortBy": "nameCode",
            "sortOrder": "asc",
            "select": {"id": true, "nameCode": true, "itemName": true, "uom": true, "serialNumber": true},
            if (line.itemSubGroupId != null && line.itemSubGroupId!.isNotEmpty)
              "filters": {"itemSubGroupId": line.itemSubGroupId!}
          },
          onChanged: (v) {},
          onOptionSelected: (opt) {
            if (opt == null) return;
            setState(() {
              line.itemId = opt['id']?.toString();
              line.itemLabel = opt['nameCode']?.toString() ?? opt['itemName']?.toString();
              line.needsSerial.value = opt['serialNumber'] == true;
              line.serialNumbers.clear();
              line.rawSerialEntries.clear();
              if ((opt['uom']?.toString() ?? '').isNotEmpty) {
                line.uomCtrl.text = opt['uom'].toString();
              }
            });
            _fetchAvailableQty();
          },
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LazyMockupSearchableDropdown<String>(
                label: 'Stock Status *'.tr,
                hint: 'Select Stock Status'.tr,
                value: line.stockStatusId,
                endpoint: Endpoints.stockStatus(),
                optionLabel: 'status',
                optionValue: 'id',
                labelField: 'status',
                selectedOptionData: line.stockStatusId == null
                    ? null
                    : {'id': line.stockStatusId, 'status': line.stockStatusLabel, 'nameCode': line.stockStatusLabel},
                payload: const {
                  "page": 1,
                  "limit": 50,
                  "sortBy": "nameCode",
                  "sortOrder": "asc",
                  "select": {"id": true, "nameCode": true, "status": true}
                },
                onChanged: (v) {},
                onOptionSelected: (opt) {
                  if (opt == null) return;
                  setState(() {
                    line.stockStatusId = opt['id']?.toString();
                    line.stockStatusLabel = opt['status']?.toString() ?? opt['nameCode']?.toString();
                  });
                  _fetchAvailableQty();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LazyMockupSearchableDropdown<String>(
                label: 'Inventory Status *'.tr,
                hint: 'Select Inventory Status'.tr,
                value: line.inventoryStatusId,
                endpoint: Endpoints.inventoryStatus(),
                optionLabel: 'status',
                optionValue: 'id',
                labelField: 'status',
                selectedOptionData: line.inventoryStatusId == null
                    ? null
                    : {'id': line.inventoryStatusId, 'status': line.inventoryStatusLabel, 'nameCode': line.inventoryStatusLabel},
                payload: const {
                  "sortOrder": "asc",
                  "sortBy": "status",
                  "select": {"code": true, "status": true, "id": true, "nameCode": true},
                  "page": 1,
                  "limit": 50
                },
                onChanged: (v) {},
                onOptionSelected: (opt) {
                  if (opt == null) return;
                  setState(() {
                    line.inventoryStatusId = opt['id']?.toString();
                    line.inventoryStatusLabel = opt['status']?.toString() ?? opt['nameCode']?.toString();
                  });
                  _fetchAvailableQty();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CustomTextField(
                controller: line.availableQtyCtrl,
                label: 'Available Qty'.tr,
                isRequired: true,
                hintText: '0',
                keyboardType: TextInputType.number,
                readOnly: true,
                suffixIcon: _isFetchingQty
                    ? const UnconstrainedBox(
                        child: SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                controller: line.requestedQtyCtrl,
                label: 'Request Qty'.tr,
                isRequired: true,
                hintText: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (v) {
                  final req = int.tryParse(v) ?? 0;
                  final avl = int.tryParse(line.availableQtyCtrl.text) ?? 0;
                  if (req > avl) {
                    SnackbarHelper.clearAll();
                    SnackbarHelper.showError(
                      'Request Quantity cannot be greater than Available Quantity ($avl).'.tr,
                    );
                  }
                  if (line.needsSerial.value && line.serialNumbers.length > req) {
                    line.serialNumbers.removeRange(req, line.serialNumbers.length);
                    if (line.rawSerialEntries.length > req) {
                      line.rawSerialEntries.removeRange(req, line.rawSerialEntries.length);
                    }
                  }
                  setState(() {});
                },
              ),
            ),
            Obx(() {
              if (!line.needsSerial.value) return const SizedBox.shrink();

              final reqQty = int.tryParse(line.requestedQtyCtrl.text) ?? 0;
              final filled = line.serialNumbers.length;

              final bool hasQty = reqQty > 0;
              final bool isFilled = hasQty && filled >= reqQty;

              final Color stateColor = !hasQty
                  ? Colors.grey.shade500
                  : (isFilled ? theme.primaryColor : Colors.red);

              final Color bgColor = !hasQty
                  ? Colors.grey.shade100
                  : stateColor.withValues(alpha: 0.08);

              final Color borderColor = !hasQty
                  ? Colors.grey.shade300
                  : stateColor.withValues(alpha: 0.3);

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: "SERIAL".tr,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                            letterSpacing: 1.1,
                            color: theme.colorScheme.primary,
                          ),
                          children: [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () async {
                          if (!hasQty) {
                            SnackbarHelper.clearAll();
                            SnackbarHelper.showError("Please enter Request Qty first".tr);
                            return;
                          }
                          final res = await SerialNumbersSheet.show(
                            allowGenerate: false,
                            allowPrint: false,
                            sequentialGenerate: false,
                            context: context,
                            requiredCount: reqQty,
                            title: line.itemLabel ?? "Item Serials".tr,
                            existingEntries: line.rawSerialEntries,
                          );
                          if (res != null) {
                            setState(() {
                              line.serialNumbers.assignAll(res['serials'] as List<String>);
                              line.rawSerialEntries.assignAll(res['entries'] as List<SerialEntryData>);
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 35,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.qr_code_scanner,
                                size: 16,
                                color: stateColor,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  "$filled/$reqQty",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: stateColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: line.uomCtrl,
          label: 'UOM'.tr,
          hintText: 'UOM'.tr,
          readOnly: true,
        ),
      ],
    );
  }
}
