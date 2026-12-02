import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/inputs/custom_edit_field.dart';
import 'package:transportation/core/widgets/inputs/custom_read_only_field.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../controllers/gsrn_controller.dart';
import '../controllers/gsrn_confirmation_dialog.dart';

class GsRnFormScreen extends StatelessWidget {
  const GsRnFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GsRnController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72.0),
        child: Obx(() => GradientAppBar(
          title: controller.isEditMode ? 'Edit GSRN' : 'GSRN Form',
          leading: Center(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.0),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                child: const Center(child: Icon(Icons.arrow_back, size: 20, color: AppColors.white)),
              ),
            ),
          ),
        )),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildForm(controller, theme),
                  const SizedBox(height: 20),
                  _buildDetailsSection(context, controller, theme),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          Obx(() {
            final isSubmitted = controller.currentStatus.value.toLowerCase() == 'submitted';
            final isSaving = controller.isSaving.value;
            final isSubmittingFinal = controller.isSubmittingFinal.value;
            final isAnySubmitting = controller.isAnySubmitting;

            if (isSubmitted) {
              return CommonFormActionBar(
                onSubmit: isAnySubmitting ? null : () => controller.submit(isFinal: false),
                submitLabel: 'Update',
                submitIcon: Icons.save_outlined,
                submitColor: theme.primaryColor,
                isSubmitting: isSaving,
                showSubmit: true,
              );
            }

            return CommonFormActionBar(
              onSaveDraft: isAnySubmitting ? null : () => controller.submit(isFinal: false),
              saveDraftLabel: controller.isEditMode ? 'Update' : 'Save As Draft',
              saveDraftIcon: Icons.save_outlined,
              isSavingDraft: isSaving,
              saveDraftUsePrimaryColor: true,
              showSaveDraft: true,

              onSubmit: isAnySubmitting ? null : () => controller.submit(isFinal: true),
              submitLabel: 'Submit',
              submitIcon: Icons.check_circle_outline,
              submitColor: theme.primaryColor,
              isSubmitting: isSubmittingFinal,
              showSubmit: true,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildForm(GsRnController controller, ThemeData theme) {
    return Column(
      children: [
        Obx(() {
          final isPo = controller.isPoAvailable.value;
          final isRemould = controller.selectedGsRnTypeData['codeValue'] == 'Remould';
          final isClaim = controller.selectedGsRnTypeData['codeValue'] == 'Claim';
          final isRo = controller.selectedGsRnTypeData['codeValue'] == 'RO';
          final isOrderDriven = isPo || isRemould || isClaim || isRo;
          final hasBranch = controller.branchId.value.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _lazyDropdown<String>(
                label: "GSRN Type *",
                value: controller.gsrnTypeId.value.isEmpty ? null : controller.gsrnTypeId.value,
                endpoint: Endpoints.searchGeneralCode(),
                optionLabel: "codeValue",
                optionValue: "id",
                labelField: "codeValue",
                payload: const {
                  "sortOrder": "asc",
                  "sortBy": "codeValue",
                  "select": {"id": true, "codeValue": true},
                  "filters": {"codeType": "GSRNType"},
                  "page": 1,
                  "limit": 10
                },
                onChanged: (value) {},
                onOptionSelected: (selectedOption) {
                  if (selectedOption != null) {
                    final newCodeValue = selectedOption['codeValue'] ?? '';
                    final isNewPo = newCodeValue == 'PO';
                    final isNewRemould = newCodeValue == 'Remould';
                    final isNewClaim = newCodeValue == 'Claim';
                    final isNewRo = newCodeValue == 'RO';

                    final oldType = controller.selectedGsRnTypeData['codeValue'];
                    final isOldTyreDriven = oldType == 'Remould' || oldType == 'Claim';
                    final isNewTyreDriven = isNewRemould || isNewClaim;

                    if (controller.gsrnTypeId.value.isNotEmpty &&
                        (controller.isPoAvailable.value != isNewPo ||
                            isOldTyreDriven != isNewTyreDriven ||
                            (oldType == 'RO') != isNewRo ||
                            (isOldTyreDriven && isNewTyreDriven && oldType != newCodeValue))) {
                      showGsRnConfirmationDialog(
                        title: "Reset Warning",
                        message: "Changing GSRN Type will reset all current line items and form data. Do you want to proceed?",
                        onConfirm: () {
                          controller.resetForm();
                          controller.gsrnTypeId.value = selectedOption['id'] ?? '';
                          controller.selectedGsRnTypeData.assignAll(Map<String, dynamic>.from(selectedOption));
                          controller.isPoAvailable.value = isNewPo;
                        },
                      );
                    } else {
                      controller.gsrnTypeId.value = selectedOption['id'] ?? '';
                      controller.selectedGsRnTypeData.assignAll(Map<String, dynamic>.from(selectedOption));
                      controller.isPoAvailable.value = isNewPo;
                    }
                  }
                },
                selectedOptionData: controller.selectedGsRnTypeData.isEmpty ? null : Map<String, dynamic>.from(controller.selectedGsRnTypeData),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPo)...[
                    Expanded(
                      child: _lazyDropdown<String>(
                        label: "PO Number *",
                        value: controller.poId.value.isEmpty ? null : controller.poId.value,
                        endpoint: Endpoints.searchPo(),
                        optionLabel: "poNumber",
                        optionValue: "id",
                        labelField: "poNumber",
                        payload: const {
                          "sortBy": "poNumber",
                          "sortOrder": "asc",
                          "filters": {
                            "status": {
                              "codeValue": {"in": ["Short Closed", "Approved"]}
                            }
                          },
                          "include": {
                            "status": true,
                            "branch": {"select": {"id": true, "nameCode": true}},
                            "vendor": {"select": {"id": true, "nameCode": true}},
                            "itemGroup": {"select": {"id": true, "nameCode": true}},
                            "deliveryStore": {"select": {"id": true, "storeName": true}},
                            "PODetails": {
                              "include": {
                                "lineStatus": {"select": {"codeValue": true}},
                                "item": {"select": {"nameCode": true, "serialNumber": true}},
                                "itemSubGroup": {"select": {"nameCode": true}}
                              }
                            },
                            "itemNature": {"select": {"codeValue": true}}
                          }
                        },
                        onChanged: (value) => controller.poId.value = value ?? '',
                        onOptionSelected: (selectedOption) => controller.onPoSelected(selectedOption),
                        selectedOptionData: controller.selectedPoData.isEmpty ? null : controller.poId.value.isEmpty ? null : controller.selectedPoData,
                      ),
                    )
                  ] else if (isRemould) ... [
                    Expanded(
                      child: _lazyDropdown<String>(
                        label: "Tyre Order *",
                        value: controller.tyreOrderId.value.isEmpty ? null : controller.tyreOrderId.value,
                        endpoint: Endpoints.searchOrderTyre(),
                        optionLabel: "billNo",
                        optionValue: "id",
                        labelField: "billNo",
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "billNo",
                          "filters": {
                            "orderType": "Remould",
                            "status": {"codeValue": "Dispatched"}
                          },
                          "select": {
                            "id": true,
                            "billNo": true,
                            "billDate": true,
                            "vendor": {"select": {"id": true, "nameCode": true}},
                            "location": {"select": {"id": true, "nameCode": true}},
                            "store": {"select": {"id": true, "storeName": true}}
                          }
                        },
                        onChanged: (value) {},
                        onOptionSelected: (selectedOption) => controller.onTyreOrderSelected(selectedOption),
                        selectedOptionData: controller.selectedTyreOrderData.isEmpty ? null : controller.tyreOrderId.value.isEmpty ? null : controller.selectedTyreOrderData,
                      ),
                    ),
                  ] else if (isClaim) ... [
                    Expanded(
                      child: _lazyDropdown<String>(
                        label: "Tyre Order (Claim) *",
                        value: controller.tyreOrderId.value.isEmpty ? null : controller.tyreOrderId.value,
                        endpoint: Endpoints.searchOrderTyre(),
                        optionLabel: "billNo",
                        optionValue: "id",
                        labelField: "billNo",
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "billNo",
                          "page": 1,
                          "limit": 10,
                          "filters": {
                            "orderType": "Claim",
                            "status": {"codeValue": "Dispatched"}
                          },
                          "select": {
                            "id": true,
                            "billNo": true,
                            "billDate": true,
                            "vendor": {"select": {"id": true, "nameCode": true}},
                            "location": {"select": {"id": true, "nameCode": true}},
                            "store": {"select": {"id": true, "storeName": true}}
                          }
                        },
                        onChanged: (value) {},
                        onOptionSelected: (selectedOption) => controller.onTyreOrderSelected(selectedOption),
                        selectedOptionData: controller.selectedTyreOrderData.isEmpty ? null : controller.tyreOrderId.value.isEmpty ? null : controller.selectedTyreOrderData,
                      ),
                    ),
                  ] else if (isRo) ... [
                    Expanded(
                      child: _lazyDropdown<String>(
                        label: "Repair Order *",
                        value: controller.repairOrderId.value.isEmpty ? null : controller.repairOrderId.value,
                        endpoint: Endpoints.searchRepairOrder(),
                        optionLabel: "roNumber",
                        optionValue: "id",
                        labelField: "roNumber",
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "roNumber",
                          "page": 1,
                          "limit": 10,
                          "filters": {"status": {"codeValue": "Dispatched"}}
                        },
                        onChanged: (value) {},
                        onOptionSelected: (selectedOption) => controller.onRoSelected(selectedOption),
                        selectedOptionData: controller.selectedRoData.isEmpty ? null : controller.repairOrderId.value.isEmpty ? null : controller.selectedRoData,
                      ),
                    ),
                  ] else
                    Expanded(
                      child: _lazyDropdown<String>(
                        label: "Vendor *",
                        value: controller.vendorId.value.isEmpty ? null : controller.vendorId.value,
                        endpoint: Endpoints.searchVendor(),
                        optionLabel: "nameCode",
                        optionValue: "id",
                        labelField: "nameCode",
                        payload: const {
                          "filters": {"status": {"codeValue": "Approved"}}
                        },
                        onChanged: (value) => controller.vendorId.value = value ?? '',
                        onOptionSelected: (selectedOption) => controller.selectedVendorData.assignAll(Map<String, dynamic>.from(selectedOption)),
                        selectedOptionData: controller.selectedVendorData.isEmpty ? null : Map<String, dynamic>.from(controller.selectedVendorData),
                      ),
                    ),
                ],
              ),
              if (isOrderDriven) ...[
                const SizedBox(height: 10),
                if ((isPo && controller.poId.value.isNotEmpty) ||
                    (isRemould && controller.tyreOrderId.value.isNotEmpty) ||
                    (isClaim && controller.tyreOrderId.value.isNotEmpty) ||
                    (isRo && controller.repairOrderId.value.isNotEmpty)) ...[
                  _buildOrderInfoCard(controller, theme),
                  const SizedBox(height: 10),
                ],
              ] else ...[
                const SizedBox(height: 10),
                _lazyDropdown<String>(
                  label: "Item Group *",
                  value: controller.itemGroupId.value.isEmpty ? null : controller.itemGroupId.value,
                  endpoint: Endpoints.searchItemGroup(),
                  optionLabel: "nameCode",
                  optionValue: "id",
                  labelField: "nameCode",
                  onChanged: (value) {},
                  onOptionSelected: (selectedOption) {
                    if (controller.lineItems.isNotEmpty && controller.itemGroupId.value != selectedOption?['id']) {
                      showGsRnConfirmationDialog(
                        title: "Reset Warning",
                        message: "Changing Item Group will remove all currently added items. Do you want to proceed?",
                        onConfirm: () => controller.onItemGroupChanged(selectedOption?['id'], selectedOption),
                      );
                    } else {
                      controller.onItemGroupChanged(selectedOption?['id'], selectedOption);
                    }
                  },
                  selectedOptionData: controller.selectedItemGroupData.isEmpty ? null : Map<String, dynamic>.from(controller.selectedItemGroupData),
                ),
                const SizedBox(height: 10),
                _lazyDropdown<String>(
                  label: "Branch *",
                  value: controller.branchId.value.isEmpty ? null : controller.branchId.value,
                  endpoint: Endpoints.searchBranch(),
                  optionLabel: "nameCode",
                  optionValue: "id",
                  labelField: "nameCode",
                  onChanged: (value) {},
                  onOptionSelected: (selectedOption) => controller.onBranchChanged(selectedOption?['id'], selectedOption),
                  selectedOptionData: controller.selectedBranchData.isEmpty ? null : Map<String, dynamic>.from(controller.selectedBranchData),
                ),
                if (hasBranch) ...[
                  const SizedBox(height: 10),
                  _lazyDropdown<String>(
                    label: "Store *",
                    hint: "Select Store",
                    value: controller.storeId.value.isEmpty ? null : controller.storeId.value,
                    endpoint: Endpoints.searchStore(),
                    optionLabel: "storeName",
                    optionValue: "id",
                    labelField: "storeName",
                    payload: {"filters": {"locationId": controller.branchId.value}},
                    onChanged: (value) => controller.storeId.value = value ?? '',
                    onOptionSelected: (selectedOption) => controller.selectedStoreData.assignAll(Map<String, dynamic>.from(selectedOption)),
                    selectedOptionData: controller.selectedStoreData.isEmpty ? null : Map<String, dynamic>.from(controller.selectedStoreData),
                  ),
                  const SizedBox(height: 10),
                ] else
                  const SizedBox(height: 10),
              ],
            ],
          );
        }),

        Obx(() {
          final basis = controller.selectedGsRnBasisData['codeValue'];
          final isInvoice = basis == "Invoice";
          final isDC = basis == "DeliveryChallan";
          final showExtra = isInvoice || isDC;

          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _lazyDropdown<String>(
                      label: "GSRN Basis *",
                      value: controller.gsrnBasisId.value.isEmpty ? null : controller.gsrnBasisId.value,
                      endpoint: Endpoints.searchGeneralCode(),
                      optionLabel: "codeValue",
                      optionValue: "id",
                      labelField: "codeValue",
                      payload: const {"filters": {"codeType": "GSRNBasis"}},
                      onChanged: (value) => controller.gsrnBasisId.value = value ?? '',
                      onOptionSelected: (selectedOption) => controller.selectedGsRnBasisData.assignAll(Map<String, dynamic>.from(selectedOption)),
                      selectedOptionData: controller.selectedGsRnBasisData.isEmpty ? null : Map<String, dynamic>.from(controller.selectedGsRnBasisData),
                    ),
                  ),
                  if (showExtra) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dateField(
                        isInvoice ? "Invoice Date" : "Delivery Challan Date",
                        isInvoice ? controller.invoiceDate : controller.deliveryChallanDate,
                      ),
                    ),
                  ],
                ],
              ),
              if (showExtra) ...[
                const SizedBox(height: 10),
                _textField(
                  isInvoice ? "Invoice No" : "Delivery Challan No",
                  isInvoice ? controller.invoiceCtrl : controller.deliveryChallanCtrl,
                ),
              ],
              const SizedBox(height: 10),
              _dateField("GSRN Date", controller.gsrnDate, isRequired: true),
            ],
          );
        }),
        const SizedBox(height: 10),
        _textField("Description", controller.descriptionCtrl),
      ],
    );
  }

  Widget _buildDetailsSection(BuildContext context, GsRnController controller, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("GSRN Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Obx(() {
              final isPo = controller.isPoAvailable.value;
              final isRemould = controller.selectedGsRnTypeData['codeValue'] == 'Remould';
              final isClaim = controller.selectedGsRnTypeData['codeValue'] == 'Claim';
              final isRo = controller.selectedGsRnTypeData['codeValue'] == 'RO';
              final isGroupSelected = controller.itemGroupId.value.isNotEmpty;
              final isDisabled = !isPo && !isRemould && !isClaim && !isRo && !isGroupSelected;

              if (isPo || isRemould || isClaim || isRo) return const SizedBox.shrink();

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: (controller.isSubmitting.value || isDisabled)
                        ? [Colors.grey.shade400, Colors.grey.shade500, Colors.grey.shade600]
                        : [
                      Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                      Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                      Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (isDisabled) {
                        showCommonDialog(
                          title: "Validation Error",
                          message: "Please select the item group",
                          isError: true,
                        );
                      } else {
                        _showItemFormDialog(context, controller, theme);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text("Add Item", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() => ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.lineItems.length,
          itemBuilder: (context, index) => _buildLineCard(controller, index, theme, context),
        )),
      ],
    );
  }

  void _showItemFormDialog(BuildContext context, GsRnController controller, ThemeData theme, {int? index}) {
    final isEdit = index != null;
    final lineItem = isEdit ? controller.lineItems[index].clone() : GsRnLineItem();

    lineItem.isEditingStockStatus.value = false;
    lineItem.isEditingInvStatus.value = false;

    if (!isEdit) {
      if (controller.defaultInventoryStatus.value == null) controller.fetchDefaultInventoryStatus();
      if (controller.defaultStockStatus.value == null) controller.fetchDefaultStockStatus();

      once(controller.defaultInventoryStatus, (val) {
        if (val != null && lineItem.inventoryStatusId.value == null) {
          lineItem.inventoryStatusId.value = val['id'];
          lineItem.selectedInvStatusData.value = Map<String, dynamic>.from(val);
        }
      });
      once(controller.defaultStockStatus, (val) {
        if (val != null && lineItem.stockStatusId.value == null) {
          lineItem.stockStatusId.value = val['id'];
          lineItem.selectedStockStatusData.value = Map<String, dynamic>.from(val);
        }
      });

      if (controller.defaultInventoryStatus.value != null) {
        lineItem.inventoryStatusId.value = controller.defaultInventoryStatus.value!['id'];
        lineItem.selectedInvStatusData.value = Map<String, dynamic>.from(controller.defaultInventoryStatus.value!);
      }
      if (controller.defaultStockStatus.value != null) {
        lineItem.stockStatusId.value = controller.defaultStockStatus.value!['id'];
        lineItem.selectedStockStatusData.value = Map<String, dynamic>.from(controller.defaultStockStatus.value!);
      }
    }

    Get.dialog(
      Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEdit ? "Edit Item" : "Add Item",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildItemFields(controller, lineItem, theme, context),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: CommonFormButton.cancel(
                        onPressed: () => Get.back(),
                        label: "Cancel",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CommonFormButton.primary(
                        label: isEdit ? "Update" : "Add",
                        backgroundColor: theme.primaryColor,
                        onPressed: () {
                          final qty = double.tryParse(lineItem.gsrnQtyCtrl.text) ?? 0;

                          if (lineItem.itemSubGroupId.value == null || lineItem.itemSubGroupId.value!.isEmpty) {
                            showCommonDialog(title: "Validation Error", message: "Please select Item Sub Group", isError: true);
                            return;
                          }
                          if (lineItem.itemId.value == null || lineItem.itemId.value!.isEmpty) {
                            showCommonDialog(title: "Validation Error", message: "Please select an Item", isError: true);
                            return;
                          }

                          // Duplicate Check
                          final isDuplicate = controller.lineItems.any((item) {
                            final itemIdx = controller.lineItems.indexOf(item);
                            return item.itemId.value == lineItem.itemId.value && (isEdit ? itemIdx != index : true);
                          });

                          if (isDuplicate) {
                            showCommonDialog(title: "Validation Error", message: "This item is already added to the list.", isError: true);
                            return;
                          }

                          if (qty <= 0) {
                            showCommonDialog(title: "Validation Error", message: "Please enter GSRN Quantity", isError: true);
                            return;
                          }
                          if (lineItem.gsrnRateCtrl.text.trim().isEmpty) {
                            showCommonDialog(title: "Validation Error", message: "Please enter GSRN Rate", isError: true);
                            return;
                          }
                          if (lineItem.stockStatusId.value == null || lineItem.stockStatusId.value!.isEmpty) {
                            showCommonDialog(title: "Validation Error", message: "Please select Stock Status", isError: true);
                            return;
                          }
                          if (lineItem.needsSerial.value && lineItem.serialNumbers.length != qty.toInt()) {
                            showCommonDialog(title: "Validation Error", message: "Please add all required serial numbers (${qty.toInt()})", isError: true);
                            return;
                          }

                          if (!isEdit) {
                            controller.lineItems.add(lineItem.clone());
                            SnackbarHelper.clearAll();
                            SnackbarHelper.showSuccess("Item added successfully");
                            // Reset for next item
                            lineItem.resetAll();
                          } else {
                            controller.lineItems[index] = lineItem;
                            controller.lineItems.refresh();
                            Get.back();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineCard(GsRnController controller, int index, ThemeData theme, BuildContext context) {
    final lineItem = controller.lineItems[index];
    final isRemould = controller.selectedGsRnTypeData['codeValue'] == 'Remould';
    final isClaim = controller.selectedGsRnTypeData['codeValue'] == 'Claim';
    final isRo = controller.selectedGsRnTypeData['codeValue'] == 'RO';

    return CommonItemCard(
      index: index + 1,
      margin: const EdgeInsets.only(bottom: 16),
      titleWidget: Obx(() => Text(
        (isClaim || isRemould)
            ? lineItem.tyreNumber.value
            : (lineItem.selectedItemData['nameCode'] ?? '---'),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      )),
      subtitle: lineItem.itemCodeCtrl.text.isNotEmpty ? lineItem.itemCodeCtrl.text : null,
      actions: [
        if (isClaim) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Same Tyre", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Obx(() => Checkbox(
                value: lineItem.sameTyre.value,
                onChanged: (val) {
                  lineItem.sameTyre.value = val ?? false;
                  if (lineItem.sameTyre.value) {
                    final autoSerial = lineItem.tyreNumber.value;
                    lineItem.serialNoCtrl.text = autoSerial;
                    lineItem.claimAmountCtrl.text = "0";
                    if (autoSerial.isNotEmpty) {
                      lineItem.serialNumbers.assignAll([autoSerial]);
                    }
                  } else {
                    lineItem.serialNoCtrl.clear();
                    lineItem.serialNumbers.clear();
                    lineItem.claimAmountCtrl.clear();
                  }
                },
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              )),
            ],
          ),
        ],
        if (!isClaim && !isRo) ...[
          if (!isRemould)
            CommonItemCardIconButton.edit(
              onTap: () => _showItemFormDialog(context, controller, theme, index: index),
            ),
          if (!controller.isPoAvailable.value && !isRemould) ...[
            const SizedBox(width: 4),
            CommonItemCardIconButton.delete(
              onTap: () => controller.removeLine(index),
            ),
          ],
        ],
      ],
      bodyPadding: const EdgeInsets.all(12),
      child: Obx(() {
        final isPo = controller.isPoAvailable.value;
        final tyreOrderLine = lineItem.tyreOrderLine.value;
        final isSameTyre = isClaim && lineItem.sameTyre.value;

        if (isRemould || isClaim || isRo) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tyreOrderLine != null) ...[
                _inlineSummary("Make / Model", "${tyreOrderLine.tyre.make} / ${tyreOrderLine.tyre.model}"),

                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _summaryRow("Initial Depth", tyreOrderLine.initialDepth.toString())),
                    const SizedBox(width: 8),
                    Expanded(child: _summaryRow("Current Depth", tyreOrderLine.currentDepth.toString())),
                    const SizedBox(width: 8),
                    Expanded(child: _summaryRow("Life", tyreOrderLine.tyre.life.toString())),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _summaryRow("Size", tyreOrderLine.tyre.size)),
                    const SizedBox(width: 8),
                    Expanded(child: _summaryRow("Current Kms", tyreOrderLine.tyre.currentKms.toString())),
                    const SizedBox(width: 8),
                    Expanded(child: _summaryRow("Total Kms", tyreOrderLine.tyre.totalKms.toString())),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _inlineSummary("GSRN UOM", tyreOrderLine?.tyre.uom.toString() ?? lineItem.uomCtrl.text)),
                  if (isRo && lineItem.needsSerial.value) ...[
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () async {
                        final qty = lineItem.gsrnQty.value.toInt();
                        final res = await SerialNumbersSheet.show(
                          context: context,
                          requiredCount: qty,
                          existingEntries: lineItem.rawSerialEntries,
                          allowScan: true,
                          allowGenerate: false,
                          allowPrint: false,
                        );
                        if (res != null) {
                          lineItem.serialNumbers.assignAll(res['serials'] as List<String>);
                          lineItem.rawSerialEntries.assignAll(res['entries'] as List<SerialEntryData>);
                          controller.lineItems.refresh();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.qr_code_scanner, size: 14, color: theme.primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              "Serials (${lineItem.serialNumbers.length}/${lineItem.gsrnQty.value.toInt()})",
                              style: TextStyle(color: theme.primaryColor, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (isClaim) ...[
                const SizedBox(height: 12),
                CustomTextField(
                  controller: lineItem.serialNoCtrl,
                  label: "Serial Number",
                  isRequired: true,
                  hintText: isSameTyre ? "Autofilled from Same Tyre" : "Enter serial number...",
                  readOnly: isSameTyre,
                  onChanged: (val) {
                    if (val.trim().isNotEmpty) {
                      lineItem.serialNumbers.assignAll([val.trim()]);
                    } else {
                      lineItem.serialNumbers.clear();
                    }
                  },
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _lazyDropdown<String>(
                      label: "STOCK STATUS *",
                      value: (lineItem.stockStatusId.value ?? '').isEmpty ? null : lineItem.stockStatusId.value,
                      endpoint: Endpoints.stockStatus(),
                      optionLabel: "status",
                      optionValue: "id",
                      labelField: "status",
                      onChanged: (val) {
                        lineItem.stockStatusId.value = val ?? '';
                      },
                      onOptionSelected: (data) {
                        if (data != null) {
                          lineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(data));
                        } else {
                          lineItem.selectedStockStatusData.clear();
                        }
                      },
                      selectedOptionData: lineItem.selectedStockStatusData.isEmpty ? null : lineItem.selectedStockStatusData,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _lazyDropdown<String>(
                      label: "INVENTORY STATUS *",
                      value: (lineItem.inventoryStatusId.value ?? '').isEmpty ? null : lineItem.inventoryStatusId.value,
                      endpoint: Endpoints.inventoryStatus(),
                      optionLabel: "status",
                      optionValue: "id",
                      labelField: "status",
                      payload: const {
                        "page": 1,
                        "limit": 10,
                        "sortBy": "status",
                        "sortOrder": "asc",
                        "select": {
                          "code": true,
                          "status": true,
                          "id": true,
                          "nameCode": true
                        },
                      },
                      onChanged: (val) {
                        lineItem.inventoryStatusId.value = val ?? '';
                      },
                      onOptionSelected: (data) {
                        if (data != null) {
                          lineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(data));
                        } else {
                          lineItem.selectedInvStatusData.clear();
                        }
                      },
                      selectedOptionData: lineItem.selectedInvStatusData.isEmpty ? null : lineItem.selectedInvStatusData,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: CustomTextField(
                      controller: isClaim
                          ? lineItem.claimAmountCtrl
                          : isRo
                          ? lineItem.gsrnQtyCtrl
                          : lineItem.gsrnRateCtrl,
                      label: isClaim ? "Claim Amount" : isRo ? "Repair Qty" : "Amount",
                      isRequired: true,
                      hintText: "Enter value...",
                      readOnly: isSameTyre,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (val) {
                        if (!isClaim && !isRo) lineItem.calculateAmount();
                        if (isRo) lineItem.gsrnQty.value = double.tryParse(val) ?? 0;
                      },
                    ),
                  ),
                  if (isRo) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: CustomTextField(
                        controller: lineItem.gsrnRateCtrl,
                        label: "Amount",
                        isRequired: true,
                        hintText: "Enter Amount...",
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (val) => lineItem.calculateAmount(),
                      ),
                    ),
                  ],
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      controller: lineItem.remarksCtrl,
                      label: "Remarks",
                      hintText: "Enter remarks...",
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        List<String> errors = [];
        if ((lineItem.itemId.value ?? '').isEmpty) errors.add("Item");
        if ((lineItem.itemSubGroupId.value ?? '').isEmpty) errors.add("Sub Group");
        if ((lineItem.stockStatusId.value ?? '').isEmpty) errors.add("Stock Status");
        if ((lineItem.inventoryStatusId.value ?? '').isEmpty) errors.add("Inv Status");
        if (lineItem.gsrnQty.value <= 0) errors.add("Valid Qty");
        if (lineItem.gsrnRateCtrl.text.trim().isEmpty) errors.add("Rate");
        if (lineItem.needsSerial.value && lineItem.serialNumbers.length != lineItem.gsrnQty.value.toInt()) {
          errors.add("Serials");
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _inlineSummary("Sub Group", lineItem.selectedSubGroupData['nameCode'] ?? '--'),
            if (lineItem.itemDescriptionCtrl.text.isNotEmpty) ...[
              const SizedBox(height: 6),
              _ExpandableRemarksText(
                prefix: "Description: ",
                text: lineItem.itemDescriptionCtrl.text,
                isItalic: false,
                color: Colors.black87,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _summaryRow("Qty", lineItem.gsrnQtyCtrl.text.isNotEmpty ? lineItem.gsrnQtyCtrl.text : lineItem.gsrnQty.value.toString(), isBold: true)),
                const SizedBox(width: 8),
                Expanded(child: _summaryRow("Rate", lineItem.gsrnRateCtrl.text.isEmpty ? '--' : lineItem.gsrnRateCtrl.text, isBold: true)),
                const SizedBox(width: 8),
                Expanded(child: _summaryRow("Amount", lineItem.amountCtrl.text.isEmpty ? '--' : lineItem.amountCtrl.text, isBold: true, color: theme.primaryColor)),
                if (isPo) ...[
                  const SizedBox(width: 8),
                  Expanded(child: _summaryRow("Make", lineItem.makeCtrl.text.isEmpty ? "--" : lineItem.makeCtrl.text)),
                ],
              ],
            ),
            if (isPo) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _summaryRow("PO Qty", lineItem.poQuantity % 1 == 0 ? lineItem.poQuantity.toInt().toString() : lineItem.poQuantity.toString())),
                  const SizedBox(width: 4),
                  Expanded(child: _summaryRow("Recv", lineItem.receivedQty % 1 == 0 ? lineItem.receivedQty.toInt().toString() : lineItem.receivedQty.toString())),
                  const SizedBox(width: 4),
                  Expanded(child: _summaryRow("Bal", lineItem.balanceQty % 1 == 0 ? lineItem.balanceQty.toInt().toString() : lineItem.balanceQty.toString())),
                  const SizedBox(width: 4),
                  Expanded(child: _summaryRow("UOM", lineItem.uomCtrl.text.isEmpty ? '--' : lineItem.uomCtrl.text)),
                ],
              ),
            ],

            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _summaryRow("Stock Status", lineItem.selectedStockStatusData['status'] ?? '--')),
                const SizedBox(width: 4),
                Expanded(child: _summaryRow("Inv Status", lineItem.selectedInvStatusData['status'] ?? '--')),
                const SizedBox(width: 4),
                Expanded(
                  child: Obx(() {
                    if (!lineItem.needsSerial.value) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "SERIALS",
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () async {
                            final qty = lineItem.gsrnQty.value.toInt();
                            final res = await SerialNumbersSheet.show(
                              context: context,
                              requiredCount: qty,
                              existingEntries: lineItem.rawSerialEntries,
                              allowScan: true,
                              allowGenerate: false,
                              allowPrint: false,
                            );
                            if (res != null) {
                              lineItem.serialNumbers.assignAll(res['serials'] as List<String>);
                              lineItem.rawSerialEntries.assignAll(res['entries'] as List<SerialEntryData>);
                              controller.lineItems.refresh();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.05),
                              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.qr_code_scanner, size: 14, color: theme.primaryColor),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    "${lineItem.serialNumbers.length}/${lineItem.gsrnQty.value.toInt()}",
                                    style: TextStyle(color: theme.primaryColor, fontSize: 11, fontWeight: FontWeight.w900),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),

            // Row 5: Remarks
            if (lineItem.remarksCtrl.text.isNotEmpty) ...[
              const SizedBox(height: 16),
              _summaryRow("Remarks", lineItem.remarksCtrl.text),
            ],

            if (errors.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.red.shade100),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Missing: ${errors.join(', ')}",
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildOrderInfoCard(GsRnController controller, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _inlineOrderInfo("Vendor", controller.selectedVendorData['nameCode'] ?? '--', theme),
          const SizedBox(height: 8),
          _inlineOrderInfo("Item Group", controller.selectedItemGroupData['nameCode'] ?? '--', theme),
          const SizedBox(height: 8),
          _inlineOrderInfo("Branch", controller.selectedBranchData['nameCode'] ?? '--', theme),
          const SizedBox(height: 8),
          _inlineOrderInfo("Store", controller.selectedStoreData['storeName'] ?? '--', theme),
        ],
      ),
    );
  }

  Widget _inlineOrderInfo(String label, String value, ThemeData theme) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade700),
          ),
        ),
        const Text(" :  ", style: TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false, Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: Get.theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '--',
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _inlineSummary(String label, String value, {bool isBold = false}) {
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        text: "${label.toUpperCase()} : ",
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: Get.theme.colorScheme.primary,
        ),
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemFields(GsRnController controller, GsRnLineItem lineItem, ThemeData theme, BuildContext context) {
    return Obx(() {
      final isPo = controller.isPoAvailable.value;
      final hasItemGroup = controller.itemGroupId.value.isNotEmpty;
      final hasSubGroup = (lineItem.itemSubGroupId.value ?? '').isNotEmpty;
      final hasItem = (lineItem.itemId.value ?? '').isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- ITEM SUB GROUP SECTION ---
          if (isPo) ...[
            _ExpandableRemarksText(
              prefix: "Item Sub Group: ",
              text: lineItem.selectedSubGroupData['nameCode'] ?? '--',
              isItalic: false,
              color: Colors.black87,
            ),
            const SizedBox(height: 10),
          ] else if (hasItemGroup) ...[
            _lazyDropdown<String>(
              label: "Item Sub Group *",
              hint: "Select Item Sub Group",
              value: lineItem.itemSubGroupId.value,
              endpoint: Endpoints.searchItemSubGroup(),
              optionLabel: "nameCode",
              optionValue: "id",
              labelField: "nameCode",
              payload: controller.itemGroupId.value.isNotEmpty ? {"filters": {"itemGroupId": controller.itemGroupId.value}} : {},
              onChanged: (value) {
                if (lineItem.itemSubGroupId.value != value) {
                  lineItem.resetItem();
                  lineItem.itemSubGroupId.value = value;
                }
              },
              onOptionSelected: (selectedOption) => lineItem.selectedSubGroupData.assignAll(Map<String, dynamic>.from(selectedOption)),
              selectedOptionData: lineItem.selectedSubGroupData.isEmpty ? null : Map<String, dynamic>.from(lineItem.selectedSubGroupData),
            ),
            const SizedBox(height: 10),
          ],

          // --- ITEM SECTION (With Eye Icon) ---
          Row(
            crossAxisAlignment: isPo ? CrossAxisAlignment.center : CrossAxisAlignment.end,
            children: [
              Expanded(
                child: isPo
                    ? _ExpandableRemarksText(
                  prefix: "Item: ",
                  text: lineItem.selectedItemData['nameCode'] ?? '--',
                  isItalic: false,
                  color: Colors.black87,
                )
                    : hasSubGroup
                    ? _lazyDropdown<String>(
                  label: "Item *",
                  hint: "Select Item",
                  value: lineItem.itemId.value,
                  endpoint: Endpoints.searchItem(),
                  optionLabel: "nameCode",
                  optionValue: "id",
                  labelField: "nameCode",
                  payload: lineItem.itemSubGroupId.value != null ? {"filters": {"itemSubGroupId": lineItem.itemSubGroupId.value}} : {},
                  onChanged: (value) => lineItem.itemId.value = value,
                  onOptionSelected: (selectedOption) {
                    lineItem.selectedItemData.assignAll(Map<String, dynamic>.from(selectedOption));
                    lineItem.itemId.value = selectedOption['id'];
                    lineItem.itemCodeCtrl.text = selectedOption['itemCode'] ?? '';
                    lineItem.itemDescriptionCtrl.text = selectedOption['description'] ?? '';
                    lineItem.uomCtrl.text = selectedOption['uom'] ?? '';
                    lineItem.gsrnUomCtrl.text = selectedOption['uom'] ?? '';
                    lineItem.needsSerial.value = selectedOption['serialNumber'] ?? false;
                    lineItem.serialNumbers.clear();
                  },
                  selectedOptionData: lineItem.selectedItemData.isEmpty ? null : Map<String, dynamic>.from(lineItem.selectedItemData),
                )
                    : const SizedBox.shrink(),
              ),
              if (isPo || hasItem)
                GestureDetector(
                  onTap: () => _showItemInfoDialog(context, lineItem, theme),
                  child: Container(
                    height: 38,
                    width: 40,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    child: Center(
                      child: Icon(Icons.visibility_outlined, size: 18, color: theme.primaryColor),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // --- QUANTITIES (Only for PO) ---
          if (isPo) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CustomReadOnlyField(
                    label: "PO Qty",
                    value: lineItem.poQuantity % 1 == 0 ? lineItem.poQuantity.toInt().toString() : lineItem.poQuantity.toString(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomReadOnlyField(
                    label: "Rec. Qty",
                    value: lineItem.receivedQty % 1 == 0 ? lineItem.receivedQty.toInt().toString() : lineItem.receivedQty.toString(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomReadOnlyField(
                    label: "Bal. Qty",
                    value: lineItem.balanceQty % 1 == 0 ? lineItem.balanceQty.toInt().toString() : lineItem.balanceQty.toString(),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),

          Obx(() {
            final needsSerial = lineItem.needsSerial.value;
            final qty = lineItem.gsrnQty.value.toInt();
            final filled = lineItem.serialNumbers.length;
            final isMissing = qty > 0 && filled < qty;
            final isZero = qty <= 0;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _textField("GSRN Qty", lineItem.gsrnQtyCtrl, isNumber: true, isRequired: true, onChanged: (value) {
                    lineItem.gsrnQty.value = double.tryParse(value) ?? 0.0;
                    lineItem.calculateAmount();
                    controller.lineItems.refresh();
                  }),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _textField("GSRN Rate", lineItem.gsrnRateCtrl, isNumber: true, isRequired: true, enabled: !isPo, onChanged: (_) => lineItem.calculateAmount()),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _textField("Amount", lineItem.amountCtrl, enabled: false),
                ),
                if (needsSerial) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: isZero ? null : () async {
                            final res = await SerialNumbersSheet.show(
                              context: context,
                              requiredCount: qty,
                              existingEntries: lineItem.rawSerialEntries,
                              allowGenerate: false,
                              allowPrint: false,
                            );
                            if (res != null) {
                              lineItem.serialNumbers.assignAll(res['serials'] as List<String>);
                              lineItem.rawSerialEntries.assignAll(res['entries'] as List<SerialEntryData>);
                              controller.lineItems.refresh();
                            }
                          },
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isZero
                                    ? [Colors.grey.shade400, Colors.grey.shade500, Colors.grey.shade600]
                                    : (isMissing
                                    ? [Colors.red.shade400, Colors.red.shade500, Colors.red.shade700]
                                    : [
                                  Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                                  Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                                  Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                                ]),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.qr_code_scanner, size: 14, color: Colors.white),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '$filled/$qty',
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white),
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
            );
          }),
          const SizedBox(height: 10),

          Obx(() {
            if (lineItem.isEditingStockStatus.value) {
              return _lazyDropdown<String>(
                label: "Stock Status *",
                value: lineItem.stockStatusId.value,
                endpoint: Endpoints.stockStatus(),
                optionLabel: "status",
                optionValue: "id",
                labelField: "status",
                payload: const {},
                onChanged: (value) {
                  lineItem.stockStatusId.value = value;
                  lineItem.isEditingStockStatus.value = false;
                },
                onOptionSelected: (selectedOption) => lineItem.selectedStockStatusData.assignAll(Map<String, dynamic>.from(selectedOption)),
                selectedOptionData: lineItem.selectedStockStatusData.isEmpty ? null : Map<String, dynamic>.from(lineItem.selectedStockStatusData),
              );
            }
            return CustomEditField(
              label: "Stock Status",
              value: lineItem.selectedStockStatusData['status'] ?? '--',
              isRequired: true,
              onTap: () => lineItem.isEditingStockStatus.value = true,
            );
          }),
          const SizedBox(height: 5),
          Obx(() {
            if (lineItem.isEditingInvStatus.value) {
              return _lazyDropdown<String>(
                label: "Inventory Status *",
                value: lineItem.inventoryStatusId.value,
                endpoint: Endpoints.inventoryStatus(),
                optionLabel: "status",
                optionValue: "id",
                labelField: "status",
                onChanged: (value) {
                  lineItem.inventoryStatusId.value = value;
                  lineItem.isEditingInvStatus.value = false;
                },
                onOptionSelected: (selectedOption) => lineItem.selectedInvStatusData.assignAll(Map<String, dynamic>.from(selectedOption)),
                selectedOptionData: lineItem.selectedInvStatusData.isEmpty ? null : Map<String, dynamic>.from(lineItem.selectedInvStatusData),
              );
            }
            return CustomEditField(
              label: "Inventory Status",
              value: lineItem.selectedInvStatusData['status'] ?? '--',
              isRequired: true,
              onTap: () => lineItem.isEditingInvStatus.value = true,
            );
          }),
          const SizedBox(height: 10),
          _textField("Remarks", lineItem.remarksCtrl),
        ],
      );
    });
  }

  void _showItemInfoDialog(BuildContext context, GsRnLineItem lineItem, ThemeData theme) {
    final controller = Get.find<GsRnController>();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: theme.primaryColor),
            const SizedBox(width: 10),
            const Text("Item Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _summaryRow("ITEM CODE", lineItem.itemCodeCtrl.text),
            const SizedBox(height: 16),
            if (controller.isPoAvailable.value)
              Row(
                children: [
                  Expanded(child: _summaryRow("PO UOM", lineItem.uomCtrl.text)),
                  const SizedBox(width: 12),
                  Expanded(child: _summaryRow("GSRN UOM", lineItem.gsrnUomCtrl.text)),
                ],
              )
            else
              _summaryRow("UOM", lineItem.gsrnUomCtrl.text),
            const SizedBox(height: 16),
            Text(
              "DESCRIPTION",
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: theme.primaryColor),
            ),
            const SizedBox(height: 4),
            Text(
              lineItem.itemDescriptionCtrl.text.isEmpty ? '--' : lineItem.itemDescriptionCtrl.text,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("CLOSE", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _lazyDropdown<T>({
    required String label,
    String? hint,
    required T? value,
    required Uri endpoint,
    required String optionLabel,
    required String optionValue,
    required String labelField,
    Map<String, dynamic> payload = const {},
    required ValueChanged<T?> onChanged,
    ValueChanged<dynamic>? onOptionSelected,
    Map<String, dynamic>? selectedOptionData,
  }) {
    return LazyMockupSearchableDropdown<T>(
      label: label,
      hint: hint ?? "Select ${label.replaceAll('*', '').trim()}",
      value: value,
      endpoint: endpoint,
      optionLabel: optionLabel,
      optionValue: optionValue,
      labelField: labelField,
      payload: payload,
      onChanged: onChanged,
      onOptionSelected: onOptionSelected,
      selectedOptionData: selectedOptionData,
    );
  }

  Widget _textField(String label, TextEditingController controller, {bool enabled = true, bool isNumber = false, bool isRequired = false, Function(String)? onChanged}) {
    return CustomTextField(
      controller: controller,
      label: label,
      isRequired: isRequired,
      hintText: "Enter $label",
      readOnly: !enabled,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      onChanged: onChanged,
    );
  }

  Widget _dateField(String label, Rx<DateTime?> date, {bool isRequired = false}) {
    return Obx(() {
      final controller = TextEditingController(
        text: date.value == null ? "" : DateFormat('dd-MMM-yyyy').format(date.value!),
      );
      return CustomTextField(
        controller: controller,
        label: label,
        hintText: "Select $label",
        isRequired: isRequired,
        readOnly: true,
        onTap: () async {
          final picked = await showDatePicker(
            context: Get.context!,
            initialDate: date.value ?? DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) date.value = picked;
        },
      );
    });
  }
}

class _ExpandableRemarksText extends StatefulWidget {
  final String text;
  final String prefix;
  final Color? color;
  final bool isItalic;

  const _ExpandableRemarksText({
    required this.text,
    this.prefix = '',
    this.color,
    this.isItalic = true,
  });

  @override
  State<_ExpandableRemarksText> createState() => _ExpandableRemarksTextState();
}

class _ExpandableRemarksTextState extends State<_ExpandableRemarksText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final textColor = widget.color ?? Colors.black54;

    if (text.isEmpty || text == '—') {
      return Text.rich(
        TextSpan(
          children: [
            if (widget.prefix.isNotEmpty)
              TextSpan(
                text: widget.prefix,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontStyle: FontStyle.normal,
                ),
              ),
            TextSpan(
              text: '—',
              style: TextStyle(
                fontSize: 12,
                color: textColor,
                fontStyle: widget.isItalic ? FontStyle.italic : FontStyle.normal,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    const int limit = 60;
    final bool canExpand = text.length > limit;
    final displayText = (_isExpanded || !canExpand) ? text : '${text.substring(0, limit)}... ';
    final linkText = _isExpanded ? ' Show Less' : ' Show More';

    return Text.rich(
      TextSpan(
        children: [
          if (widget.prefix.isNotEmpty)
            TextSpan(
              text: widget.prefix.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: Theme.of(context).colorScheme.primary,
                fontStyle: FontStyle.normal,
              ),
            ),
          TextSpan(
            text: text == '—' ? '—' : displayText,
            style: TextStyle(
              fontSize: 12,
              color: textColor,
              fontStyle: widget.isItalic ? FontStyle.italic : FontStyle.normal,
              height: 1.4,
            ),
          ),
          if (canExpand)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Text(
                  linkText,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}



