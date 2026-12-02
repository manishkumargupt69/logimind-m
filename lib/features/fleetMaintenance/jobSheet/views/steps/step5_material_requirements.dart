import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'steps_shared_widgets.dart';

class Step5MaterialRequirements extends GetView<JobSheetFormController> {
  const Step5MaterialRequirements({super.key});

  void _showViewMaterialDialog(BuildContext context, MaterialRequirementItem item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Widget buildField(String label, String value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Color(0xFF94A3B8),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      );
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Material Details',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildField('Item Code / Name', item.itemNameCode),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Item Group', item.itemGroupName)),
                            Expanded(child: buildField('Item Sub Group', item.itemSubGroupName)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Manufacturer', item.make ?? '—')),
                            Expanded(child: buildField('Model', item.model ?? '—')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Stock Status', item.stockStatusName ?? '—')),
                            Expanded(child: buildField('Inventory Status', item.inventoryStatusName ?? '—')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('UOM', item.uom)),
                            Expanded(child: buildField('Available Qty', item.availableQty.toString())),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Required Qty', item.requiredQty.toString())),
                            Expanded(child: buildField('Approved Qty', item.approvedQty.toString())),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Issued Qty', item.issuedQty.toString())),
                            Expanded(child: buildField('Consumed Qty', item.consumedQty.toString())),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Returned Qty', item.returnedQty.toString())),
                            Expanded(child: buildField('To be Returned', item.toBeReturned.toString())),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: buildField('Total Amount', '₹${item.totalAmount}')),
                            Expanded(child: buildField('Remarks', item.remarks.isNotEmpty ? item.remarks : '—')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                          ),
                          child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMaterialFormDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Connected with Theme)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(() => Text(
                            controller.isEditingMaterial ? 'Edit Material' : 'Add Material',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          )),
                          const SizedBox(width: 8),
                          Obx(() {
                            final count = controller.addedMaterials.length;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count Added',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          controller.clearMaterialForm();
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                // Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Item Sub Group Dropdown
                        Obx(
                              () => LazyMockupSearchableDropdown<String>(
                            label: 'Item Sub Group *',
                            hint: 'Select Item Sub Group',
                            value: controller.selectedPartSubGroupId.value.isEmpty
                                ? null
                                : controller.selectedPartSubGroupId.value,
                            endpoint: Endpoints.searchItemSubGroup(),
                            optionLabel: 'nameCode',
                            optionValue: 'id',
                            labelField: 'nameCode',
                            selectedOptionData: controller.selectedPartSubGroupId.value.isEmpty
                                ? null
                                : {
                              'id': controller.selectedPartSubGroupId.value,
                              'nameCode': controller.selectedPartSubGroupLabel.value.isNotEmpty
                                  ? controller.selectedPartSubGroupLabel.value
                                  : ((controller.editingMaterialIndex.value != null &&
                                      controller.selectedPartSubGroupId.value ==
                                          controller.addedMaterials[controller.editingMaterialIndex.value!].itemSubGroupId)
                                      ? controller.addedMaterials[controller.editingMaterialIndex.value!].itemSubGroupName
                                      : (controller.itemSubGroups.firstWhereOrNull(
                                        (s) => s['id'] == controller.selectedPartSubGroupId.value,
                                  )?['nameCode'] ?? '')),
                            },
                            payload: {
                              "sortOrder": "asc",
                              "sortBy": "nameCode",
                              "page": 1,
                              "limit": 10,
                              "select": {
                                "id": true,
                                "nameCode": true,
                                "itemSubGroupName": true,
                              },
                              "filters": {
                                "itemGroupId": {
                                  "equals": controller.selectedPartGroupId.value,
                                },
                              },
                            },
                            onChanged: (val) {
                              if (val == null || val.isEmpty) {
                                controller.selectedPartSubGroupId.value = '';
                                controller.selectedPartSubGroupLabel.value = '';
                                controller.selectedPartItemId.value = '';
                                controller.selectedPartItemLabel.value = '';
                              } else {
                                controller.onItemSubGroupChanged(val);
                              }
                            },
                            onOptionSelected: (opt) {
                              controller.selectedPartSubGroupLabel.value =
                                  opt?['nameCode']?.toString() ??
                                  opt?['itemSubGroupName']?.toString() ??
                                  '';
                            },
                          ),
                        ),

                        // Item Code dropdown
                        Obx(() {
                          final isSubGroupSelected = controller.selectedPartSubGroupId.value.isNotEmpty;
                          if (!isSubGroupSelected) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 12),
                              LazyMockupSearchableDropdown<String>(
                                label: 'Item Code *',
                                hint: 'Select Material',
                                value: controller.selectedPartItemId.value.isEmpty
                                    ? null
                                    : controller.selectedPartItemId.value,
                                endpoint: Endpoints.searchItem(),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                selectedOptionData: controller.selectedPartItemId.value.isEmpty
                                    ? null
                                    : {
                                  'id': controller.selectedPartItemId.value,
                                  'nameCode': controller.selectedPartItemLabel.value.isNotEmpty
                                      ? controller.selectedPartItemLabel.value
                                      : ((controller.editingMaterialIndex.value != null &&
                                          controller.selectedPartItemId.value ==
                                              controller.addedMaterials[controller.editingMaterialIndex.value!].itemId)
                                          ? controller.addedMaterials[controller.editingMaterialIndex.value!].itemNameCode
                                          : (controller.filteredItems.firstWhereOrNull(
                                            (i) => i['id'] == controller.selectedPartItemId.value,
                                      )?['nameCode'] ?? '')),
                                },
                                payload: {
                                  "page": 1,
                                  "limit": 100,
                                  "sortBy": "nameCode",
                                  "sortOrder": "asc",
                                  "select": {
                                    "id": true,
                                    "nameCode": true,
                                    "itemName": true,
                                    "itemCode": true,
                                    "uom": true,
                                    "make": {
                                      "select": {"nameCode": true},
                                    },
                                    "model": {
                                      "select": {"modelName": true},
                                    },
                                  },
                                  "filters": {
                                    "itemSubGroupId": controller.selectedPartSubGroupId.value,
                                  },
                                },
                                onChanged: (val) {
                                  if (val == null || val.isEmpty) {
                                    controller.selectedPartItemId.value = '';
                                    controller.selectedPartItemLabel.value = '';
                                  } else {
                                    controller.onItemCodeChanged(val);
                                  }
                                },
                                onOptionSelected: (opt) {
                                  controller.selectedPartItemLabel.value =
                                      opt?['nameCode']?.toString() ??
                                      opt?['itemName']?.toString() ??
                                      '';
                                },
                              ),
                              const SizedBox(height: 12),

                              Obx(() => LazyMockupSearchableDropdown<String>(
                                label: 'Inventory Status *',
                                hint: 'Select Inventory Status',
                                value: controller.selectedInventoryStatusId.value.isEmpty
                                    ? null
                                    : controller.selectedInventoryStatusId.value,
                                endpoint: Uri.parse('${Endpoints.baseUrl}/inventoryStatus/search-inventoryStatus'),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                selectedOptionData: controller.selectedInventoryStatusId.value.isEmpty
                                    ? null
                                    : controller.selectedInventoryStatusOption,
                                payload: const {
                                  "page": 1,
                                  "limit": 100,
                                  "sortBy": "nameCode",
                                  "sortOrder": "asc",
                                  "select": {
                                    "id": true,
                                    "nameCode": true,
                                    "usable": true,
                                  },
                                },
                                onChanged: (val) {
                                  controller.selectedInventoryStatusId.value = val ?? '';
                                },
                                onOptionSelected: (opt) {
                                  if (opt is Map) {
                                    controller.onInventoryStatusChanged(
                                      opt['id']?.toString(),
                                      Map<String, dynamic>.from(opt),
                                    );
                                  }
                                },
                              )),
                            ],
                          );
                        }),

                        Obx(() {
                          final isItemCodeSelected = controller.selectedPartItemId.value.isNotEmpty;
                          if (!isItemCodeSelected) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 12),
                              CustomReadOnlyField(
                                label: 'Manufacturer',
                                value: controller.partManufacturer.value,
                              ),
                              CustomReadOnlyField(
                                label: 'Model',
                                value: controller.partModel.value,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomReadOnlyField(
                                      label: 'Available Qty',
                                      value: controller.availablePartQty.value.toString(),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: CustomReadOnlyField(
                                      label: 'UOM',
                                      value: controller.partUom.value,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 12),

                        CustomTextField(
                          label: 'Required Qty',
                          isRequired: true,
                          hintText: 'Enter Quantity',
                          controller: controller.requiredPartQtyCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        const SizedBox(height: 12),

                        CustomTextField(
                          label: 'Remarks',
                          hintText: 'Enter remarks',
                          controller: controller.partRemarksCtrl,
                        ),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                controller.clearMaterialForm();
                                Navigator.of(context).pop();
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                foregroundColor: Colors.grey.shade700,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text(
                                'Close',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.selectedStoreId.value.isEmpty && controller.selectedMainStoreId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Error',
                                        message: 'Please select a Store on Tab 1 first.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.selectedPartItemId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Material selection is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.requiredPartQtyCtrl.text.trim().isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Required Qty is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final wasEditing = controller.isEditingMaterial;
                                    final success = controller.addPartMaterial();
                                    if (success) {
                                      Get.snackbar(
                                        'Success',
                                        wasEditing
                                            ? 'Material updated successfully.'
                                            : 'Material added successfully.',
                                        snackPosition: SnackPosition.TOP,
                                        backgroundColor: const Color(0xFFE8F5E9),
                                        colorText: const Color(0xFF2E7D32),
                                        icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
                                        duration: const Duration(seconds: 2),
                                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: colorScheme.primary,
                                    elevation: 0,
                                    side: BorderSide(color: colorScheme.primary, width: 1.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.selectedStoreId.value.isEmpty && controller.selectedMainStoreId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Error',
                                        message: 'Please select a Store on Tab 1 first.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.selectedPartItemId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Material selection is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.selectedInventoryStatusId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Inventory Status is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.requiredPartQtyCtrl.text.trim().isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Required Qty is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final wasEditing = controller.isEditingMaterial;
                                    controller.addPartMaterial();
                                    Navigator.of(context).pop();
                                    Get.snackbar(
                                      'Success',
                                      wasEditing
                                          ? 'Material updated successfully.'
                                          : 'Material added successfully.',
                                      snackPosition: SnackPosition.TOP,
                                      backgroundColor: const Color(0xFFE8F5E9),
                                      colorText: const Color(0xFF2E7D32),
                                      icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
                                      duration: const Duration(seconds: 2),
                                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text(
                                    'Save & Close',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showIssueHistoryDialog(BuildContext context, MaterialRequirementItem item) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final ApiService api = Get.find<ApiService>();

        final Future<dynamic> fetchFuture = api.postJson(
          Uri.parse('${Endpoints.baseUrl}/materialAgainstJobsheet/search-material-against-jobSheet'),
          {
            "page": 1,
            "limit": 100,
            "sortBy": "createdAt",
            "sortOrder": "desc",
            "select": {
              "materialRequestId": true,
              "status": true,
              "requiredQty": true,
              "approvedQty": true,
              "issuedQty": true,
              "balanceQty": true,
              "issueQty": true,
              "remarks": true,
              "item": {
                "select": {
                  "itemCode": true,
                  "itemName": true,
                  "id": true
                }
              },
              "issueHistory": {
                "select": {
                  "issueQty": true,
                  "issuedBy": true,
                  "remarks": true,
                  "issuedAt": true
                }
              }
            },
            "filters": {
              "materialRequestId": item.id
            }
          },
        );

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: FutureBuilder<dynamic>(
              future: fetchFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError || snapshot.data == null || snapshot.data['status'] != 'success') {
                  return SizedBox(
                    height: 200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          'Failed to load history',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error?.toString() ?? snapshot.data?['message'] ?? 'Unknown Error',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                final dataList = snapshot.data['data']?['data'] as List? ?? [];
                if (dataList.isEmpty) {
                  return SizedBox(
                    height: 200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.history, color: Colors.grey, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          'Navigator',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Close'),
                        )
                      ],
                    ),
                  );
                }

                final historyRecord = dataList.first as Map;
                final requiredQty = historyRecord['requiredQty'] ?? 0;
                final issuedQty = historyRecord['issuedQty'] ?? 0;
                final balanceQty = historyRecord['balanceQty'] ?? 0;
                final historyList = historyRecord['issueHistory'] as List? ?? [];

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Issue History — ${item.itemNameCode}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 16),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade100),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildSummaryItem('TOTAL REQUIRED', requiredQty.toString(), Colors.blue.shade900),
                                  _buildSummaryItem('TOTAL ISSUED', issuedQty.toString(), Colors.teal.shade800),
                                  _buildSummaryItem('BALANCE', balanceQty.toString(), Colors.red.shade900),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            const Text(
                              'Transactions',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 10),

                            if (historyList.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: Text(
                                    'No transactions recorded yet.',
                                    style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                                  ),
                                ),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: historyList.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 10),
                                itemBuilder: (context, idx) {
                                  final histItem = historyList[idx] as Map;
                                  final qty = histItem['issueQty'] ?? 0;
                                  final issuedBy = histItem['issuedBy']?.toString() ?? '—';
                                  final remarks = histItem['remarks']?.toString() ?? '—';

                                  String formattedDate = '—';
                                  if (histItem['issuedAt'] != null) {
                                    final parsed = DateTime.tryParse(histItem['issuedAt'].toString());
                                    if (parsed != null) {
                                      formattedDate = DateFormat('dd-MMM-yyyy HH:mm').format(parsed);
                                    }
                                  }

                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '# ${idx + 1}  •  Issue Qty: $qty',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: Color(0xFF1E3A8A),
                                              ),
                                            ),
                                            Text(
                                              formattedDate,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                        const SizedBox(height: 8),

                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Issued By: ',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                issuedBy,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF1E293B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),

                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Remarks: ',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                remarks,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Color(0xFF334155),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                            ),
                            child: Text(
                              'Close',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showPricingBreakdownDialog(BuildContext context, MaterialRequirementItem item) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final ApiService api = Get.find<ApiService>();

        final Future<dynamic> fetchFuture = api.postJson(
          Uri.parse('${Endpoints.baseUrl}/materialAgainstJobsheet/search-material-against-jobSheet'),
          {
            "page": 1,
            "limit": 100,
            "sortBy": "createdAt",
            "sortOrder": "desc",
            "select": {
              "materialRequestId": true,
              "totalAmount": true,
              "issueLotDetails": {
                "select": {
                  "lotNo": true,
                  "issuedQty": true,
                  "returnedQty": true,
                  "rate": true,
                  "amount": true,
                  "lotId": true
                }
              },
              "item": {
                "select": {
                  "itemCode": true,
                  "itemName": true,
                  "id": true
                }
              }
            },
            "filters": {
              "materialRequestId": item.id
            }
          },
        );

        Widget buildInlinePricingField(String label, String value) {
          return RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black87,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: FutureBuilder<dynamic>(
              future: fetchFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError || snapshot.data == null || snapshot.data['status'] != 'success') {
                  return SizedBox(
                    height: 200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          'Failed to load pricing breakdown',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error?.toString() ?? snapshot.data?['message'] ?? 'Unknown Error',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                final dataList = snapshot.data['data']?['data'] as List? ?? [];
                if (dataList.isEmpty) {
                  return SizedBox(
                    height: 200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.payments_outlined, color: Colors.grey, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          'No Pricing Breakdown Found',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Close'),
                        )
                      ],
                    ),
                  );
                }

                final record = dataList.first as Map;
                final totalAmount = record['totalAmount'] ?? 0;
                final lotsList = record['issueLotDetails'] as List? ?? [];

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Pricing Breakdown — ${item.itemNameCode}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 16),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green.shade100),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'TOTAL AMOUNT',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹$totalAmount',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            const Text(
                              'Lots Details',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 10),

                            if (lotsList.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: Text(
                                    'No pricing breakdown information available.',
                                    style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                                  ),
                                ),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: lotsList.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 10),
                                itemBuilder: (context, idx) {
                                  final lotItem = lotsList[idx] as Map;
                                  final lotNo = lotItem['lotNo']?.toString() ?? '—';
                                  final issuedQty = lotItem['issuedQty'] ?? 0;
                                  final returnedQty = lotItem['returnedQty'] ?? 0;
                                  final rate = lotItem['rate'] ?? 0;
                                  final amount = lotItem['amount'] ?? 0;

                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          '# ${idx + 1}  •  Lot No: $lotNo',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Color(0xFF1E3A8A),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                        const SizedBox(height: 8),

                                        Row(
                                          children: [
                                            Expanded(child: buildInlinePricingField('Issued Qty', issuedQty.toString())),
                                            Expanded(
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: buildInlinePricingField('Returned Qty', returnedQty.toString()),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),

                                        Row(
                                          children: [
                                            Expanded(child: buildInlinePricingField('Rate', '₹$rate')),
                                            Expanded(
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: buildInlinePricingField('Amount', '₹$amount'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                            ),
                            child: Text(
                              'Close',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(String label, String value, Color textColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Items: ',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Obx(() {
                      final total = controller.addedMaterials.length;
                      return Text(
                        '$total',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  controller.clearMaterialForm();
                  _showMaterialFormDialog(context);
                },
                icon: const Icon(Icons.add, size: 12),
                label: const Text(
                  'Add Material',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Expanded(
            child: Obx(() {
              if (controller.addedMaterials.isEmpty) {
                return const Center(
                  child: Text(
                    'No materials added to list yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                );
              }

              return ListView.separated(
                itemCount: controller.addedMaterials.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final item = controller.addedMaterials[idx];

                  return GestureDetector(
                    onTap: () => _showViewMaterialDialog(context, item),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40091E42),
                            blurRadius: 8,
                            spreadRadius: -2,
                            offset: Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Color(0x14091E42),
                            blurRadius: 0,
                            spreadRadius: 1,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withOpacity(0.12),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.itemNameCode,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: colorScheme.primary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (item.id != null) ...[
                                      GestureDetector(
                                        onTap: () => _showPricingBreakdownDialog(context, item),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.attach_money,
                                            color: Color(0xFF10B981),
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => _showIssueHistoryDialog(context, item),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.history,
                                            color: Color(0xFF0284C7),
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    if ((item.issuedQty <= 0) && (item.returnedQty <= 0) && (item.consumedQty <= 0)) ...[
                                      GestureDetector(
                                        onTap: () {
                                          controller.editingMaterialIndex.value = idx;
                                          controller.selectedPartSubGroupId.value = item.itemSubGroupId;
                                          controller.selectedPartSubGroupLabel.value = item.itemSubGroupName;
                                          controller.selectedPartItemId.value = item.itemId;
                                          controller.selectedPartItemLabel.value = item.itemNameCode;
                                          controller.availablePartQty.value = item.availableQty;
                                          controller.requiredPartQtyCtrl.text = item.requiredQty.toString();
                                          controller.partRemarksCtrl.text = item.remarks;
                                          controller.partManufacturer.value = item.make ?? '';
                                          controller.partModel.value = item.model ?? '';
                                          controller.partUom.value = item.uom;
                                          controller.issuedPartQtyCtrl.text = item.issuedQty.toString();
                                          controller.pendingPartQtyCtrl.text = item.pendingQty.toString();
                                          controller.approvedPartQtyCtrl.text = item.approvedQty.toString();
                                          controller.selectedStockStatusId.value = item.stockStatusId ?? '';
                                          controller.selectedStockStatusOption.value = item.stockStatusId != null ? {
                                            'id': item.stockStatusId,
                                            'nameCode': item.stockStatusName ?? item.stockStatusId,
                                          } : {};
                                          controller.selectedInventoryStatusId.value = item.inventoryStatusId ?? '';
                                          controller.selectedInventoryStatusOption.value = item.inventoryStatusId != null ? {
                                            'id': item.inventoryStatusId,
                                            'nameCode': item.inventoryStatusName ?? item.inventoryStatusId,
                                          } : {};

                                          _showMaterialFormDialog(context);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            color: Color(0xFF4F46E5),
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => controller.removeAddedMaterial(idx),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            color: Color(0xFFDC2626),
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Builder(
                              builder: (context) {
                                Widget buildInlineField(String label, String value) {
                                  return RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: '$label: ',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        TextSpan(
                                          text: value.trim().isNotEmpty ? value : '—',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    buildInlineField('Group', item.itemGroupName),
                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Expanded(child: buildInlineField('Sub Group', item.itemSubGroupName)),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: buildInlineField('Model', item.model ?? '—'),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Expanded(child: buildInlineField('Manufacturer', item.make ?? '—')),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: buildInlineField('UOM', item.uom),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Expanded(child: buildInlineField('Available', item.availableQty.toString())),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: buildInlineField('Required', item.requiredQty.toString()),
                                          ),
                                        ),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: buildInlineField('Approved', item.approvedQty.toString()),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Expanded(child: buildInlineField('Issued', item.issuedQty.toString())),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: buildInlineField('Returned', item.returnedQty.toString()),
                                          ),
                                        ),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: buildInlineField('Consumed', item.consumedQty.toString()),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Expanded(child: buildInlineField('Issue Pending', item.pendingQty.toString())),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: buildInlineField('To be Returned', item.toBeReturned.toString()),
                                          ),
                                        ),
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: buildInlineField('Total Amount', '₹${item.totalAmount}'),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (item.remarks.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                      const SizedBox(height: 8),
                                      ExpandableRemarksText(
                                        prefix: 'Remarks: ',
                                        text: item.remarks,
                                        isItalic: true,
                                        color: Colors.grey.shade600,
                                      ),
                                    ],
                                  ],
                                );
                              }
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              );
            }),
          ),
        ],
      ),
    );
  }
}
