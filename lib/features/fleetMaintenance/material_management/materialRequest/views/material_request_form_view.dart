import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/material_request_controller.dart';

class MaterialRequestFormView extends StatefulWidget {
  final String? editId;
  const MaterialRequestFormView({super.key, this.editId});

  @override
  State<MaterialRequestFormView> createState() => _MaterialRequestFormViewState();
}

class _MaterialRequestFormViewState extends State<MaterialRequestFormView> {
  final controller = Get.find<MaterialRequestController>();
  final TextEditingController _remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _remarksController.text = controller.formRemarks.value;
    _remarksController.addListener(() {
      controller.formRemarks.value = _remarksController.text;
    });
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickMRDate(BuildContext context) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: controller.mrDate.value ?? now,
      firstDate: now.subtract(const Duration(minutes: 5)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(controller.mrDate.value ?? now),
    );
    if (pickedTime == null || !mounted) return;

    final selectedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (selectedDateTime.isBefore(now.subtract(const Duration(minutes: 5)))) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'MR Date cannot be in the past.',
        isError: true,
      );
      return;
    }

    controller.mrDate.value = selectedDateTime;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      appBar: AppBar(
        toolbarHeight: 64.0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        titleSpacing: 0,
        title: const Text(
          'Material Request Form',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Location
                  Obx(() => LazyMockupSearchableDropdown<String>(
                    label: 'Location *',
                    hint: 'Select Location',
                    value: controller.selectedLocationId.value.isEmpty ? null : controller.selectedLocationId.value,
                    endpoint: Endpoints.searchLocation(),
                    optionLabel: 'nameCode',
                    optionValue: 'id',
                    labelField: 'nameCode',
                    selectedOptionData: controller.selectedLocationId.value.isEmpty
                        ? null
                        : {'id': controller.selectedLocationId.value, 'nameCode': controller.selectedLocationName.value},
                    payload: const {
                      "page": 1,
                      "limit": 10,
                      "sortBy": "nameCode",
                      "sortOrder": "asc",
                    },
                    responseTransform: (res) {
                      final rawList = res['data']?['data'];
                      if (rawList is List) {
                        return rawList.map((item) {
                          final map = Map<String, dynamic>.from(item);
                          final bName = map['branchName']?.toString() ?? '';
                          final bCode = map['branchCode']?.toString() ?? '';
                          if (bName.isNotEmpty && bCode.isNotEmpty) {
                            map['nameCode'] = '$bName ($bCode)';
                          } else {
                            map['nameCode'] = bName.isNotEmpty ? bName : bCode;
                          }
                          return map;
                        }).toList();
                      }
                      return [];
                    },
                    onChanged: (val) {},
                    onOptionSelected: (opt) {
                      final locId = opt?['id']?.toString() ?? '';
                      final name = opt?['nameCode']?.toString() ?? '';
                      controller.selectedLocationId.value = locId;
                      controller.selectedLocationName.value = name;

                      // Reset dependent field Store
                      controller.selectedStoreId.value = '';
                      controller.selectedStoreName.value = '';
                    },
                  )),
                  const SizedBox(height: 14),

                  // 2. & 3. Store & Request Type in one row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Obx(() => LazyMockupSearchableDropdown<String>(
                          label: 'Store *',
                          hint: 'Select Store',
                          value: controller.selectedStoreId.value.isEmpty ? null : controller.selectedStoreId.value,
                          endpoint: Endpoints.searchStore(),
                          optionLabel: 'storeName',
                          optionValue: 'id',
                          labelField: 'storeName',
                          selectedOptionData: controller.selectedStoreId.value.isEmpty
                              ? null
                              : {'id': controller.selectedStoreId.value, 'storeName': controller.selectedStoreName.value},
                          payload: {
                            "page": 1,
                            "limit": 100,
                            "sortBy": "storeName",
                            "sortOrder": "asc",
                            "filters": {
                              "locationId": controller.selectedLocationId.value.isNotEmpty
                                  ? controller.selectedLocationId.value
                                  : "--"
                            }
                          },
                          onChanged: (val) {},
                          onOptionSelected: (opt) {
                            controller.selectedStoreId.value = opt?['id']?.toString() ?? '';
                            controller.selectedStoreName.value = opt?['storeName']?.toString() ?? '';
                          },
                        )),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(() => SearchableDropdown<String>(
                          label: 'Request Type *',
                          hint: 'Select Request Type',
                          value: controller.selectedRequestType.value.isEmpty ? null : controller.selectedRequestType.value,
                          items: const [
                            SearchableDropdownItem(value: 'EMPLOYEE', label: 'Employee'),
                            SearchableDropdownItem(value: 'VEHICLE', label: 'Vehicle'),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              if (controller.selectedRequestType.value.isNotEmpty &&
                                  controller.selectedRequestType.value != val &&
                                  (controller.selectedEmployeeId.value.isNotEmpty || controller.selectedVehicleId.value.isNotEmpty)) {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Change Request Type?'),
                                    content: const Text('Changing the request type will clear your selected Employee or Vehicle data. Do you want to proceed?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          controller.selectedRequestType.value = val;
                                          controller.selectedEmployeeId.value = '';
                                          controller.selectedEmployeeName.value = '';
                                          controller.selectedVehicleId.value = '';
                                          controller.selectedVehicleNumber.value = '';
                                          Navigator.pop(ctx);
                                        },
                                        child: const Text('Proceed'),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                controller.selectedRequestType.value = val;
                                controller.selectedEmployeeId.value = '';
                                controller.selectedEmployeeName.value = '';
                                controller.selectedVehicleId.value = '';
                                controller.selectedVehicleNumber.value = '';
                              }
                            }
                          },
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 4. Employee Field (conditional)
                  Obx(() {
                    if (controller.selectedRequestType.value != 'EMPLOYEE') return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: LazyMockupSearchableDropdown<String>(
                        label: 'Employee *',
                        hint: 'Select Employee',
                        value: controller.selectedEmployeeId.value.isEmpty ? null : controller.selectedEmployeeId.value,
                        endpoint: Endpoints.searchEmployee(),
                        optionLabel: 'fullName',
                        optionValue: 'id',
                        labelField: 'fullName',
                        selectedOptionData: controller.selectedEmployeeId.value.isEmpty
                            ? null
                            : {'id': controller.selectedEmployeeId.value, 'fullName': controller.selectedEmployeeName.value},
                        payload: const {
                          "page": 1,
                          "limit": 50,
                          "sortBy": "fullName",
                          "sortOrder": "asc",
                          "select": {"id": true, "fullName": true}
                        },
                        onChanged: (val) {},
                        onOptionSelected: (opt) {
                          controller.selectedEmployeeId.value = opt?['id']?.toString() ?? '';
                          controller.selectedEmployeeName.value = opt?['fullName']?.toString() ?? '';
                        },
                      ),
                    );
                  }),

                  // 5. Vehicle Field (conditional)
                  Obx(() {
                    if (controller.selectedRequestType.value != 'VEHICLE') return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: LazyMockupSearchableDropdown<String>(
                        label: 'Vehicle *',
                        hint: 'Select Vehicle',
                        value: controller.selectedVehicleId.value.isEmpty ? null : controller.selectedVehicleId.value,
                        endpoint: Endpoints.searchVehicle(),
                        optionLabel: 'vehicleNumber',
                        optionValue: 'id',
                        labelField: 'vehicleNumber',
                        selectedOptionData: controller.selectedVehicleId.value.isEmpty
                            ? null
                            : {'id': controller.selectedVehicleId.value, 'vehicleNumber': controller.selectedVehicleNumber.value},
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "vehicleNumber",
                          "select": {"id": true, "vehicleNumber": true},
                          "page": 1,
                          "limit": 50
                        },
                        onChanged: (val) {},
                        onOptionSelected: (opt) {
                          controller.selectedVehicleId.value = opt?['id']?.toString() ?? '';
                          controller.selectedVehicleNumber.value = opt?['vehicleNumber']?.toString() ?? '';
                        },
                      ),
                    );
                  }),

                  // 6. MR Date picker field
                  Obx(() {
                    final dateStr = controller.mrDate.value != null
                        ? DateFormat('dd/MM/yyyy hh:mm a').format(controller.mrDate.value!)
                        : '';
                    return CustomTextField(
                      label: 'MR Date',
                      hintText: 'Select MR Date',
                      controller: TextEditingController(text: dateStr),
                      readOnly: false,
                      onTap: () => _pickMRDate(context),
                      isRequired: true,
                      suffixIcon: const Icon(Icons.calendar_month, color: Colors.blueGrey, size: 20),
                    );
                  }),
                  const SizedBox(height: 14),

                  // 7. Remarks
                  CustomTextField(
                    controller: _remarksController,
                    label: 'Remarks',
                    hintText: 'Enter internal request notes...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),

                  // 8. Details Header with Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Material Request Details',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: LinearGradient(
                            colors: [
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
                            onTap: () => _showAddDetailDialog(context),
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.add, size: 16, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'Add Detail',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 9. Added Items list Styled like Fleet Management/Material Issue Cards
                  Obx(() {
                    if (controller.materialRequestDetails.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: const Center(
                          child: Text(
                            'No details added yet. Click "+ Add Detail" to map items.',
                            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.materialRequestDetails.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final item = controller.materialRequestDetails[idx];
                        return CommonItemCard(
                          index: idx + 1,
                          title: (item['itemName'] ?? 'Unknown Item').toString().toUpperCase(),
                          onEdit: () => _showAddDetailDialog(context, editIdx: idx),
                          onDelete: () => controller.materialRequestDetails.removeAt(idx),
                          tag: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'UOM: ${item['uom'] ?? '—'}',
                              style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 10),
                            ),
                          ),
                          bodyPadding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        text: 'Item Code: ',
                                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500),
                                        children: [
                                          TextSpan(
                                            text: '${item['itemDescription'] ?? '—'}',
                                            style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('NEED DATE', style: TextStyle(color: Color(0xFF64748B), fontSize: 8, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 2),
                                        Text(
                                          item['needDate'] != null
                                              ? DateFormat('dd MMM yyyy').format(DateTime.parse(item['needDate']))
                                              : '—',
                                          style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text('REQUESTED QTY', style: TextStyle(color: Color(0xFF64748B), fontSize: 8, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item['requestedQty']}',
                                          style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (item['remarks'] != null && item['remarks'].toString().trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                const SizedBox(height: 4),
                                Text(
                                  'Remarks: ${item['remarks']}',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontStyle: FontStyle.italic),
                                ),
                              ],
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

          // Footer Action buttons
          Obx(() => CommonFormActionBar(
            onSaveDraft: () async {
              debugPrint('Update/Save button clicked. editId: ${widget.editId}, isFinal: false');
              await controller.saveOrSubmitMR(isFinal: false, editId: widget.editId);
            },
            saveDraftLabel: widget.editId != null ? 'Update' : 'Save As Draft',
            isSavingDraft: controller.isSavingForm.value,
            onSubmit: () async {
              debugPrint('Submit button clicked. editId: ${widget.editId}, isFinal: true');
              await controller.saveOrSubmitMR(isFinal: true, editId: widget.editId);
            },
            submitLabel: widget.editId != null ? 'Submit' : 'Submit Request',
            isSubmitting: controller.isSavingForm.value,
            submitColor: theme.primaryColor,
          )),
        ],
      ),
    );
  }

  void _showAddDetailDialog(BuildContext context, {int? editIdx}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _AddDetailDialogContent(
          initialData: editIdx != null ? controller.materialRequestDetails[editIdx] : null,
          onAdd: (newItem) {
            if (editIdx != null) {
              controller.materialRequestDetails[editIdx] = newItem;
            } else {
              controller.materialRequestDetails.add(newItem);
            }
          },
        );
      },
    );
  }
}

class _AddDetailDialogContent extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final ValueChanged<Map<String, dynamic>> onAdd;

  const _AddDetailDialogContent({this.initialData, required this.onAdd});

  @override
  State<_AddDetailDialogContent> createState() => _AddDetailDialogContentState();
}

