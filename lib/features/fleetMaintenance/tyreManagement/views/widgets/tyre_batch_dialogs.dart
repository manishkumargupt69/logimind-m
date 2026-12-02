import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import '../../controllers/tyre_management_controller.dart';

void showMultiReceiptDialog(BuildContext context, TyreManagementController controller) {
  showDialog(
    context: context,
    builder: (dialogContext) => _MultiReceiptDialogContent(controller: controller),
  );
}

class _MultiReceiptDialogContent extends StatefulWidget {
  final TyreManagementController controller;

  const _MultiReceiptDialogContent({required this.controller});

  @override
  State<_MultiReceiptDialogContent> createState() => _MultiReceiptDialogContentState();
}

class _MultiReceiptDialogContentState extends State<_MultiReceiptDialogContent> {
  final Map<String, TextEditingController> _nsdControllers = {};

  @override
  void initState() {
    super.initState();
    for (var slot in widget.controller.selectedSlots) {
      final posId = slot.slotKey;
      final initialValue = widget.controller.selectedTyresData[posId]?['currentDepth']?.toString() ?? '0';
      _nsdControllers[posId] = TextEditingController(text: initialValue);
    }
  }

  @override
  void dispose() {
    for (var controller in _nsdControllers.values) {
      controller.dispose();
    }
    _nsdControllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Obx(() => CommonFormDialog(
      title: controller.selectedVehicleData['vehicleNumber'] ?? 'Vehicle Details'.tr,
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: 'Receipt Tyres'.tr,
      isSavingAndClosing: controller.isLoading.value,
      onSaveAndClose: () async {
        if (controller.validateReceiptSelections()) {
          final success = await controller.receiptMultipleTyres();
          if (success == true && context.mounted) {
            Navigator.pop(context);
          }
        }
      },
      children: [
        Obx(() => Column(
          children: controller.selectedSlots.map((slot) {
            final posId = slot.slotKey;
            final tyreNum = slot.currentTyre?.tyreNumber ?? 'N/A';
            final defaultStatusData = Map<String, dynamic>.from(controller.defaultInventoryStatusData);
            return _ReceiptTyreCard(
              position: slot.position.wheelPosition?.codeValue ?? '',
              tyreNumber: '${'TYRE NUMBER'.tr} - $tyreNum',
              statusWidget: Obx(() => LazyMockupSearchableDropdown<String>(
                label: '',
                hint: 'Status'.tr,
                value: controller.selectedTyresData[posId]?['inventoryStatusId'] ?? controller.defaultInventoryStatusId.value,
                selectedOptionData: controller.selectedTyresData[posId]?['inventoryStatusData'] ?? defaultStatusData,
                endpoint: Endpoints.inventoryStatus(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                autoSort: false,
                payload: const {
                  "sortOrder": "asc",
                  "sortBy": "nameCode",
                  "select": {"id": true, "nameCode": true, "status": true, "code": true},
                  "page": 1,
                  "limit": 100
                },
                responseTransform: (response) => response['data']?['data'] as List? ?? [],
                onChanged: (val) => controller.updateSelectedTyreData(posId, 'inventoryStatusId', val),
                onOptionSelected: (option) => controller.updateSelectedTyreData(posId, 'inventoryStatusData', option),
              )),
              nsdWidget: _NSDInput(
                controller: _nsdControllers[posId],
                onChanged: (val) => controller.updateSelectedTyreData(posId, 'currentDepth', double.tryParse(val) ?? 0.0),
              ),
            );
          }).toList(),
        )),
      ],
    ));
  }
}

void showMultiIssueDialog(BuildContext context, TyreManagementController controller) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  showDialog(
    context: context,
    builder: (dialogContext) => Obx(() => CommonFormDialog(
      title: controller.selectedVehicleData['vehicleNumber'] ?? 'Vehicle Details'.tr,
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: 'Issue Tyres'.tr,
      isSavingAndClosing: controller.isLoading.value,
      onSaveAndClose: () async {
        if (controller.validateSelections()) {
          final success = await controller.issueMultipleTyres();
          if (success == true && dialogContext.mounted) {
            Navigator.pop(dialogContext);
          }
        }
      },
      children: [
        // Table Header
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, left: 4, right: 4),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text('POS'.tr, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant))),
              const SizedBox(width: 8),
              Expanded(flex: 5, child: Text('SELECT TYRE'.tr, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant))),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: Text('NSD'.tr, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant))),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 8),
        Obx(() => Column(
          children: controller.selectedSlots.map((slot) {
            final posId = slot.slotKey;
            final wheelCode = slot.position.wheelPosition?.codeValue?.toLowerCase() ?? '';
            final isStepney = wheelCode.contains('stepney');
            final nsdValue = controller.selectedTyresData[posId]?['currentDepth']?.toString() ?? '0';

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      slot.position.wheelPosition?.codeValue ?? '',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.onSurface),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: Obx(() => LazyMockupSearchableDropdown<String>(
                      label: '',
                      hint: 'Select Tyre'.tr,
                      value: controller.selectedTyresData[posId]?['inventorySerialId'],
                      selectedOptionData: controller.selectedTyresData[posId]?['selectedOptionData'],
                      endpoint: Endpoints.searchTyreMaster(),
                      optionLabel: 'tyreNumber',
                      optionValue: 'id',
                      labelField: 'tyreNumber',
                      autoSort: false,
                      payload: {
                        "sortOrder": "asc",
                        "sortBy": "tyreNumber",
                        "filters": {
                          if (!isStepney) "stepney": false,
                          "stockStatus": {"status": "Available"},
                          "currentLocationId": {"equals": controller.selectedLocationId.value},
                          "currentStoreId": {"equals": controller.selectedStoreId.value},
                        },
                        "select": {
                          "id": true, "tyreNumber": true, "size": true, "currentKms": true,
                          "currentDepth": true, "currentLocationId": true, "currentStoreId": true
                        },
                        "limit": 10
                      },
                      responseTransform: (response) => response['data']?['data'] as List? ?? [],
                      onChanged: (val) {
                        if (val == null) {
                          controller.selectTyreForPosition(posId, null);
                        }
                      },
                      onOptionSelected: (option) => controller.selectTyreForPosition(posId, option),
                    )),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _NSDInput(initialValue: nsdValue, readOnly: true),
                  ),
                ],
              ),
            );
          }).toList(),
        )),
      ],
    )),
  );
}

