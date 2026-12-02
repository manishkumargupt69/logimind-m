import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/controller/dispatch_dialog_controller.dart';

class DispatchDialog extends StatefulWidget {
  final String stnId;

  const DispatchDialog({super.key, required this.stnId});

  static Future<bool?> show(BuildContext context, String stnId) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DispatchDialog(stnId: stnId),
    );
  }

  @override
  State<DispatchDialog> createState() => _DispatchDialogState();
}

class _DispatchDialogState extends State<DispatchDialog> {
  late final DispatchDialogController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(DispatchDialogController(), tag: widget.stnId);
    controller.fetchDetails(widget.stnId);
  }

  @override
  void dispose() {
    Get.delete<DispatchDialogController>(tag: widget.stnId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.isLoading.value) {
        return CommonFormDialog(
          title: 'Dispatch Stock Transfer',
          showSaveAndCloseButton: false,
          showCloseButton: true,
          closeButtonText: 'Close',
          content: const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      final item = controller.stnItem.value;
      if (item == null) {
        return CommonFormDialog(
          title: 'Dispatch Stock Transfer',
          showSaveAndCloseButton: false,
          showCloseButton: true,
          closeButtonText: 'Close',
          content: const SizedBox(
            height: 180,
            child: Center(child: Text('Failed to load Stock Transfer details')),
          ),
        );
      }

      return CommonFormDialog(
        title: 'Dispatch Stock Transfer',
        badgeText: item.stnNo.isNotEmpty ? item.stnNo : null,
        showCloseButton: true,
        closeButtonText: 'Cancel',
        showSaveAndCloseButton: true,
        saveAndCloseButtonText: 'Dispatch',
        isSavingAndClosing: controller.isSubmitting.value,
        onSaveAndClose: controller.isSubmitting.value
            ? null
            : () async {
                final success = await controller.handleDispatchSubmit();
                if (success && mounted) {
                  Navigator.of(context).pop(true);
                }
              },
        children: [
          // 1. General Read-Only Basic Details Card
          CommonCard(
            bodyPadding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoTile('FROM LOCATION', item.fromLocation.isEmpty ? '—' : item.fromLocation, theme),
                    _infoTile('TO LOCATION', item.toLocation.isEmpty ? '—' : item.toLocation, theme, alignRight: true),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoTile('FROM STORE', item.fromStore.isEmpty ? '—' : item.fromStore, theme),
                    _infoTile('TO STORE', item.toStore.isEmpty ? '—' : item.toStore, theme, alignRight: true),
                  ],
                ),
                if (item.itemGroup.isNotEmpty) ...[
                  const Divider(height: 16),
                  _infoTile('ITEM GROUP', item.itemGroup, theme),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Mandatory Dispatch Date Picker Field
          CustomTextField(
            controller: controller.dateController,
            label: 'Dispatch Date',
            hintText: 'Select Dispatch Date',
            isRequired: true,
            readOnly: true,
            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: controller.dispatchDate.value,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                controller.updateDate(picked);
              }
            },
          ),
          const SizedBox(height: 16),

          // 3. Line Items Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LINE ITEMS (${item.lines.length})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 4. Line Items List
          ...item.lines.asMap().entries.map((entry) {
            final idx = entry.key;
            final line = entry.value;

            final titleName = line.itemNameCode.isNotEmpty
                ? line.itemNameCode
                : (line.itemName.isNotEmpty ? line.itemName : 'Line Item #${idx + 1}');

            final isSerialNeeded = line.serialNumber;
            final currentDq = int.tryParse(controller.dispatchQtyCtrls[idx].text) ?? 0;
            final filledCount = controller.lineSerials[idx].length;
            final isSerialFilled = filledCount == currentDq && currentDq > 0;
            final serialColor = isSerialFilled ? theme.primaryColor : Colors.red;
            final isFetching = idx < controller.isFetchingQty.length ? controller.isFetchingQty[idx] : false;
            final currentAvl = idx < controller.lineAvailableQtys.length ? controller.lineAvailableQtys[idx] : line.availableQty;

            return CommonItemCard(
              index: idx + 1,
              margin: const EdgeInsets.only(bottom: 12),
              titleWidget: Text(
                titleName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: line.itemSubGroup.isNotEmpty ? line.itemSubGroup : null,
              bodyPadding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summaries (Req Qty, Avail Qty with live indicator, UOM)
                  Row(
                    children: [
                      Expanded(child: _summaryTile("REQUIRED QTY", "${line.requestedQty} ${line.uom}", theme)),
                      const Spacer(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "AVAILABLE QTY",
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: theme.primaryColor,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  "$currentAvl ${line.uom}",
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (isFetching) ...[
                                  const SizedBox(width: 6),
                                  const UnconstrainedBox(
                                    child: SizedBox(
                                      height: 10,
                                      width: 10,
                                      child: CircularProgressIndicator(strokeWidth: 1.5),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Editable Stock Status & Inventory Status Dropdowns
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LazyMockupSearchableDropdown<String>(
                          label: 'Stock Status',
                          hint: 'Select Stock Status',
                          value: controller.lineStockStatusIds[idx],
                          endpoint: Endpoints.stockStatus(),
                          optionLabel: 'status',
                          optionValue: 'id',
                          labelField: 'status',
                          selectedOptionData: controller.lineStockStatusIds[idx] == null
                              ? null
                              : {
                                  'id': controller.lineStockStatusIds[idx],
                                  'status': controller.lineStockStatusLabels[idx],
                                  'nameCode': controller.lineStockStatusLabels[idx]
                                },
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
                            controller.lineStockStatusIds[idx] = opt['id']?.toString();
                            controller.lineStockStatusLabels[idx] =
                                opt['status']?.toString() ?? opt['nameCode']?.toString();
                            controller.fetchAvailableQtyForLine(idx);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LazyMockupSearchableDropdown<String>(
                          label: 'Inventory Status',
                          hint: 'Select Inventory Status',
                          value: controller.lineInventoryStatusIds[idx],
                          endpoint: Endpoints.inventoryStatus(),
                          optionLabel: 'status',
                          optionValue: 'id',
                          labelField: 'status',
                          selectedOptionData: controller.lineInventoryStatusIds[idx] == null
                              ? null
                              : {
                                  'id': controller.lineInventoryStatusIds[idx],
                                  'status': controller.lineInventoryStatusLabels[idx],
                                  'nameCode': controller.lineInventoryStatusLabels[idx]
                                },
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
                            controller.lineInventoryStatusIds[idx] = opt['id']?.toString();
                            controller.lineInventoryStatusLabels[idx] =
                                opt['status']?.toString() ?? opt['nameCode']?.toString();
                            controller.fetchAvailableQtyForLine(idx);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Editable Dispatch Qty & Serial Numbers Button
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: controller.dispatchQtyCtrls[idx],
                          label: 'Dispatch Qty',
                          hintText: '0',
                          isRequired: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (v) {
                            final dq = int.tryParse(v) ?? 0;
                            final avl = controller.lineAvailableQtys[idx];
                            if (dq > line.requestedQty) {
                              SnackbarHelper.clearAll();
                              showCommonDialog(
                                title: 'Validation Error',
                                message:
                                    'Dispatch Quantity cannot exceed Requested Quantity (${line.requestedQty}).',
                                isError: true,
                              );
                            } else if (dq > avl) {
                              SnackbarHelper.clearAll();
                              showCommonDialog(
                                title: 'Validation Error',
                                message:
                                    'Dispatch Quantity cannot exceed Available Quantity ($avl).',
                                isError: true,
                              );
                            }
                            controller.dispatchQtyCtrls.refresh();
                          },
                        ),
                      ),
                      if (isSerialNeeded) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  text: "SERIALS",
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                    letterSpacing: 1.1,
                                    color: serialColor,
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
                                  final dq = int.tryParse(controller.dispatchQtyCtrls[idx].text) ?? 0;
                                  if (dq <= 0) {
                                    SnackbarHelper.clearAll();
                                    showCommonDialog(
                                      title: 'Validation Error',
                                      message: 'Please enter Dispatch Qty first',
                                      isError: true,
                                    );
                                    return;
                                  }

                                  final res = await SerialNumbersSheet.show(
                                    allowPrint: false,
                                    sequentialGenerate: false,
                                    allowGenerate: false,
                                    context: context,
                                    requiredCount: dq,
                                    title: titleName,
                                    existingEntries: controller.lineRawSerialEntries[idx],
                                    existingSerials: controller.lineSerials[idx],
                                  );

                                  if (res != null && mounted) {
                                    controller.lineSerials[idx] = List<String>.from(res['serials'] as List);
                                    controller.lineRawSerialEntries[idx] = List<SerialEntryData>.from(res['entries'] as List);
                                    controller.lineSerials.refresh();
                                  }
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 35,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: serialColor.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: serialColor.withValues(alpha: 0.3)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.qr_code_scanner, size: 16, color: serialColor),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          "$filledCount/$currentDq",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: serialColor,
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
                      ],
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      );
    });
  }

  Widget _infoTile(String label, String value, ThemeData theme, {bool alignRight = false}) {
    return Column(
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Color(0xFF64748B),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _summaryTile(String label, String value, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            color: theme.primaryColor,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
