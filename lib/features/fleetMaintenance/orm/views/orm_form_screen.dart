import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/orm_form_controller.dart';
import '../repositories/orm_repository.dart';

class OrmFormScreen extends GetView<OrmFormController> {
  const OrmFormScreen({super.key});

  Future<void> _pickDateTime(
      BuildContext context, Rx<DateTime?> target) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: target.value ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(target.value ?? now),
    );
    if (pickedTime == null) return;

    target.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  void _showVehicleDetailsDialog(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    showCommonFormDialog(
      context: context,
      title: 'orm.vehicleAndTripDetails'.tr,
      barrierDismissible: true,
      showFooter: false,
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      content: AnimatedBuilder(
        animation: Listenable.merge([
          controller.tripsheetNoCtrl,
          controller.tripNoCtrl,
          controller.tripStatusCtrl,
          controller.driverNameCtrl,
          controller.driverMobileCtrl,
          controller.fleetTrafficCtrl,
          controller.fleetSupervisorCtrl,
          controller.gpsLocationCtrl,
        ]),
        builder: (context, _) {
          Widget buildDetailRow(String label, String value) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      value.isEmpty ? '-' : value,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildDetailRow('label.tripsheetNo'.tr, controller.tripsheetNoCtrl.text),
              const Divider(),
              buildDetailRow('label.trip'.tr, controller.tripNoCtrl.text),
              const Divider(),
              buildDetailRow('label.tripStatus'.tr, controller.tripStatusCtrl.text),
              const Divider(),
              buildDetailRow('label.driverName'.tr, controller.driverNameCtrl.text),
              const Divider(),
              buildDetailRow('label.driverMobile'.tr, controller.driverMobileCtrl.text),
              const Divider(),
              buildDetailRow('label.fleetTraffic'.tr, controller.fleetTrafficCtrl.text),
              const Divider(),
              buildDetailRow(
                  'label.fleetSupervisor'.tr, controller.fleetSupervisorCtrl.text),
              const Divider(),
              buildDetailRow(
                  'label.currentGPSLocation'.tr, controller.gpsLocationCtrl.text),
            ],
          );
        },
      ),
    );
  }

  void _showDocumentFormDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Obx(() {
          final isEdit = controller.editingDocumentIndex.value != null;
          final count = controller.uploadedAttachments.length;
          final editIdx = controller.editingDocumentIndex.value;
          final existingDoc = (editIdx != null &&
                  editIdx >= 0 &&
                  editIdx < controller.uploadedAttachments.length)
              ? controller.uploadedAttachments[editIdx]
              : null;
          final existingFiles =
              (existingDoc != null && existingDoc['files'] is List)
                  ? (existingDoc['files'] as List)
                  : [];

          return CommonFormDialog(
            title: isEdit ? 'orm.editDocument'.tr : 'buttons.uploadDocument'.tr,
            badgeText: '$count Added',
            onClose: () {
              controller.clearDocumentForm();
              Navigator.of(dialogContext).pop();
            },
            showCloseButton: true,
            closeButtonText: 'buttons.close'.tr,
            showSaveButton: true,
            saveButtonText: 'buttons.save'.tr,
            onSave: () {
              if (!controller.validateDocumentForm(existingFiles)) return;
              controller.addDocument();
              Get.snackbar(
                'Success',
                'Document added successfully.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: const Color(0xFFE8F5E9),
                colorText: const Color(0xFF2E7D32),
                icon: const Icon(Icons.check_circle_outline,
                    color: Color(0xFF2E7D32)),
                duration: const Duration(seconds: 2),
              );
            },
            showSaveAndCloseButton: true,
            saveAndCloseButtonText: 'orm.saveAndClose'.tr,
            onSaveAndClose: () {
              if (!controller.validateDocumentForm(existingFiles)) return;
              controller.addDocument();
              Navigator.of(dialogContext).pop();
              Get.snackbar(
                'Success',
                'Document added successfully.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: const Color(0xFFE8F5E9),
                colorText: const Color(0xFF2E7D32),
                icon: const Icon(Icons.check_circle_outline,
                    color: Color(0xFF2E7D32)),
                duration: const Duration(seconds: 2),
              );
            },
            children: [
              LazyMockupSearchableDropdown<String>(
                label: 'Document Type *',
                hint: 'Select document type',
                value: controller.selectedDocTypeId.value.isEmpty
                    ? null
                    : controller.selectedDocTypeId.value,
                endpoint: Endpoints.searchDocumentType(),
                optionLabel: 'codeValue',
                optionValue: 'codeValue',
                labelField: 'codeValue',
                payload: OrmRepository.documentTypeDropdownPayload,
                selectedOptionData: controller.selectedDocTypeId.value.isEmpty
                    ? null
                    : {'codeValue': controller.selectedDocTypeId.value},
                onChanged: (val) =>
                    controller.selectedDocTypeId.value = val ?? '',
                responseTransform: OrmRepository.transformDocTypeResponse,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Document Number',
                isRequired: true,
                controller: controller.docNoCtrl,
                hintText: 'e.g. ORM-2023-001',
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Description',
                controller: controller.docDescCtrl,
                maxLines: 3,
                hintText: 'Enter description (optional)',
              ),
              const SizedBox(height: 20),

              // Upload Files Box
              AnimatedBuilder(
                animation: controller.docNoCtrl,
                builder: (context, _) {
                  return Obx(() {
                    final typeSelected =
                        controller.selectedDocTypeId.value.isNotEmpty;
                    final totalFiles =
                        controller.documentFiles.length + existingFiles.length;
                    final hasFile = false;
                    final isFormValid = typeSelected &&
                        controller.docNoCtrl.text.trim().isNotEmpty;

                    final displayTitle = hasFile
                        ? (totalFiles == 1
                            ? '1 File Selected'
                            : '$totalFiles Files Selected')
                        : 'Upload Files';

                    final displaySubText = hasFile
                        ? 'Click to select more files'
                        : (isFormValid
                            ? 'Click to select and upload document'
                            : 'Select document type and number first'); /*
                        ? (totalFiles == 1









                        : (isFormValid
                            ? 'Click to select and upload document'
                            : 'Select document type and number first'); */

                    return InkWell(
                      onTap: () {
                        if (isFormValid) {
                          controller.pickDocumentFile(context);
                        } else {
                          Get.snackbar(
                            'Required Fields',
                            'Please select a Document Type and enter a Document Number first.',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red.shade50,
                            colorText: Colors.red.shade900,
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 58,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9F9F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: hasFile
                                ? const Color(0xFFC8E6C9)
                                : (isFormValid
                                    ? colorScheme.primary
                                        .withValues(alpha: 0.3)
                                    : Colors.grey.shade300),
                            width: 1.0,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                hasFile
                                    ? Icons.check_circle
                                    : Icons.add_circle_outline_outlined,
                                color: hasFile
                                    ? const Color(0xFF2E7D32)
                                    : (isFormValid
                                        ? colorScheme.primary
                                        : Colors.grey),
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayTitle,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: hasFile
                                            ? const Color(0xFF2E7D32)
                                            : (isFormValid
                                                ? colorScheme.primary
                                                : Colors.grey),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      displaySubText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: hasFile
                                            ? const Color(0xFF2E7D32)
                                            : (isFormValid
                                                ? Colors.black54
                                                : Colors.red.shade400),
                                        fontWeight: (isFormValid || hasFile)
                                            ? FontWeight.normal
                                            : FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
              const SizedBox(height: 16),

              // Selected Files preview section (Only shown if multiple files are selected)
              if (controller.documentFiles.isNotEmpty ||
                  existingFiles.isNotEmpty) ...[
                Text(
                  'SELECTED FILES',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ...existingFiles.where((f) {
                      if (f is! Map) return false;
                      final path = f['path']?.toString() ?? '';
                      return path.startsWith('http');
                    }).map((f) {
                      final path = f['path']?.toString() ?? '';
                      final docToUpdate = existingDoc!;
                      return _buildSelectedFilePreview(
                        path,
                        () => controller.removeExistingFileFromDoc(
                            docToUpdate, f),
                      );
                    }),
                    ...controller.documentFiles.map(
                      (f) => _buildSelectedFilePreview(f.path, () {
                        controller.documentFiles.remove(f);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
        });
      },
    );
  }

  void _showPartFormDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Obx(() {
          final isEditPart = controller.editingPartUid.value.isNotEmpty;
          final count = controller.addedParts.length;

          return CommonFormDialog(
            title: isEditPart ? 'orm.editPartDetail'.tr : 'orm.addPartDetail'.tr,
            badgeText: '$count Added',
            onClose: () {
              controller.cancelEditPart();
              Navigator.of(dialogContext).pop();
            },
            showCloseButton: true,
            closeButtonText: isEditPart ? 'buttons.cancel'.tr : 'buttons.close'.tr,
            showSaveButton: true,
            saveButtonText: 'buttons.save'.tr,
            onSave: () {
              if (!controller.validatePartForm()) return;
              controller.addPartToTable();
              Get.snackbar(
                'Success',
                'Part added successfully.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: const Color(0xFFE8F5E9),
                colorText: const Color(0xFF2E7D32),
                icon: const Icon(Icons.check_circle_outline,
                    color: Color(0xFF2E7D32)),
                duration: const Duration(seconds: 2),
              );
            },
            showSaveAndCloseButton: true,
            saveAndCloseButtonText:
                isEditPart ? 'Update & Close' : 'Save & Close',
            onSaveAndClose: () {
              if (!controller.validatePartForm()) return;
              controller.addPartToTable();
              Navigator.of(dialogContext).pop();
              Get.snackbar(
                'Success',
                isEditPart
                    ? 'Part updated successfully.'
                    : 'Part added successfully.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: const Color(0xFFE8F5E9),
                colorText: const Color(0xFF2E7D32),
                icon: const Icon(Icons.check_circle_outline,
                    color: Color(0xFF2E7D32)),
                duration: const Duration(seconds: 2),
              );
            },
            children: [
              // Source Type (Store vs Market)
              SearchableDropdown<String>(
                label: 'Source Type *',
                hint: 'Select Source Type',
                value: controller.partSourceType.value.isEmpty
                    ? 'STORE'
                    : controller.partSourceType.value,
                items: [
                  SearchableDropdownItem(
                      value: 'STORE', label: 'label.store'.tr),
                  SearchableDropdownItem(
                      value: 'MARKET', label: 'label.market'.tr),
                ],
                onChanged: (val) {
                  if (val != null && val.isNotEmpty) {
                    controller.partSourceType.value = val;
                    if (val == 'STORE') {
                      controller.fetchAvailableStock();
                    } else {
                      controller.recalculateMarketAmounts();
                    }
                  }
                },
              ),
              const SizedBox(height: 16),

              // Item Sub Group
              LazyMockupSearchableDropdown<String>(
                label: 'Item Sub Group *',
                hint: 'Select Item Sub Group',
                value: controller.partSubGroupId.value.isEmpty
                    ? null
                    : controller.partSubGroupId.value,
                endpoint: Endpoints.searchItemSubGroup(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                selectedOptionData: controller.partSubGroupId.value.isEmpty
                    ? null
                    : {
                        'id': controller.partSubGroupId.value,
                        'nameCode': controller.partSubGroupLabel.value,
                      },
                payload: OrmRepository.buildItemSubGroupPayload(
                    controller.partGroupId.value),
                onChanged: (val) {
                  if (val == null || val.isEmpty) {
                    controller.partSubGroupId.value = '';
                    controller.partSubGroupLabel.value = '';
                    controller.partItemId.value = '';
                    controller.partItemLabel.value = '';
                    controller.fetchAvailableStock();
                  }
                },
                onOptionSelected: (opt) {
                  if (opt is Map) {
                    controller.partSubGroupId.value =
                        opt['id']?.toString() ?? '';
                    controller.partSubGroupLabel.value =
                        opt['nameCode']?.toString() ?? '';
                    if (opt['itemGroupId'] != null &&
                        opt['itemGroupId'].toString().isNotEmpty) {
                      controller.partGroupId.value =
                          opt['itemGroupId'].toString();
                    }

                    controller.partItemId.value = '';
                    controller.partItemLabel.value = '';
                    controller.fetchAvailableStock();
                  }
                },
              ),
              const SizedBox(height: 16),

              // Item Name (Dependent on Sub Group)
              if (controller.partSubGroupId.value.isNotEmpty) ...[
                LazyMockupSearchableDropdown<String>(
                  label: 'Item Name *',
                  hint: 'Select Item Name',
                  value: controller.partItemId.value.isEmpty
                      ? null
                      : controller.partItemId.value,
                  endpoint: Endpoints.searchItem(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: controller.partItemId.value.isEmpty
                      ? null
                      : {
                          'id': controller.partItemId.value,
                          'nameCode': controller.partItemLabel.value,
                        },
                  payload: OrmRepository.buildPartItemPayload(
                      controller.partSubGroupId.value),
                  onChanged: (val) {
                    if (val == null || val.isEmpty) {
                      controller.partItemId.value = '';
                      controller.partItemLabel.value = '';
                      controller.fetchAvailableStock();
                    }
                  },
                  onOptionSelected: (opt) {
                    if (opt is Map) {
                      controller.partItemId.value = opt['id']?.toString() ?? '';
                      controller.partItemLabel.value =
                          opt['nameCode']?.toString() ?? '';
                      if (controller.partGroupId.value.isEmpty &&
                          opt['itemGroupId'] != null) {
                        controller.partGroupId.value =
                            opt['itemGroupId'].toString();
                      }
                      controller.fetchAvailableStock();
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Dynamic Fields based on Source Type (STORE vs MARKET)
              if (controller.partSourceType.value == 'STORE') ...[
                // Location Dropdown
                LazyMockupSearchableDropdown<String>(
                  label: 'Location *',
                  hint: 'Select Location',
                  value: controller.partLocationId.value.isEmpty
                      ? null
                      : controller.partLocationId.value,
                  endpoint: Endpoints.searchLocation(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: controller.partLocationId.value.isEmpty
                      ? null
                      : {
                          'id': controller.partLocationId.value,
                          'nameCode': controller.partLocationName.value,
                        },
                  payload: OrmRepository.locationDropdownPayload,
                  onChanged: (val) {
                    if (val == null || val.isEmpty) {
                      controller.partLocationId.value = '';
                      controller.partLocationName.value = '';
                      controller.partStoreId.value = '';
                      controller.partStoreName.value = '';
                      controller.fetchAvailableStock();
                    }
                  },
                  onOptionSelected: (opt) {
                    if (opt is Map) {
                      controller.partLocationId.value =
                          opt['id']?.toString() ?? '';
                      controller.partLocationName.value =
                          opt['nameCode']?.toString() ??
                              opt['branchName']?.toString() ??
                              '';
                      controller.partStoreId.value = '';
                      controller.partStoreName.value = '';
                      controller.fetchAvailableStock();
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Store Dropdown (dependent on Location)
                LazyMockupSearchableDropdown<String>(
                  label: 'Store *',
                  hint: 'Select Store',
                  value: controller.partStoreId.value.isEmpty
                      ? null
                      : controller.partStoreId.value,
                  endpoint: Endpoints.searchStore(),
                  optionLabel: 'storeName',
                  optionValue: 'id',
                  labelField: 'storeName',
                  selectedOptionData: controller.partStoreId.value.isEmpty
                      ? null
                      : {
                          'id': controller.partStoreId.value,
                          'storeName': controller.partStoreName.value,
                        },
                  payload: OrmRepository.buildStoreDropdownPayload(
                      controller.partLocationId.value),
                  onChanged: (val) {
                    if (val == null || val.isEmpty) {
                      controller.partStoreId.value = '';
                      controller.partStoreName.value = '';
                      controller.fetchAvailableStock();
                    }
                  },
                  onOptionSelected: (opt) {
                    if (opt is Map) {
                      controller.partStoreId.value =
                          opt['id']?.toString() ?? '';
                      controller.partStoreName.value =
                          opt['storeName']?.toString() ?? '';
                      controller.fetchAvailableStock();
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Stock Status Dropdown
                LazyMockupSearchableDropdown<String>(
                  label: 'Stock Status *',
                  hint: 'Select Stock Status',
                  value: controller.partStockStatusId.value.isEmpty
                      ? null
                      : controller.partStockStatusId.value,
                  endpoint: Endpoints.stockStatus(),
                  optionLabel: 'status',
                  optionValue: 'id',
                  labelField: 'status',
                  selectedOptionData: controller.partStockStatusId.value.isEmpty
                      ? null
                      : {
                          'id': controller.partStockStatusId.value,
                          'status': controller.partStockStatusName.value,
                        },
                  payload: OrmRepository.stockStatusDropdownPayload,
                  onChanged: (val) {
                    if (val == null || val.isEmpty) {
                      controller.partStockStatusId.value = '';
                      controller.partStockStatusName.value = '';
                      controller.fetchAvailableStock();
                    }
                  },
                  onOptionSelected: (opt) {
                    if (opt is Map) {
                      controller.partStockStatusId.value =
                          opt['id']?.toString() ?? '';
                      controller.partStockStatusName.value =
                          opt['status']?.toString() ??
                              opt['nameCode']?.toString() ??
                              '';
                      controller.fetchAvailableStock();
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Inventory Status Dropdown
                LazyMockupSearchableDropdown<String>(
                  label: 'Inventory Status *',
                  hint: 'Select Inventory Status',
                  value: controller.partInventoryStatusId.value.isEmpty
                      ? null
                      : controller.partInventoryStatusId.value,
                  endpoint: Endpoints.inventoryStatus(),
                  optionLabel: 'status',
                  optionValue: 'id',
                  labelField: 'status',
                  selectedOptionData:
                      controller.partInventoryStatusId.value.isEmpty
                          ? null
                          : {
                              'id': controller.partInventoryStatusId.value,
                              'status':
                                  controller.partInventoryStatusName.value,
                            },
                  payload: OrmRepository.stockStatusDropdownPayload,
                  onChanged: (val) {
                    if (val == null || val.isEmpty) {
                      controller.partInventoryStatusId.value = '';
                      controller.partInventoryStatusName.value = '';
                      controller.fetchAvailableStock();
                    }
                  },
                  onOptionSelected: (opt) {
                    if (opt is Map) {
                      controller.partInventoryStatusId.value =
                          opt['id']?.toString() ?? '';
                      controller.partInventoryStatusName.value =
                          opt['status']?.toString() ??
                              opt['nameCode']?.toString() ??
                              '';
                      controller.fetchAvailableStock();
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Available Qty (Read Only)
                CustomTextField(
                  label: 'Available Qty',
                  controller: controller.partAvailableQtyCtrl,
                  readOnly: true,
                  hintText: '0',
                ),
                const SizedBox(height: 16),

                // Equipment Quantity & Old Part Req. Checkbox Row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CustomTextField(
                        label: 'Equipment Quantity *',
                        controller: controller.partQtyCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        hintText: '1',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: CustomRadioTile(
                          label: 'Old Part Req.',
                          value: controller.partOldPartsRequired.value,
                          onChanged: (val) =>
                              controller.partOldPartsRequired.value = val,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // MARKET Mode
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Equipment Qty *',
                        controller: controller.partQtyCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        hintText: '1',
                        onChanged: (v) => controller.recalculateMarketAmounts(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Unit Rate *',
                        controller: controller.partUnitRateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        hintText: '0.00',
                        onChanged: (v) => controller.recalculateMarketAmounts(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Taxable Amount & GST (%) Row
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Taxable Amount',
                        controller: controller.partTaxableAmountCtrl,
                        readOnly: true,
                        hintText: '0.00',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'GST (%)',
                        controller: controller.partGstPercentageCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        hintText: '18',
                        onChanged: (v) => controller.recalculateMarketAmounts(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // GST Amount & Total Amount Row
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'GST Amount',
                        controller: controller.partGstAmountCtrl,
                        readOnly: true,
                        hintText: '0.00',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Total Amount',
                        controller: controller.partTotalAmountCtrl,
                        readOnly: true,
                        hintText: '0.00',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Old Part Required Checkbox Row
                CustomRadioTile(
                  label: 'Old Part Req.',
                  value: controller.partOldPartsRequired.value,
                  onChanged: (val) =>
                      controller.partOldPartsRequired.value = val,
                ),
              ],
            ],
          );
        });
      },
    );
  }

  Widget _buildBooleanRadioBox(
    ThemeData theme, {
    required String label,
    required bool currentValue,
    required ValueChanged<bool> onChanged,
  }) {
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 10,
              letterSpacing: 1.1,
              color: colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: RadioGroup<bool>(
            groupValue: currentValue,
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
            child: Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(false),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<bool>(
                        value: false,
                        activeColor: colorScheme.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        'No',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(true),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<bool>(
                        value: true,
                        activeColor: colorScheme.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        'Yes',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final isEdit = controller.isEditMode;
          return Text(
              isEdit ? 'orm.editRecord'.tr : 'orm.createRecord'.tr);
        }),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Vehicle Selector Row with Details Action
                        Obx(() {
                          final isTripSheetReq =
                              controller.isTripSheetRequired.value;
                          final isVehicleSelected =
                              controller.selectedTripSheetId.value.isNotEmpty ||
                                  controller.selectedVehicleId.value.isNotEmpty;

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: isTripSheetReq
                                    ? LazyMockupSearchableDropdown<String>(
                                        key: const ValueKey(
                                            'tripsheet_vehicle_dropdown'),
                                        label: '${'label.vehicle'.tr} *',
                                        hint: 'Select Vehicle',
                                        value: controller.selectedTripSheetId
                                                .value.isEmpty
                                            ? null
                                            : controller
                                                .selectedTripSheetId.value,
                                        endpoint: Endpoints.searchTripSheet(),
                                        optionLabel: 'vehicle.vehicleNumber',
                                        optionValue: 'id',
                                        labelField: 'vehicle.vehicleNumber',
                                        selectedOptionData: controller
                                                .selectedTripSheetId
                                                .value
                                                .isEmpty
                                            ? null
                                            : {
                                                'id': controller
                                                    .selectedTripSheetId.value,
                                                'vehicle': {
                                                  'vehicleNumber': controller
                                                      .selectedVehicleNumber
                                                      .value,
                                                }
                                              },
                                        payload: OrmRepository
                                            .tripSheetVehicleDropdownPayload,
                                        onChanged: (val) {
                                          if (val == null || val.isEmpty) {
                                            controller.onVehicleSelected(null);
                                          }
                                        },
                                        onOptionSelected: (opt) {
                                          if (opt is Map) {
                                            final exists = controller.vehicles
                                                .any((e) =>
                                                    e['id'] == opt['id']);
                                            if (!exists) {
                                              controller.vehicles.add(
                                                  Map<String, dynamic>.from(
                                                      opt));
                                            }
                                            controller.onVehicleSelected(
                                                opt['id']?.toString());
                                          }
                                        },
                                      )
                                    : LazyMockupSearchableDropdown<String>(
                                        key: const ValueKey(
                                            'vehicle_search_dropdown'),
                                        label: '${'label.vehicle'.tr} *',
                                        hint: 'Select Vehicle',
                                        value: controller
                                                .selectedVehicleId.value.isEmpty
                                            ? null
                                            : controller
                                                .selectedVehicleId.value,
                                        endpoint: Endpoints.searchVehicle(),
                                        optionLabel: 'vehicleNumber',
                                        optionValue: 'id',
                                        labelField: 'vehicleNumber',
                                        selectedOptionData: controller
                                                .selectedVehicleId.value.isEmpty
                                            ? null
                                            : {
                                                'id': controller
                                                    .selectedVehicleId.value,
                                                'vehicleNumber': controller
                                                    .selectedVehicleNumber
                                                    .value,
                                              },
                                        payload: OrmRepository
                                            .directVehicleDropdownPayload,
                                        onChanged: (val) {
                                          if (val == null || val.isEmpty) {
                                            controller.onVehicleSelected(null);
                                          }
                                        },
                                        onOptionSelected: (opt) {
                                          if (opt is Map) {
                                            final exists = controller.vehicles
                                                .any((e) =>
                                                    e['id'] == opt['id']);
                                            if (!exists) {
                                              controller.vehicles.add(
                                                  Map<String, dynamic>.from(
                                                      opt));
                                            }
                                            controller.onVehicleSelected(
                                                opt['id']?.toString());
                                          }
                                        },
                                      ),
                              ),
                              if (isVehicleSelected) ...[
                                const SizedBox(width: 8),
                                Container(
                                  height: 38,
                                  width: 38,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border:
                                        Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () =>
                                          _showVehicleDetailsDialog(context),
                                      child: Icon(
                                        Icons.visibility_outlined,
                                        color: theme.primaryColor,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        }),
                        const SizedBox(height: 16),

                        // Maintenance Supervisor Selector
                        Obx(() => LazyMockupSearchableDropdown<String>(
                              label: '${'label.maintenanceSupervisor'.tr} *',
                              hint: 'Select Maintenance Supervisor',
                              value:
                                  controller.selectedSupervisorId.value.isEmpty
                                      ? null
                                      : controller.selectedSupervisorId.value,
                              endpoint: Endpoints.searchUser(),
                              optionLabel: 'nameCode',
                              optionValue: 'id',
                              labelField: 'nameCode',
                              selectedOptionData:
                                  controller.selectedSupervisorId.value.isEmpty
                                      ? null
                                      : {
                                          'id': controller
                                              .selectedSupervisorId.value,
                                          'nameCode': controller
                                              .selectedSupervisorName.value,
                                        },
                              payload: OrmRepository.buildSupervisorPayload(
                                branchId: controller.selectedBranchId.value,
                                roleName: controller.supervisorRoleName.value,
                              ),
                              onChanged: (val) => controller
                                  .selectedSupervisorId.value = val ?? '',
                              onOptionSelected: (opt) {
                                if (opt is Map) {
                                  controller.selectedSupervisorName.value =
                                      opt['nameCode']?.toString() ?? '';
                                }
                              },
                            )),
                        const SizedBox(height: 16),

                        // SECTION 2: ORM Details
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'label.ORMDate'.tr,
                                isRequired: true,
                                readOnly: true,
                                onTap: () =>
                                    _pickDateTime(context, controller.ormDate),
                                controller: controller.ormDateCtrl,
                                hintText: 'Select Date & Time',
                                suffixIcon: const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Obx(() => SearchableDropdown<String>(
                                    label: '${'label.ORMType'.tr} *',
                                    hint: 'Select ORM Type',
                                    value: controller
                                            .selectedOrmTypeId.value.isEmpty
                                        ? null
                                        : controller.selectedOrmTypeId.value,
                                    items: controller.ormTypes
                                        .map((t) => SearchableDropdownItem(
                                              value:
                                                  t['id']?.toString() ?? '',
                                              label: t['codeValue']
                                                      ?.toString() ??
                                                  '',
                                            ))
                                        .toList(),
                                    onChanged: (val) => controller
                                        .selectedOrmTypeId.value = val ?? '',
                                  )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // ORM Nature and Work Group Row
                        Row(
                          children: [
                            Expanded(
                              child: Obx(() => SearchableDropdown<String>(
                                    label: '${'label.ORMNature'.tr} *',
                                    hint: 'Select ORM Nature',
                                    value: controller
                                            .selectedOrmNatureId.value.isEmpty
                                        ? null
                                        : controller.selectedOrmNatureId.value,
                                    items: controller.ormNatures
                                        .map((n) => SearchableDropdownItem(
                                              value:
                                                  n['id']?.toString() ?? '',
                                              label: n['codeValue']
                                                      ?.toString() ??
                                                  '',
                                            ))
                                        .toList(),
                                    onChanged: (val) => controller
                                        .selectedOrmNatureId.value = val ?? '',
                                  )),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Obx(() => SearchableDropdown<String>(
                                    label: '${'label.itemSubGroup'.tr} *',
                                    hint: 'Select Item Sub Group',
                                    value: controller
                                            .selectedWorkGroupId.value.isEmpty
                                        ? null
                                        : controller.selectedWorkGroupId.value,
                                    items: controller.workGroups.map((wg) {
                                      final label = wg['nameCode']?.toString() ??
                                          wg['itemSubGroupName']?.toString() ??
                                          wg['itemWorkSubGroup']
                                                  ?['codeValue']
                                              ?.toString() ??
                                          '';
                                      return SearchableDropdownItem(
                                        value: wg['id']?.toString() ?? '',
                                        label: label,
                                      );
                                    }).toList(),
                                    onChanged: (val) =>
                                        controller.onWorkGroupSelected(val),
                                  )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Work Item (Shown only when Work Group is selected)
                        Obx(() {
                          final hasWorkGroup =
                              controller.selectedWorkGroupId.value.isNotEmpty;
                          if (!hasWorkGroup) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SearchableDropdown<String>(
                                label: 'label.workItem'.tr,
                                hint: 'Select Work Item',
                                value:
                                    controller.selectedWorkItemId.value.isEmpty
                                        ? null
                                        : controller.selectedWorkItemId.value,
                                items: controller.workItems.map((wi) {
                                  final label = wi['nameCode']
                                              ?.toString()
                                              .trim()
                                              .isNotEmpty ==
                                          true
                                      ? wi['nameCode'].toString()
                                      : (wi['itemName']?.toString() ??
                                          wi['itemCode']?.toString() ??
                                          '');
                                  return SearchableDropdownItem(
                                    value: wi['id']?.toString() ?? '',
                                    label: label,
                                  );
                                }).toList(),
                                isLoading: controller.isLoadingWorkItems.value,
                                onChanged: (val) => controller
                                    .selectedWorkItemId.value = val ?? '',
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }),

                        CompositedTransformTarget(
                          link: controller.locationLayerLink,
                          child: CustomTextField(
                            label: 'label.ORMPlace'.tr,
                            controller: controller.ormPlaceCtrl,
                            onChanged: (val) =>
                                controller.onLocationQueryChanged(val),
                            hintText: 'Search location (e.g. Hauz Khas, Delhi)',
                            prefixIcon: const Icon(Icons.location_on_outlined,
                                size: 18),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Nearest City Selector
                        Obx(() => LazyMockupSearchableDropdown<String>(
                              label: 'label.nearestCity'.tr,
                              hint: 'Select Nearest City',
                              value:
                                  controller.selectedNearestCityId.value.isEmpty
                                      ? null
                                      : controller.selectedNearestCityId.value,
                              endpoint: Endpoints.searchCity(),
                              optionLabel: 'name',
                              optionValue: 'id',
                              labelField: 'name',
                              selectedOptionData:
                                  controller.selectedNearestCityId.value.isEmpty
                                      ? null
                                      : {
                                          'id': controller
                                              .selectedNearestCityId.value,
                                          'name': controller
                                              .selectedNearestCityName.value,
                                        },
                              payload: OrmRepository.cityDropdownPayload,
                              onChanged: (val) {
                                if (val == null || val.isEmpty) {
                                  controller.onCitySelected(null);
                                }
                              },
                              onOptionSelected: (opt) {
                                if (opt is Map) {
                                  final exists = controller.cities
                                      .any((e) => e['id'] == opt['id']);
                                  if (!exists) {
                                    controller.cities
                                        .add(Map<String, dynamic>.from(opt));
                                  }
                                  controller
                                      .onCitySelected(opt['id']?.toString());
                                }
                              },
                            )),
                        const SizedBox(height: 16),

                        Obx(() {
                          final hasNearestCity =
                              controller.selectedNearestCityId.value.isNotEmpty;
                          if (hasNearestCity) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'label.nearestBranch'.tr,
                                        controller: controller.nearestBranchCtrl,
                                        readOnly: true,
                                        hintText: '-',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'label.requestedAmount'.tr,
                                        isRequired: true,
       
                                        controller: controller.approxAmountCtrl,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                                decimal: true),
                                        hintText: 'placeholder.approxAmount'.tr,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomTextField(
                                  label: 'label.requestedAmount'.tr,
                                  isRequired: true,
 
                                  controller: controller.approxAmountCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  hintText: 'placeholder.approxAmount'.tr,
                                ),
                                const SizedBox(height: 16),
                              ],
                            );
                          }
                        }),

                        // ==========================================
                        // PAYMENT & VENDOR DETAILS (Same Line)
                        // ==========================================
                        Obx(() {
                          final isPaidByDriver = controller.paidByDriver.value;
                          final isVendorReg = controller.vendorRegistered.value;

                          final paidByDriverBox = _buildBooleanRadioBox(
                            theme,
                            label: 'orm.paidByDriver'.tr,
                            currentValue: isPaidByDriver,
                            onChanged: controller.setPaidByDriver,
                          );

                          if (isPaidByDriver) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: paidByDriverBox),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'label.amountPaid'.tr,
                                        isRequired: true,
                                        onChanged:
                                            controller.validatePaidAmount,
                                        errorText:
                                            controller.paidAmountError.value,
       
       


                                        controller: controller.paidAmountCtrl,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                                decimal: true),
                                        hintText: 'Enter Amount Paid',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: paidByDriverBox),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildBooleanRadioBox(
                                      theme,
                                      label: 'orm.vendorRegistered'.tr,
                                      currentValue: isVendorReg,
                                       onChanged: controller.setVendorRegistered,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }),

                        // 3. Vendor Dropdown - Visible ONLY when Vendor Registered is YES and Paid By Driver is NO
                        Obx(() {
                          if (controller.paidByDriver.value ||
                              !controller.vendorRegistered.value) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LazyMockupSearchableDropdown<String>(
                                label: 'label.vendor'.tr,
                                hint: 'Select Vendor',
                                isRequired: true,
                                value: controller
                                        .selectedPaidToVendorId.value.isEmpty
                                    ? null
                                    : controller.selectedPaidToVendorId.value,
                                endpoint: Endpoints.searchVendor(),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                selectedOptionData: controller
                                        .selectedPaidToVendorId.value.isEmpty
                                    ? null
                                    : {
                                        'id': controller
                                            .selectedPaidToVendorId.value,
                                        'nameCode': controller
                                            .selectedPaidToVendorName.value,
                                      },
                                onChanged: (val) {
                                  controller.selectedPaidToVendorId.value =
                                      val ?? '';
                                },
                                onOptionSelected: (opt) {
                                  if (opt is Map) {
                                    controller.selectedPaidToVendorName.value =
                                        opt['nameCode']?.toString() ??
                                            opt['vendorName']?.toString() ??
                                            '';
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }),

                        // 3b. Unregistered Vendor Fields - Visible ONLY when Vendor Registered is NO and Paid By Driver is NO
                        Obx(() {
                          if (controller.paidByDriver.value ||
                              controller.vendorRegistered.value) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'label.vendorName'.tr,
                                      isRequired: true,
     
                                      controller: controller.vendorNameCtrl,
                                      hintText: 'Enter Vendor Name',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'label.vendorAddress'.tr,
                                      isRequired: true,
     
                                      controller: controller.vendorAddressCtrl,
                                      hintText: 'Enter Vendor Address',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'label.vendorContactNo'.tr,
                                      isRequired: true,
     
                                      controller:
                                          controller.vendorContactNoCtrl,
                                      keyboardType: TextInputType.phone,
                                      maxLength: 10,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
     
                                       onChanged:
                                           controller.validateVendorContactNo,
                                      errorText:
                                          controller.vendorContactNoError.value,
                                      hintText: 'Enter Contact No',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'label.vendorEmail'.tr,
                                      isRequired: false,
                                      controller: controller.vendorEmailCtrl,
                                      keyboardType: TextInputType.emailAddress,
                                       onChanged: controller.validateVendorEmail,
                                      errorText:
                                          controller.vendorEmailError.value,
                                      hintText: 'Enter Vendor Email',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }),

                        // 4. Amount Paid Field - Visible as full-width ONLY when Paid By Driver is NO
                        Obx(() {
                          if (controller.paidByDriver.value) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextField(
                                label: 'label.amountPaid'.tr,
                                        isRequired: true,
                                        onChanged:
                                            controller.validatePaidAmount,
                                        errorText:
                                            controller.paidAmountError.value,
                                controller: controller.paidAmountCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                hintText: 'Enter Amount Paid',
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }),

                        // SECTION 3: Remarks & Comments
                        CustomTextField(
                          label: 'label.driverComments'.tr,
                          controller: controller.driverCommentsCtrl,
                          maxLines: 2,
                          hintText: 'label.driverComments'.tr,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'label.fleetSupervisorRemarks'.tr,
                          controller: controller.fleetSupervisorRemarksCtrl,
                          maxLines: 2,
                          hintText: 'label.fleetSupervisorRemarks'.tr,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'label.maintenanceSupervisorRemarks'.tr,
                          controller:
                              controller.maintenanceSupervisorRemarksCtrl,
                          maxLines: 2,
                          hintText: 'label.maintenanceSupervisorRemarks'.tr,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'label.remarks'.tr,
                          controller: controller.remarksCtrl,
                          maxLines: 3,
                          hintText: 'label.remarks'.tr,
                        ),

                        // SECTION 4: Attachments
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Obx(() => Text(
                                  '${'label.attachments'.tr.toUpperCase()} (${controller.uploadedAttachments.length})',
                                  style: TextStyle(
                                    color: colorScheme.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                )),
                            ElevatedButton.icon(
                              onPressed: () {
                                controller.clearDocumentForm();
                                controller.editingDocumentIndex.value = null;
                                _showDocumentFormDialog(context);
                              },
                              icon: const Icon(Icons.add, size: 12),
                              label: Text(
                                'orm.addDocument'.tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // List of Uploaded Documents
                        Obx(() {
                          final categorizedDocs =
                              controller.categorizedAttachments;
                          if (categorizedDocs.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Column(
                            children: categorizedDocs.entries.map((entry) {
                              final folderName = entry.key;
                              final files = entry.value;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 0,
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Folder Header Row
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF1F3FB),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(11),
                                          topRight: Radius.circular(11),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.folder_open,
                                                size: 18,
                                                color: Colors.blue,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                folderName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${files.length} Files',
                                              style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Files List within the Category
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: files.length,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      separatorBuilder: (context, index) =>
                                          const Divider(
                                              height: 1, thickness: 0.5),
                                      itemBuilder: (context, index) {
                                        final f = files[index];
                                        final name =
                                            f['name']?.toString() ?? '';
                                        final path =
                                            f['path']?.toString() ?? '';
                                        final size = f['size'] as int? ?? 0;
                                        final parentDoc =
                                            f['parentDoc'] is Map
                                                ? f['parentDoc'] as Map
                                                : null;
                                        final docNo = (f['documentNumber'] ??
                                                parentDoc?['documentNumber'] ??
                                                '')
                                            .toString()
                                            .trim();
                                        final sizeStr = size > 0
                                            ? '${(size / 1024).toStringAsFixed(1)} KB'
                                            : '—';

                                        final cleanPath = path
                                            .split('?')
                                            .first
                                            .toLowerCase();
                                        final isPdf =
                                            cleanPath.endsWith('.pdf');
                                        final isImage =
                                            cleanPath.endsWith('.png') ||
                                                cleanPath.endsWith('.jpg') ||
                                                cleanPath.endsWith('.jpeg') ||
                                                cleanPath.endsWith('.gif') ||
                                                cleanPath.endsWith('.webp') ||
                                                (path.startsWith('http') &&
                                                    !isPdf);

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  if (isImage &&
                                                      path.isNotEmpty) {
                                                    _showImagePreviewDialog(
                                                        context, path, name);
                                                  } else if (isPdf &&
                                                      path.isNotEmpty) {
                                                    _showPdfPreview(
                                                        context, path, name);
                                                  }
                                                },
                                                child: MouseRegion(
                                                  cursor:
                                                      SystemMouseCursors.click,
                                                  child: _buildFileThumbnail(f),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      docNo.isNotEmpty
                                                          ? (docNo.toLowerCase().startsWith('doc')
                                                              ? docNo
                                                              : 'Doc No: $docNo')
                                                          : name,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 12,
                                                        color: Colors.black87,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      docNo.isNotEmpty
                                                          ? '$name • $sizeStr'
                                                          : sizeStr,
                                                      style: const TextStyle(
                                                        fontSize: 10,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  color: Colors.grey,
                                                  size: 20,
                                                ),
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(),
                                                onPressed: () => controller
                                                    .deleteCategorizedFile(f),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        }),

                        // SECTION 5: Parts List & Add parts
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Obx(() => Text(
                                  '${'orm.partsList'.tr.toUpperCase()} (${controller.addedParts.length})',
                                  style: TextStyle(
                                    color: colorScheme.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                )),
                            ElevatedButton.icon(
                              onPressed: () {
                                controller.cancelEditPart();
                                _showPartFormDialog(context);
                              },
                              icon: const Icon(Icons.add, size: 12),
                              label: Text(
                                'orm.addPart'.tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Current Entries List
                        Obx(() {
                          final count = controller.addedParts.length;
                          if (count == 0) {
                            return const SizedBox.shrink();
                          }
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: count,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final part = controller.addedParts[index];
                              return Container(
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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Row 1: Header section
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary
                                            .withValues(alpha: 0.06),
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(12),
                                          topRight: Radius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE0E7FF),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '#${index + 1}',
                                              style: const TextStyle(
                                                color: Color(0xFF3730A3),
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  part.itemLabel,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: Color(0xFF1E3A8A),
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Sub Group: ${part.itemSubGroupLabel}',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: Colors.grey.shade600,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  controller.editPartFromTable(
                                                      part.uid);
                                                  _showPartFormDialog(context);
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFE2E8F0),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: const Icon(
                                                    Icons.edit_outlined,
                                                    color: Color(0xFF475569),
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              GestureDetector(
                                                onTap: () => controller
                                                    .removePartFromTable(
                                                        part.uid),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFFEE2E2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: const Icon(
                                                    Icons.delete_outline,
                                                    color: Color(0xFFDC2626),
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Row 2: Card body with Details Text
                                    Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: part.sourceType == 'STORE'
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    RichText(
                                                      text: TextSpan(
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.black87,
                                                        ),
                                                        children: [
                                                          const TextSpan(
                                                            text: 'Qty: ',
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                          ),
                                                          TextSpan(
                                                            text: '${part.qty}',
                                                            style:
                                                                const TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                              color: Colors
                                                                  .black54,
                                                            ),
                                                          ),
                                                          if (part.availableQty >
                                                              0) ...[
                                                            const TextSpan(
                                                              text:
                                                                  '  |  Avail: ',
                                                              style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                            TextSpan(
                                                              text:
                                                                  '${part.availableQty}',
                                                              style:
                                                                  const TextStyle(
                                                                fontStyle:
                                                                    FontStyle
                                                                        .italic,
                                                                color: Colors
                                                                    .black54,
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                    RichText(
                                                      text: TextSpan(
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.black87,
                                                        ),
                                                        children: [
                                                          const TextSpan(
                                                            text:
                                                                'Return Required: ',
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                          ),
                                                          TextSpan(
                                                            text: part
                                                                    .oldPartsRequired
                                                                ? 'Yes'
                                                                : 'No',
                                                            style:
                                                                const TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                              color: Colors
                                                                  .black54,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        'Loc: ${part.locationName ?? '-'}  •  Store: ${part.storeName ?? '-'}',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: Colors
                                                              .grey.shade600,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 8,
                                                          vertical: 2.5),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFEFF6FF),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFBFDBFE),
                                                        ),
                                                      ),
                                                      child: const Text(
                                                        'STORE',
                                                        style: TextStyle(
                                                          fontSize: 9.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: Color(
                                                              0xFF1D4ED8),
                                                          letterSpacing: 0.4,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    RichText(
                                                      text: TextSpan(
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.black87,
                                                        ),
                                                        children: [
                                                          const TextSpan(
                                                            text: 'Qty: ',
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                          ),
                                                          TextSpan(
                                                            text: '${part.qty}',
                                                            style:
                                                                const TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                              color: Colors
                                                                  .black54,
                                                            ),
                                                          ),
                                                          const TextSpan(
                                                            text: '  |  Rate: ',
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                          ),
                                                          TextSpan(
                                                            text:
                                                                '₹${part.unitRate}',
                                                            style:
                                                                const TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                              color: Colors
                                                                  .black54,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    RichText(
                                                      text: TextSpan(
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.black87,
                                                        ),
                                                        children: [
                                                          const TextSpan(
                                                            text: 'Total: ',
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Color(
                                                                  0xFF2E7D32),
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text:
                                                                '₹${part.totalAmount}',
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Color(
                                                                  0xFF2E7D32),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        'Taxable: ₹${part.taxableAmount}  |  GST (${part.gstPercentage}%): ₹${part.gstAmount}  |  Return: ${part.oldPartsRequired ? 'Yes' : 'No'}',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: Colors
                                                              .grey.shade600,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 8,
                                                          vertical: 2.5),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFFEF3C7),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFFCD34D),
                                                        ),
                                                      ),
                                                      child: const Text(
                                                        'MARKET',
                                                        style: TextStyle(
                                                          fontSize: 9.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: Color(
                                                              0xFFB45309),
                                                          letterSpacing: 0.4,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Sticky Bottom Actions Row (CommonFormActionBar)
                Obx(() {
                  final busy = controller.isSaving.value ||
                      controller.isSubmitting.value;
                  return CommonFormActionBar(
                    onSave: busy
                        ? null
                        : () => controller.submit(submitFlag: false),
                    saveLabel: controller.isEditMode
                        ? 'buttons.update'.tr
                        : 'buttons.save'.tr,
                    isSaving: controller.isSaving.value,
                    showSave: true,
                    onSubmit:
                        busy ? null : () => controller.submit(submitFlag: true),
                    isSubmitting: controller.isSubmitting.value,
                    showSubmit: true,
                  );
                }),
              ],
            ),

            // Floating Dropdown Overlay for Autocomplete suggestions
            Positioned(
              width: MediaQuery.of(context).size.width - 40,
              child: CompositedTransformFollower(
                link: controller.locationLayerLink,
                showWhenUnlinked: false,
                targetAnchor: Alignment.bottomLeft,
                followerAnchor: Alignment.topLeft,
                child: Obx(() {
                  if (controller.isLoadingLocations.value) {
                    return Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      color: theme.cardColor,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  if (controller.locationSuggestions.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    color: theme.cardColor,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.locationSuggestions.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final loc = controller.locationSuggestions[index];
                          final formattedAddress =
                              loc['formattedAddress']?.toString() ?? '';
                          final city = loc['city']?.toString() ?? '';
                          final state = loc['state']?.toString() ?? '';
                          final subtitle = city.isNotEmpty && state.isNotEmpty
                              ? '$city, $state'
                              : (city.isNotEmpty ? city : state);

                          return ListTile(
                            leading: const Icon(
                              Icons.location_on_outlined,
                              color: Colors.grey,
                              size: 18,
                            ),
                            title: Text(
                              formattedAddress,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            subtitle: subtitle.isNotEmpty
                                ? Text(
                                    subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                            dense: true,
                            onTap: () => controller.selectLocation(loc),
                          );
                        },
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      }),
    );
  }

  // ==========================================
  // VIEW RENDER HELPERS
  // ==========================================

  Widget _buildSelectedFilePreview(String path, VoidCallback onDelete) {
    final cleanPath = path.split('?').first.toLowerCase();
    final isImage = cleanPath.endsWith('.png') ||
        cleanPath.endsWith('.jpg') ||
        cleanPath.endsWith('.jpeg') ||
        cleanPath.endsWith('.gif') ||
        cleanPath.endsWith('.webp');

    final isUrl = path.startsWith('http');

    Widget imageWidget;
    if (isImage) {
      imageWidget = isUrl
          ? Image.network(
              path,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image, size: 20),
            )
          : Image.file(
              File(path),
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image, size: 20),
            );
    } else {
      imageWidget = const Icon(Icons.description_rounded,
          color: Color(0xFF8B5CF6), size: 24);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
            color: isImage ? null : const Color(0xFFF3E8FF),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Center(child: imageWidget),
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileThumbnail(dynamic file) {
    if (file is! Map) return const SizedBox.shrink();
    final path = file['path']?.toString() ?? '';
    if (path.isEmpty) return const SizedBox.shrink();

    final isUrl = path.startsWith('http');
    final cleanPath = path.split('?').first.toLowerCase();
    final isImage = cleanPath.endsWith('.png') ||
        cleanPath.endsWith('.jpg') ||
        cleanPath.endsWith('.jpeg') ||
        cleanPath.endsWith('.gif') ||
        cleanPath.endsWith('.webp');

    if (isImage) {
      final Widget imageWidget = isUrl
          ? Image.network(
              path,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image, size: 20),
            )
          : Image.file(
              File(path),
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image, size: 20),
            );

      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            width: 48,
            height: 48,
            child: imageWidget,
          ),
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.description_rounded,
        color: Color(0xFF8B5CF6),
        size: 24,
      ),
    );
  }

  void _showImagePreviewDialog(
      BuildContext context, String path, String title) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (context) {
        final isNetwork = path.startsWith('http');
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: isNetwork
                        ? Image.network(
                            path,
                            fit: BoxFit.contain,
                            errorBuilder: (c, o, s) => const Icon(
                              Icons.broken_image,
                              color: Colors.white,
                              size: 64,
                            ),
                          )
                        : Image.file(
                            File(path),
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 4,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showPdfPreview(
      BuildContext context, String path, String title) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final Uint8List pdfBytes = await controller.loadPdfBytes(path);
      if (context.mounted) {
        Navigator.pop(context);
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: title,
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
      }
      Get.snackbar(
        'Error',
        'Could not open PDF document: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }
}