class _ReceiptTyreCard extends StatelessWidget {
  final String position;
  final String tyreNumber;
  final Widget statusWidget;
  final Widget nsdWidget;

  const _ReceiptTyreCard({
    required this.position,
    required this.tyreNumber,
    required this.statusWidget,
    required this.nsdWidget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? colorScheme.surface : Colors.grey.shade50,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              border: Border(bottom: BorderSide(color: isDark ? Colors.white12 : Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.blue.shade600, borderRadius: BorderRadius.circular(4)),
                  child: Text(
                    position,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tyreNumber,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.onSurface),
                ),
                const Spacer(),
                Text('RECEIPT'.tr, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('STATUS'.tr, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      statusWidget,
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NSD'.tr, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      nsdWidget,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NSDInput extends StatefulWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final bool readOnly;
  final ValueChanged<String>? onChanged;

  const _NSDInput({
    this.controller,
    this.initialValue,
    this.readOnly = false,
    this.onChanged,
  });

  @override
  State<_NSDInput> createState() => _NSDInputState();
}

class _NSDInputState extends State<_NSDInput> {
  TextEditingController? _internalController;

  @override
  void initState() {
    super.initState();
    if (!widget.readOnly && widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue ?? '');
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (widget.readOnly) {
      return Container(
        height: 38,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? theme.colorScheme.surfaceContainerHighest : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          widget.initialValue ?? '0',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final effectiveController = widget.controller ?? _internalController;

    return SizedBox(
      height: 38,
      child: CustomTextField(
        controller: effectiveController,
        hintText: '0.0',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        onChanged: widget.onChanged,
      ),
    );
  }
}
