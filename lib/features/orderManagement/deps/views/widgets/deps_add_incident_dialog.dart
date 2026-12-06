import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../core/services/api/endpoints.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../core/widgets/dialogs/common_dialog.dart';
import '../../../../../core/widgets/dialogs/common_form_dialog.dart';
import '../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../../../../core/widgets/dropdowns/mockup_multi_select_dropdown.dart';
import '../../../../../core/widgets/dropdowns/searchable_dropdown.dart';
import '../../../../../core/widgets/inputs/custom_read_only_field.dart';
import '../../../../../core/widgets/inputs/custom_text_field.dart';
import '../../controllers/deps_controller.dart';
import 'deps_document_upload_widget.dart';

class AddIncidentDialog extends StatefulWidget {
  final DepsController controller;
  final Map<String, dynamic>? initialIncident;
  final int? incidentIndex;

  const AddIncidentDialog({
    super.key,
    required this.controller,
    this.initialIncident,
    this.incidentIndex,
  });

  @override
  State<AddIncidentDialog> createState() => _AddIncidentDialogState();
}

class _AddIncidentDialogState extends State<AddIncidentDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Form Fields State (Tab 1: Incident Details)
  String? _depsType = 'Damage';
  String? _depsReasonId;
  String? _depsReasonName;
  String? _incidentLocation;
  String? _incidentEvent;

  DateTime _reportingDateTime = DateTime.now();
  DateTime? _incidentDateTime; // Non-mandatory, not prefilled!

  final TextEditingController _pkgQtyController = TextEditingController();
  final TextEditingController _invoiceValueController = TextEditingController();
  final TextEditingController _claimAmountController = TextEditingController();
  final TextEditingController _sealStatusController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _investigationController = TextEditingController();

  String? _reportedBy = 'Internal';
  List<String> _selectedPackageSerials = [];

  // Investigation Details Fields (Tab 2)
  String? _investigatorId;
  String? _investigatorName;

  String? _investigationFindingId;
  String? _investigationFindingName;

  String? _incidentStatusId;
  String? _incidentStatusName;

  final TextEditingController _assessedClaimAmountController = TextEditingController();
  final TextEditingController _recoverySettledAmountController = TextEditingController();

  String? _settlementModeId;
  String? _settlementModeName;

  final TextEditingController _findingRemarksController = TextEditingController();
  final TextEditingController _supervisorRemarksController = TextEditingController();

  final List<Map<String, dynamic>> _responsiblePersonsList = [];

  // Attachment Fields State (Tab 3)
  final List<Map<String, dynamic>> _attachmentsList = [];

  static const List<String> _depsTypes = [
    'Damage',
    'Shortage',
    'Excess',
    'Pilferage'
  ];
  static const List<String> _reportedByOptions = ['Internal', 'Customer'];

  DateTime? _parseDateTime(dynamic val) {
    if (val == null) return null;
    if (val is DateTime) return val;
    final str = val.toString().trim();
    if (str.isEmpty) return null;
    try {
      return DateTime.parse(str);
    } catch (_) {
      try {
        return DateFormat('yyyy-MM-dd HH:mm:ss').parse(str);
      } catch (_) {
        try {
          return DateFormat('dd/MM/yyyy HH:mm').parse(str);
        } catch (_) {
          return null;
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    final inc = widget.initialIncident;
    if (inc != null) {
      _depsType = inc['depsType'] ?? 'Damage';
      _depsReasonId = inc['depsReasonId']?.toString();
      _depsReasonName = inc['depsReasonName']?.toString();
      _incidentLocation = inc['incidentLocation']?.toString();
      _incidentEvent = inc['incidentEvent']?.toString();

      _reportingDateTime = _parseDateTime(inc['reportingDateTime']) ?? DateTime.now();
      _incidentDateTime = _parseDateTime(inc['incidentDateTime']);

      final existingPkgQty = inc['incidentPkgQty']?.toString();
      _pkgQtyController.text = (existingPkgQty != null && existingPkgQty != '0') ? existingPkgQty : '';
      _invoiceValueController.text = inc['cnInvoiceValue']?.toString() ?? '';
      _claimAmountController.text = inc['claimAmount']?.toString() ?? '';
      _sealStatusController.text = inc['sealStatus']?.toString() ?? '';
      _reportedBy = inc['reportedBy']?.toString() ?? 'Internal';
      _descriptionController.text = inc['itemDescription']?.toString() ?? '';
      _investigationController.text = inc['investigationDetails']?.toString() ?? '';

      _selectedPackageSerials = List<String>.from(
        (inc['packageSerials'] as List?)?.map((e) => e.toString()) ?? [],
      );

      // Tab 2 Investigation
      _investigatorId = inc['investigatorId']?.toString();
      _investigatorName = inc['investigatorName']?.toString();
      _investigationFindingId = inc['investigationFindingId']?.toString();
      _investigationFindingName = inc['investigationFindingName']?.toString();
      _incidentStatusId = inc['incidentStatusId']?.toString();
      _incidentStatusName = inc['incidentStatusName']?.toString();
      _assessedClaimAmountController.text = inc['assessedClaimAmount']?.toString() ?? '';
      _recoverySettledAmountController.text = inc['recoverySettledAmount']?.toString() ?? '';
      _settlementModeId = inc['settlementModeId']?.toString();
      _settlementModeName = inc['settlementModeName']?.toString();
      _findingRemarksController.text = inc['findingRemarks']?.toString() ?? '';
      _supervisorRemarksController.text = inc['supervisorRemarks']?.toString() ?? '';

      if (inc['responsiblePersons'] is List) {
        _responsiblePersonsList.addAll(
          (inc['responsiblePersons'] as List)
              .map((r) => Map<String, dynamic>.from(r as Map)),
        );
      }

      // Tab 3 Attachments
      if (inc['attachments'] is List) {
        _attachmentsList.addAll(
          (inc['attachments'] as List)
              .map((a) => Map<String, dynamic>.from(a as Map)),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pkgQtyController.dispose();
    _invoiceValueController.dispose();
    _claimAmountController.dispose();
    _sealStatusController.dispose();
    _descriptionController.dispose();
    _investigationController.dispose();
    _assessedClaimAmountController.dispose();
    _recoverySettledAmountController.dispose();
    _findingRemarksController.dispose();
    _supervisorRemarksController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(BuildContext context, bool isIncidentDate) async {
    final now = DateTime.now();
    final initial = isIncidentDate
        ? (_incidentDateTime ?? now)
        : _reportingDateTime;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );

    if (pickedTime == null || !context.mounted) return;

    final dt = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    setState(() {
      if (isIncidentDate) {
        _incidentDateTime = dt;
      } else {
        _reportingDateTime = dt;
      }
    });
  }

  void _onAddIncident() {
    if (_depsType == null || _depsType!.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select DEPS Type.',
        isError: true,
      );
      return;
    }

    if (_depsReasonId == null || _depsReasonId!.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select DEPS Reason.',
        isError: true,
      );
      return;
    }

    if (_incidentLocation == null || _incidentLocation!.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Incident Location.',
        isError: true,
      );
      return;
    }

    if (_incidentEvent == null || _incidentEvent!.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Incident Event.',
        isError: true,
      );
      return;
    }

    final pkgQtyStr = _pkgQtyController.text.trim();
    if (pkgQtyStr.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please enter Incident Package Quantity.',
        isError: true,
      );
      return;
    }

    final gcDetails = widget.controller.selectedGcDetails.value;
    final cnInvoiceQty = int.tryParse(gcDetails?['totalPackages']?.toString() ?? '') ??
        int.tryParse(widget.initialIncident?['cnInvoiceQty']?.toString() ?? '') ??
        0;

    final maxQty = int.tryParse(pkgQtyStr) ?? 0;
    if (maxQty <= 0) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please enter a valid Incident Package Quantity.',
        isError: true,
      );
      return;
    }

    if (cnInvoiceQty > 0 && maxQty > cnInvoiceQty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Incident package quantity ($maxQty) cannot be greater than CN invoice quantity ($cnInvoiceQty).',
        isError: true,
      );
      return;
    }

    final packageItems = widget.controller.availablePackageSerials;
    if (packageItems.isNotEmpty) {
      if (_selectedPackageSerials.length != maxQty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select exactly $maxQty package(s) matching Incident Pkg Qty ($maxQty). Currently selected: ${_selectedPackageSerials.length}.',
          isError: true,
        );
        return;
      }
    }

    // Cross-check _selectedPackageSerials against package serials in other incidents (DEP-05)
    final Set<String> existingOtherSerials = {};
    for (int i = 0; i < widget.controller.incidentsList.length; i++) {
      if (widget.incidentIndex != null && widget.incidentIndex == i) {
        continue;
      }
      final inc = widget.controller.incidentsList[i];
      final serials = (inc['packageSerials'] as List?)?.map((e) => e.toString()).toList() ?? [];
      existingOtherSerials.addAll(serials);
    }

    final duplicateSerials = _selectedPackageSerials.where((s) => existingOtherSerials.contains(s)).toList();
    if (duplicateSerials.isNotEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Package serial(s) ${duplicateSerials.join(', ')} have already been selected in another incident.',
        isError: true,
      );
      return;
    }

    if (_reportedBy == null || _reportedBy!.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Reported By.',
        isError: true,
      );
      return;
    }

    final incidentMap = <String, dynamic>{
      if (widget.initialIncident?['id'] != null) 'id': widget.initialIncident!['id'],
      if (widget.initialIncident?['depsIncidentNumber'] != null)
        'depsIncidentNumber': widget.initialIncident!['depsIncidentNumber'],
      'depsType': _depsType,
      'depsReasonId': _depsReasonId,
      'depsReasonName': _depsReasonName ?? _depsReasonId,
      'incidentLocation': _incidentLocation,
      'incidentEvent': _incidentEvent,
      'reportingDateTime': DateFormat('yyyy-MM-dd HH:mm:ss').format(_reportingDateTime),
      'incidentDateTime': _incidentDateTime != null
          ? DateFormat('yyyy-MM-dd HH:mm:ss').format(_incidentDateTime!)
          : null,
      'incidentPkgQty': maxQty,
      'packageSerials': _selectedPackageSerials,
      'cnInvoiceQty': widget.controller.selectedGcDetails.value?['totalPackages'] ?? 0,
      'cnInvoiceValue': _invoiceValueController.text.trim(),
      'claimAmount': _claimAmountController.text.trim(),
      'sealStatus': _sealStatusController.text.trim(),
      'reportedBy': _reportedBy,
      'itemDescription': _descriptionController.text.trim(),
      'investigationDetails': _investigationController.text.trim(),

      // Investigation & Settlement (Tab 2)
      'investigatorId': _investigatorId,
      'investigatorName': _investigatorName,
      'investigationFindingId': _investigationFindingId,
      'investigationFindingName': _investigationFindingName,
      'incidentStatusId': _incidentStatusId,
      'incidentStatusName': _incidentStatusName,
      'assessedClaimAmount': _assessedClaimAmountController.text.trim(),
      'recoverySettledAmount': _recoverySettledAmountController.text.trim(),
      'settlementModeId': _settlementModeId,
      'settlementModeName': _settlementModeName,
      'findingRemarks': _findingRemarksController.text.trim(),
      'supervisorRemarks': _supervisorRemarksController.text.trim(),
      'responsiblePersons': _responsiblePersonsList,

      // Attachments (Tab 3)
      'attachments': _attachmentsList,
    };

    if (widget.incidentIndex != null) {
      widget.controller.updateIncident(widget.incidentIndex!, incidentMap);
      Navigator.of(context).pop();
      SnackbarHelper.showSuccess('Incident updated successfully', title: "Success");
    } else {
      widget.controller.addIncident(incidentMap);
      Navigator.of(context).pop();
      SnackbarHelper.showSuccess('Incident added successfully', title: "Success");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isEdit = widget.incidentIndex != null;

    final gcDetails = widget.controller.selectedGcDetails.value;
    final totalPackages = int.tryParse(gcDetails?['totalPackages']?.toString() ?? '') ??
        int.tryParse(widget.initialIncident?['cnInvoiceQty']?.toString() ?? '') ??
        0;

    final packageItems = widget.controller.availablePackageSerials.map((s) {
      final serialNo = s['serialNo']?.toString() ?? '';
      return <String, dynamic>{
        'serialNo': serialNo,
        'id': serialNo,
      };
    }).toList();

    return CommonFormDialog(
      title: isEdit ? 'edit_incident'.tr : 'add_incident'.tr,
      headerColor: theme.primaryColor,
      showCloseIcon: true,
      showFooter: true,
      showCloseButton: true,
      closeButtonText: 'cancel'.tr,
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: isEdit ? 'update_label'.tr : 'add_incident'.tr,
      onSaveAndClose: _onAddIncident,
      scrollable: false,
      contentPadding: EdgeInsets.zero,
      topContent: Container(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
        child: TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: theme.primaryColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(text: 'incident_details'.tr),
            Tab(text: 'attachments_label'.tr),
          ],
        ),
      ),
      content: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Incident Details
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. DEPS Type
                Row(
                  children: [
                    Expanded(
                      child: SearchableDropdown<String>(
                        label: 'deps_type'.tr,
                        hint: 'Select DEPS Type',
                        value: _depsType,
                        isRequired: true,
                        items: _depsTypes
                            .map((t) => SearchableDropdownItem(value: t, label: t))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _depsType = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),

                    // 2. DEPS Reason
                    Expanded(
                      child: LazyMockupSearchableDropdown<String>(
                        label: 'deps_reason'.tr,
                        hint: 'Select DEPS Reason',
                        isRequired: true,
                        value: _depsReasonId,
                        selectedOptionData: _depsReasonName != null
                            ? {'id': _depsReasonId, 'codeValue': _depsReasonName}
                            : null,
                        endpoint: Endpoints.searchGeneralCode(),
                        optionLabel: 'codeValue',
                        optionValue: 'id',
                        labelField: 'codeValue',
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "codeValue",
                          "filters": {
                            "codeType": "DEPSReasonMaster"
                          },
                          "select": {
                            "codeValue": true,
                            "id": true
                          }
                        },
                        onChanged: (val) {
                          setState(() => _depsReasonId = val);
                        },
                        onOptionSelected: (data) {
                          if (data is Map) {
                            _depsReasonName = data['codeValue']?.toString();
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 3. Incident Location
                Row(
                  children: [
                    Expanded(
                      child: LazyMockupSearchableDropdown<String>(
                        label: 'incident_location'.tr,
                        hint: 'Select Incident Location',
                        isRequired: true,
                        value: _incidentLocation,
                        selectedOptionData: _incidentLocation != null
                            ? {'codeValue': _incidentLocation}
                            : null,
                        endpoint: Endpoints.searchGeneralCode(),
                        optionLabel: 'codeValue',
                        optionValue: 'codeValue',
                        labelField: 'codeValue',
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "codeValue",
                          "filters": {
                            "codeType": "DepsIncidentLocation"
                          },
                          "select": {
                            "codeValue": true
                          }
                        },
                        onChanged: (val) {
                          setState(() => _incidentLocation = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),

                    // 4. Incident Event
                    Expanded(
                      child: LazyMockupSearchableDropdown<String>(
                        label: 'incident_event'.tr,
                        hint: 'Select Incident Event',
                        isRequired: true,
                        value: _incidentEvent,
                        selectedOptionData: _incidentEvent != null
                            ? {'codeValue': _incidentEvent}
                            : null,
                        endpoint: Endpoints.searchGeneralCode(),
                        optionLabel: 'codeValue',
                        optionValue: 'codeValue',
                        labelField: 'codeValue',
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "codeValue",
                          "filters": {
                            "codeType": "DepsIncidentEvent"
                          },
                          "select": {
                            "codeValue": true
                          }
                        },
                        onChanged: (val) {
                          setState(() => _incidentEvent = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 5. Reporting DateTime & Incident DateTime
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: 'reporting_datetime'.tr),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _pickDateTime(context, false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today,
                                      size: 14, color: theme.primaryColor),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      DateFormat('dd/MM/yyyy HH:mm')
                                          .format(_reportingDateTime),
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold),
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'incident_datetime'.tr,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _pickDateTime(context, true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today,
                                      size: 14, color: theme.primaryColor),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _incidentDateTime != null
                                          ? DateFormat('dd/MM/yyyy HH:mm')
                                              .format(_incidentDateTime!)
                                          : 'Select Date',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _incidentDateTime != null
                                            ? Colors.black87
                                            : theme.hintColor,
                                        fontWeight: _incidentDateTime != null
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (_incidentDateTime != null)
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _incidentDateTime = null;
                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 4),
                                        child: Icon(
                                          Icons.close,
                                          size: 14,
                                          color: theme.hintColor,
                                        ),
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
                ),
                const SizedBox(height: 10),

                // 6. Incident Pkg Qty & CN Invoice Qty
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'incident_pkg_qty'.tr,
                        isRequired: true,
                        hintText: 'Enter quantity',
                        controller: _pkgQtyController,
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          final qty = int.tryParse(val.trim()) ?? 0;
                          if (totalPackages > 0 && qty > totalPackages) {
                            showCommonDialog(
                              title: 'error'.tr,
                              message: 'Incident package quantity cannot exceed CN invoice quantity ($totalPackages).',
                              isError: true,
                            );
                            _pkgQtyController.text = totalPackages.toString();
                            _pkgQtyController.selection = TextSelection.fromPosition(
                                TextPosition(offset: _pkgQtyController.text.length));
                          }
                          final currentQty = int.tryParse(_pkgQtyController.text.trim()) ?? 0;
                          if (currentQty > 0 && _selectedPackageSerials.length > currentQty) {
                            setState(() {
                              _selectedPackageSerials =
                                  _selectedPackageSerials.take(currentQty).toList();
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomReadOnlyField(
                        label: 'cn_invoice_qty'.tr,
                        value: '$totalPackages',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 7. Package Numbers Multi-Select
                if (packageItems.isNotEmpty) ...[
                  MockupMultiSelectDropdown(
                    label: 'package_numbers_serials'.tr,
                    hint: 'Select package numbers...',
                    valueText: _selectedPackageSerials.join(', '),
                    selectedValues: _selectedPackageSerials,
                    items: packageItems,
                    optionLabelKey: 'serialNo',
                    optionValueKey: 'serialNo',
                    onChanged: (selections) {
                      final maxQty = int.tryParse(_pkgQtyController.text.trim()) ?? 0;
                      if (maxQty > 0 && selections.length > maxQty) {
                        showCommonDialog(
                          title: 'error'.tr,
                          message: 'Cannot select more than $maxQty packages.',
                          isError: true,
                        );
                        setState(() {
                          _selectedPackageSerials = selections.take(maxQty).toList();
                        });
                      } else {
                        setState(() {
                          _selectedPackageSerials = selections;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                ],

                // 8. CN Invoice Value & Claim Amount
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'cn_invoice_value'.tr,
                        hintText: 'Enter invoice value',
                        controller: _invoiceValueController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        label: 'claim_amount'.tr,
                        hintText: 'Enter claim amount',
                        controller: _claimAmountController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 9. Seal Status & Incident Reported By
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'seal_status'.tr,
                        hintText: 'Intact / Broken',
                        controller: _sealStatusController,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SearchableDropdown<String>(
                        label: 'reported_by'.tr,
                        hint: 'Select Reported By',
                        value: _reportedBy,
                        isRequired: true,
                        items: _reportedByOptions
                            .map((r) => SearchableDropdownItem(value: r, label: r))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _reportedBy = val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 10. Item Description
                CustomTextField(
                  label: 'incident_description'.tr,
                  hintText: 'Enter incident description or details...',
                  controller: _descriptionController,
                ),
              ],
            ),
          ),

          // Tab 2: Attachments
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: DepsDocumentUploadWidget(
              attachmentsList: _attachmentsList,
              onChanged: (updated) {
                // Attachments updated
              },
            ),
          ),
        ],
      ),
    );
  }
}