class _AddDetailDialogContentState extends State<_AddDetailDialogContent> {
  String? _selectedGroupId;
  String? _selectedGroupNameCode;
  String? _selectedSubGroupId;
  String? _selectedSubGroupNameCode;
  String? _selectedItemId;
  String? _selectedItemName;
  String? _itemCode;
  String? _uom;

  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _detailRemarksController = TextEditingController();

  String? _stockStatusId;
  String? _stockStatusLabel;
  String? _inventoryStatusId;
  String? _inventoryStatusLabel;

  DateTime _needDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      final d = widget.initialData!;
      _selectedGroupId = d['itemGroupId']?.toString();
      _selectedGroupNameCode = d['itemGroupNameCode']?.toString() ?? 'Selected Group';
      _selectedSubGroupId = d['itemSubGroupId']?.toString();
      _selectedSubGroupNameCode = d['itemSubGroupNameCode']?.toString() ?? 'Selected Sub Group';
      _selectedItemId = d['itemId']?.toString();
      _selectedItemName = d['itemName']?.toString();
      _itemCode = d['itemDescription']?.toString();
      _uom = d['uom']?.toString();
      _qtyController.text = d['requestedQty']?.toString() ?? '';
      _detailRemarksController.text = d['remarks']?.toString() ?? '';
      _stockStatusId = d['stockStatusId']?.toString();
      _stockStatusLabel = d['stockStatusLabel']?.toString() ?? 'Selected Stock';
      _inventoryStatusId = d['inventoryStatusId']?.toString();
      _inventoryStatusLabel = d['inventoryStatusLabel']?.toString() ?? 'Selected Inventory';
      if (d['needDate'] != null) {
        try {
          _needDate = DateTime.parse(d['needDate'].toString());
        } catch (_) {}
      }
    }
  }

  Future<void> _pickNeedDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _needDate.isBefore(now) ? now : _needDate,
      firstDate: now.subtract(const Duration(minutes: 5)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _needDate = picked;
      });
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _detailRemarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add Material Detail Item',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Form Fields
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // A. Item Group
                    LazyMockupSearchableDropdown<String>(
                      label: 'Item Group *',
                      hint: 'Select Group',
                      value: _selectedGroupId,
                      endpoint: Endpoints.searchItemGroup(),
                      optionLabel: 'nameCode',
                      optionValue: 'id',
                      labelField: 'nameCode',
                      selectedOptionData: _selectedGroupId == null ? null : {'id': _selectedGroupId, 'nameCode': _selectedGroupNameCode},
                      payload: const {
                        "sortOrder": "asc",
                        "sortBy": "nameCode",
                        "select": {"id": true, "nameCode": true},
                        "page": 1,
                        "limit": 50
                      },
                      onChanged: (val) {},
                      onOptionSelected: (opt) {
                        setState(() {
                          _selectedGroupId = opt?['id']?.toString();
                          _selectedGroupNameCode = opt?['nameCode']?.toString();

                          // Resets dependent Sub Group & Items data
                          _selectedSubGroupId = null;
                          _selectedSubGroupNameCode = null;
                          _selectedItemId = null;
                          _selectedItemName = null;
                          _itemCode = null;
                          _uom = null;
                        });
                      },
                    ),
                    if (_selectedGroupId != null) ...[
                      const SizedBox(height: 12),

                      // B. Item Sub Group
                      LazyMockupSearchableDropdown<String>(
                        label: 'Item Sub Group *',
                        hint: 'Select Sub Group',
                        value: _selectedSubGroupId,
                        endpoint: Endpoints.searchItemSubGroup(),
                        optionLabel: 'nameCode',
                        optionValue: 'id',
                        labelField: 'nameCode',
                        selectedOptionData: _selectedSubGroupId == null ? null : {'id': _selectedSubGroupId, 'nameCode': _selectedSubGroupNameCode},
                        payload: {
                          "sortOrder": "asc",
                          "sortBy": "nameCode",
                          "select": {"id": true, "nameCode": true},
                          "filters": {"itemGroupId": _selectedGroupId ?? "00000000-0000-0000-0000-000000000000"},
                          "page": 1,
                          "limit": 50
                        },
                        onChanged: (val) {},
                        onOptionSelected: (opt) {
                          setState(() {
                            _selectedSubGroupId = opt?['id']?.toString();
                            _selectedSubGroupNameCode = opt?['nameCode']?.toString();

                            // Resets dependent Items data
                            _selectedItemId = null;
                            _selectedItemName = null;
                            _itemCode = null;
                            _uom = null;
                          });
                        },
                      ),
                    ],
                    if (_selectedSubGroupId != null) ...[
                      const SizedBox(height: 12),

                      // C. Item Name Dropdown
                      LazyMockupSearchableDropdown<String>(
                        label: 'Item Name *',
                        hint: 'Select Item',
                        value: _selectedItemId,
                        endpoint: Endpoints.searchItem(),
                        optionLabel: 'nameCode',
                        optionValue: 'id',
                        labelField: 'nameCode',
                        selectedOptionData: _selectedItemId == null ? null : {'id': _selectedItemId, 'nameCode': _selectedItemName},
                        payload: {
                          "sortOrder": "asc",
                          "sortBy": "nameCode",
                          "select": {"id": true, "nameCode": true, "itemCode": true, "uom": true, "itemDescription": true},
                          "filters": {
                            "itemSubGroupId": _selectedSubGroupId ?? "00000000-0000-0000-0000-000000000000",
                            "goodsService": {"codeValue": "Goods"}
                          },
                          "page": 1,
                          "limit": 50
                        },
                        onChanged: (val) {},
                        onOptionSelected: (opt) {
                          final selectedId = opt?['id']?.toString();
                          if (selectedId != null) {
                            final mrController = Get.find<MaterialRequestController>();
                            final isDuplicate = mrController.materialRequestDetails.any((item) {
                              final itemIdStr = item['itemId']?.toString();
                              final initialItemIdStr = widget.initialData?['itemId']?.toString();
                              if (widget.initialData != null && itemIdStr == initialItemIdStr) {
                                return false;
                              }
                              return itemIdStr == selectedId;
                            });

                            if (isDuplicate) {
                              showCommonDialog(
                                title: 'Validation Error',
                                message: 'This item is already added to the list.',
                                isError: true,
                              );
                              setState(() {
                                _selectedItemId = null;
                                _selectedItemName = null;
                                _itemCode = null;
                                _uom = null;
                              });
                              return;
                            }
                          }

                          setState(() {
                            _selectedItemId = opt?['id']?.toString();
                            _selectedItemName = opt?['nameCode']?.toString();
                            _itemCode = opt?['itemCode']?.toString() ?? opt?['itemDescription']?.toString();
                            _uom = opt?['uom']?.toString() ?? 'Each';
                          });
                        },
                      ),
                    ],
                    const SizedBox(height: 12),

                    // D. Autofilled fields: Item Code & UOM & Required Qty inside a clean single row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Item Code',
                            hintText: '',
                            controller: TextEditingController(text: _itemCode ?? ''),
                            readOnly: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomTextField(
                            label: 'UOM',
                            hintText: '',
                            controller: TextEditingController(text: _uom ?? ''),
                            readOnly: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomTextField(
                            controller: _qtyController,
                            label: 'Req Qty',
                            isRequired: true,
                            hintText: 'Qty',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // F. & G. Stock Status and Inventory Status in a single row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: LazyMockupSearchableDropdown<String>(
                            label: 'Stock Status *',
                            hint: 'Stock Status',
                            value: _stockStatusId,
                            endpoint: Endpoints.stockStatus(),
                            optionLabel: 'status',
                            optionValue: 'id',
                            labelField: 'status',
                            selectedOptionData: _stockStatusId == null ? null : {'id': _stockStatusId, 'status': _stockStatusLabel},
                            payload: const {
                              "sortOrder": "asc",
                              "sortBy": "nameCode",
                              "select": {"id": true, "nameCode": true, "status": true, "code": true},
                              "page": 1,
                              "limit": 10
                            },
                            onChanged: (val) {},
                            onOptionSelected: (opt) {
                              setState(() {
                                _stockStatusId = opt?['id']?.toString();
                                _stockStatusLabel = opt?['status']?.toString() ?? opt?['nameCode']?.toString();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LazyMockupSearchableDropdown<String>(
                            label: 'Inv Status *',
                            hint: 'Inv Status',
                            value: _inventoryStatusId,
                            endpoint: Endpoints.inventoryStatus(),
                            optionLabel: 'status',
                            optionValue: 'id',
                            labelField: 'status',
                            selectedOptionData: _inventoryStatusId == null ? null : {'id': _inventoryStatusId, 'status': _inventoryStatusLabel},
                            payload: const {
                              "sortOrder": "asc",
                              "sortBy": "nameCode",
                              "select": {"id": true, "status": true},
                              "page": 1,
                              "limit": 10
                            },
                            onChanged: (val) {},
                            onOptionSelected: (opt) {
                              setState(() {
                                _inventoryStatusId = opt?['id']?.toString();
                                _inventoryStatusLabel = opt?['status']?.toString();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),


                    // H. Need Date selector
                    CustomTextField(
                      label: 'Need Date',
                      hintText: 'Select Need Date',
                      controller: TextEditingController(text: DateFormat('dd/MM/yyyy').format(_needDate)),
                      readOnly: true,
                      onTap: () => _pickNeedDate(context),
                      isRequired: true,
                      suffixIcon: const Icon(Icons.edit_calendar, color: Colors.blueGrey, size: 20),
                    ),
                    const SizedBox(height: 12),

                    // I. Remarks
                    CustomTextField(
                      controller: _detailRemarksController,
                      label: 'Detail Remarks',
                      hintText: 'Enter item remarks',
                    ),
                  ],
                ),
              ),
            ),

            // Dialog Footer Action Area
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : theme.primaryColor,
                      side: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF475569)
                            : theme.primaryColor,
                        width: 1.2,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close Form', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: theme.primaryColor, foregroundColor: Colors.white),
                    onPressed: () {
                      final double? qty = double.tryParse(_qtyController.text);
                      if (_selectedGroupId == null || _selectedSubGroupId == null || _selectedItemId == null || qty == null || _stockStatusId == null || _inventoryStatusId == null) {
                        showCommonDialog(
                          title: 'Validation Error',
                          message: 'Please complete all required fields marked with * before adding.',
                          isError: true,
                        );
                        return;
                      }

                      final mrController = Get.find<MaterialRequestController>();
                      final isDuplicate = mrController.materialRequestDetails.any((item) {
                        final itemIdStr = item['itemId']?.toString();
                        final initialItemIdStr = widget.initialData?['itemId']?.toString();
                        if (widget.initialData != null && itemIdStr == initialItemIdStr) {
                          return false;
                        }
                        return itemIdStr == _selectedItemId;
                      });

                      if (isDuplicate) {
                        showCommonDialog(
                          title: 'Validation Error',
                          message: 'This item is already added to the list.',
                          isError: true,
                        );
                        return;
                      }

                      final newItem = {
                        if (widget.initialData?['id'] != null) "id": widget.initialData!['id'],
                        "itemGroupId": _selectedGroupId,
                        "itemSubGroupId": _selectedSubGroupId,
                        "itemId": _selectedItemId,
                        "itemName": _selectedItemName,
                        "itemDescription": _itemCode ?? '',
                        "uom": _uom ?? '--',
                        "requestedQty": qty,
                        "stockStatusId": _stockStatusId,
                        "inventoryStatusId": _inventoryStatusId,
                        "needDate": _needDate.toUtc().toIso8601String(),
                        "remarks": _detailRemarksController.text,
                        "itemGroupNameCode": _selectedGroupNameCode,
                        "itemSubGroupNameCode": _selectedSubGroupNameCode,
                        "stockStatusLabel": _stockStatusLabel,
                        "inventoryStatusLabel": _inventoryStatusLabel,
                      };

                      widget.onAdd(newItem);
                      SnackbarHelper.clearAll();
                      SnackbarHelper.showSuccess(widget.initialData != null ? 'Item updated successfully' : 'Item added successfully');

                      if (widget.initialData != null) {
                        Navigator.pop(context);
                      } else {
                        setState(() {
                          _selectedGroupId = null;
                          _selectedGroupNameCode = null;
                          _selectedSubGroupId = null;
                          _selectedSubGroupNameCode = null;
                          _selectedItemId = null;
                          _selectedItemName = null;
                          _itemCode = null;
                          _uom = null;
                          _qtyController.clear();
                          _detailRemarksController.clear();
                          _stockStatusId = null;
                          _stockStatusLabel = null;
                          _inventoryStatusId = null;
                          _inventoryStatusLabel = null;
                          _needDate = DateTime.now();
                        });
                      }
                    },
                    child: Text(widget.initialData != null ? 'Update Item' : 'Add Detail Item', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
