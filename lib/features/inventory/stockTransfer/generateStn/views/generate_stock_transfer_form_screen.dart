import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import '../controllers/generate_stock_transfer_controller.dart';
import 'widgets/stn_date_field_widget.dart';
import 'widgets/stn_line_item_dialog.dart';

class GenerateStockTransferFormScreen extends StatefulWidget {
  const GenerateStockTransferFormScreen({super.key});

  @override
  State<GenerateStockTransferFormScreen> createState() =>
      _GenerateStockTransferFormScreenState();
}

class _GenerateStockTransferFormScreenState
    extends State<GenerateStockTransferFormScreen> {
  late final StnFormController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<StnFormController>();
    controller.initForm();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72.0),
        child: Obx(
          () => GradientAppBar(
            title: c.isEditMode
                ? 'Edit Stock Transfer'.tr
                : 'Stock Transfer Form'.tr,
            leading: Center(
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  child: const Center(
                    child: Icon(Icons.arrow_back, size: 20, color: AppColors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (c.loadingEdit.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildForm(c, theme),
                    const SizedBox(height: 20),
                    _buildDetailsSection(context, c, theme),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Obx(() {
              final isSubmitting = c.isSubmitting.value;

              return CommonFormActionBar(
                onSaveDraft: isSubmitting ? null : c.saveAsDraft,
                saveDraftLabel: c.isEditMode ? 'Update'.tr : 'Save Draft'.tr,
                saveDraftIcon: Icons.save_outlined,
                isSavingDraft: isSubmitting,
                saveDraftUsePrimaryColor: true,
                showSaveDraft: true,
                onSubmit: isSubmitting ? null : c.submit,
                submitLabel: 'Submit'.tr,
                submitIcon: Icons.check_circle_outline,
                submitColor: theme.primaryColor,
                isSubmitting: isSubmitting,
                showSubmit: true,
              );
            }),
          ],
        );
      }),
    );
  }

  Widget _buildForm(StnFormController c, ThemeData theme) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StnDateFieldWidget(
            label: "Stock Transfer Date",
            date: c.stockTransferDate,
            enabled: true,
            isRequired: true,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _lazyDropdown<String>(
                  label: 'From Location *'.tr,
                  hint: 'Select From Location'.tr,
                  value: c.fromLocationId.value.isEmpty ? null : c.fromLocationId.value,
                  endpoint: Endpoints.searchLocation(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: c.fromLocationId.value.isEmpty
                      ? null
                      : {'id': c.fromLocationId.value, 'nameCode': c.fromLocationName.value},
                  payload: const {
                    "page": 1,
                    "limit": 50,
                    "sortBy": "nameCode",
                    "sortOrder": "asc",
                  },
                  onChanged: (v) {},
                  onOptionSelected: (opt) {
                    if (opt == null) {
                      c.fromLocationId.value = '';
                      c.fromLocationName.value = '';
                      c.fromStoreId.value = '';
                      c.fromStoreName.value = '';
                      c.clearLineItems();
                      return;
                    }
                    final locId = opt['id']?.toString() ?? '';
                    final name = opt['nameCode']?.toString() ?? opt['branchName']?.toString() ?? '';
                    if (c.fromLocationId.value != locId) {
                      c.fromLocationId.value = locId;
                      c.fromLocationName.value = name;
                      c.fromStoreId.value = '';
                      c.fromStoreName.value = '';
                      c.clearLineItems();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _lazyDropdown<String>(
                  label: 'From Store *'.tr,
                  hint: 'Select From Store'.tr,
                  value: c.fromStoreId.value.isEmpty ? null : c.fromStoreId.value,
                  endpoint: Endpoints.searchStore(),
                  optionLabel: 'storeName',
                  optionValue: 'id',
                  labelField: 'storeName',
                  selectedOptionData: c.fromStoreId.value.isEmpty
                      ? null
                      : {'id': c.fromStoreId.value, 'storeName': c.fromStoreName.value},
                  payload: {
                    "page": 1,
                    "limit": 50,
                    "sortBy": "storeName",
                    "sortOrder": "asc",
                    if (c.fromLocationId.value.isNotEmpty)
                      "filters": {"locationId": c.fromLocationId.value}
                  },
                  onChanged: (v) {},
                  onOptionSelected: (opt) {
                    if (opt == null) {
                      c.fromStoreId.value = '';
                      c.fromStoreName.value = '';
                      c.clearLineItems();
                      return;
                    }
                    final storeId = opt['id']?.toString() ?? '';
                    if (c.fromStoreId.value != storeId) {
                      c.fromStoreId.value = storeId;
                      c.fromStoreName.value = opt['storeName']?.toString() ?? '';
                      c.clearLineItems();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _lazyDropdown<String>(
                  label: 'To Location *'.tr,
                  hint: 'Select To Location'.tr,
                  value: c.toLocationId.value.isEmpty ? null : c.toLocationId.value,
                  endpoint: Endpoints.searchLocation(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: c.toLocationId.value.isEmpty
                      ? null
                      : {'id': c.toLocationId.value, 'nameCode': c.toLocationName.value},
                  payload: const {
                    "page": 1,
                    "limit": 50,
                    "sortBy": "nameCode",
                    "sortOrder": "asc",
                  },
                  onChanged: (v) {},
                  onOptionSelected: (opt) {
                    if (opt == null) {
                      c.toLocationId.value = '';
                      c.toLocationName.value = '';
                      c.toStoreId.value = '';
                      c.toStoreName.value = '';
                      return;
                    }
                    final locId = opt['id']?.toString() ?? '';
                    if (locId == c.fromLocationId.value) {
                      SnackbarHelper.clearAll();
                      showCommonDialog(
                        title: 'Validation Error'.tr,
                        message: 'From and To location cannot be the same'.tr,
                        isError: true,
                      );
                      return;
                    }
                    c.toLocationId.value = locId;
                    c.toLocationName.value = opt['nameCode']?.toString() ?? opt['branchName']?.toString() ?? '';
                    c.toStoreId.value = '';
                    c.toStoreName.value = '';
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _lazyDropdown<String>(
                  label: 'To Store *'.tr,
                  hint: 'Select To Store'.tr,
                  value: c.toStoreId.value.isEmpty ? null : c.toStoreId.value,
                  endpoint: Endpoints.searchStore(),
                  optionLabel: 'storeName',
                  optionValue: 'id',
                  labelField: 'storeName',
                  selectedOptionData: c.toStoreId.value.isEmpty
                      ? null
                      : {'id': c.toStoreId.value, 'storeName': c.toStoreName.value},
                  payload: {
                    "page": 1,
                    "limit": 50,
                    "sortBy": "storeName",
                    "sortOrder": "asc",
                    if (c.toLocationId.value.isNotEmpty)
                      "filters": {"locationId": c.toLocationId.value}
                  },
                  onChanged: (v) {},
                  onOptionSelected: (opt) {
                    if (opt == null) {
                      c.toStoreId.value = '';
                      c.toStoreName.value = '';
                      return;
                    }
                    c.toStoreId.value = opt['id']?.toString() ?? '';
                    c.toStoreName.value = opt['storeName']?.toString() ?? '';
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _lazyDropdown<String>(
            label: 'Item Group *'.tr,
            hint: 'Select Item Group'.tr,
            value: c.itemGroupId.value.isEmpty ? null : c.itemGroupId.value,
            endpoint: Endpoints.searchItemGroup(),
            optionLabel: 'nameCode',
            optionValue: 'id',
            labelField: 'nameCode',
            selectedOptionData: c.itemGroupId.value.isEmpty
                ? null
                : {'id': c.itemGroupId.value, 'nameCode': c.itemGroupName.value},
            payload: const {
              "page": 1,
              "limit": 50,
              "sortBy": "nameCode",
              "sortOrder": "asc",
              "select": {"id": true, "nameCode": true}
            },
            onChanged: (v) {},
            onOptionSelected: (opt) {
              if (opt == null) {
                c.itemGroupId.value = '';
                c.itemGroupName.value = '';
                c.clearLineItems();
                return;
              }
              c.itemGroupId.value = opt['id']?.toString() ?? '';
              c.itemGroupName.value = opt['nameCode']?.toString() ?? '';
              c.clearLineItems();
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: c.reasonCtrl,
                  label: 'Reason'.tr,
                  hintText: 'Enter reason'.tr,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomTextField(
                  controller: c.remarksCtrl,
                  label: 'Remarks'.tr,
                  hintText: 'Enter remarks'.tr,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildDetailsSection(
    BuildContext context,
    StnFormController c,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Stock Transfer Details".tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Obx(() {
              final isGroupSelected = c.itemGroupId.value.isNotEmpty;

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: (!isGroupSelected)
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
                      if (!isGroupSelected) {
                        SnackbarHelper.clearAll();
                        showCommonDialog(
                          title: "Validation Error".tr,
                          message: "Please select Item Group first".tr,
                          isError: true,
                        );
                      } else {
                        showAddLineDialog(context, c);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, size: 16, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            "Add Item".tr,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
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
        Obx(() {
          if (c.lineItems.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: Text(
                  c.itemGroupId.value.isEmpty
                      ? 'Please select an Item Group first to add items'.tr
                      : 'No line items added yet. Tap "Add Item" above.'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            );
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: c.lineItems.length,
            itemBuilder: (context, index) => _buildLineCard(c, index, theme, context),
          );
        }),
      ],
    );
  }

  Widget _buildLineCard(
    StnFormController controller,
    int index,
    ThemeData theme,
    BuildContext context,
  ) {
    final line = controller.lineItems[index];

    return Obx(() {
      final reqQty = line.requestedQtyCtrl.text.isEmpty ? '0' : line.requestedQtyCtrl.text;
      final avlQty = line.availableQtyCtrl.text.isEmpty ? '0' : line.availableQtyCtrl.text;
      final uom = line.uomCtrl.text.isEmpty ? '--' : line.uomCtrl.text;
      final stockStatus = (line.stockStatusLabel != null && line.stockStatusLabel!.isNotEmpty)
          ? line.stockStatusLabel!
          : '--';
      final invStatus = (line.inventoryStatusLabel != null && line.inventoryStatusLabel!.isNotEmpty)
          ? line.inventoryStatusLabel!
          : '--';

      final cardContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _summaryRow("Req Qty".tr, reqQty, isBold: true, color: theme.primaryColor)),
              const SizedBox(width: 8),
              Expanded(child: _summaryRow("Avail Qty".tr, avlQty, isBold: true)),
              const SizedBox(width: 8),
              Expanded(child: _summaryRow("UOM".tr, uom)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _summaryRow("Stock Status".tr, stockStatus)),
              const SizedBox(width: 8),
              Expanded(child: _summaryRow("Inv Status".tr, invStatus)),
              if (line.needsSerial.value) ...[
                const SizedBox(width: 8),
                Builder(
                  builder: (context) {
                    final count = line.serialNumbers.length;
                    final req = int.tryParse(line.requestedQtyCtrl.text) ?? 1;
                    final isFilled = count >= req && req > 0;
                    final serialColor = isFilled ? theme.primaryColor : Colors.red;

                    return Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "SERIALS".tr,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: serialColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          InkWell(
                            onTap: () => showAddLineDialog(context, controller, existingLine: line, index: index),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: serialColor.withValues(alpha: 0.08),
                                border: Border.all(color: serialColor.withValues(alpha: 0.3)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.qr_code_scanner, size: 14, color: serialColor),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      "$count/$req",
                                      style: TextStyle(
                                        color: serialColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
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
                    );
                  },
                ),
              ],
            ],
          ),
        ],
      );

      return CommonItemCard(
        index: index + 1,
        margin: const EdgeInsets.only(bottom: 12),
        titleWidget: Text(
          (line.itemLabel != null && line.itemLabel!.isNotEmpty)
              ? line.itemLabel!
              : 'Select Item'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: line.itemSubGroupLabel,
        actions: [
          CommonItemCardIconButton.edit(
            onTap: () => showAddLineDialog(context, controller, existingLine: line, index: index),
          ),
          const SizedBox(width: 4),
          CommonItemCardIconButton.delete(
            onTap: () => controller.removeLineItem(index),
          ),
        ],
        bodyPadding: const EdgeInsets.all(12),
        child: cardContent,
      );
    });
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

  Widget _summaryRow(String label, String value, {bool isBold = false, Color? color}) {
    final theme = Get.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '--',
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? theme.colorScheme.onSurface,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
