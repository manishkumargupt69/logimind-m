import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/services/api/endpoints.dart';
import '../../../../../core/widgets/dialogs/common_dialog.dart';
import '../../../../../core/widgets/dialogs/common_form_dialog.dart';
import '../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../../../../core/widgets/inputs/custom_text_field.dart';
import '../../controllers/deps_controller.dart';
import 'deps_responsible_person_dialog.dart';

void showDepsAddInvestigationDialog({
  required BuildContext context,
  required String depsId,
  required Map<String, dynamic> incident,
  VoidCallback? onSaved,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => DepsAddInvestigationDialog(
      depsId: depsId,
      incident: incident,
      onSaved: onSaved,
    ),
  );
}

class DepsAddInvestigationDialog extends StatefulWidget {
  final String depsId;
  final Map<String, dynamic> incident;
  final VoidCallback? onSaved;

  const DepsAddInvestigationDialog({
    super.key,
    required this.depsId,
    required this.incident,
    this.onSaved,
  });

  @override
  State<DepsAddInvestigationDialog> createState() => _DepsAddInvestigationDialogState();
}

class _DepsAddInvestigationDialogState extends State<DepsAddInvestigationDialog> {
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
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final inc = widget.incident;

    _investigatorId = inc['investigatorId']?.toString();

    if (inc['investigatorName'] != null) {
      _investigatorName = inc['investigatorName'].toString();
    } else if (inc['investigator'] is Map) {
      final m = inc['investigator'] as Map;
      if (m['nameCode'] != null) {
        _investigatorName = m['nameCode'].toString();
      }
    }

    if (inc['investigationFindingId'] != null) {
      _investigationFindingId = inc['investigationFindingId'].toString();
    } else if (inc['investigationFinding'] is Map) {
      final f = inc['investigationFinding'] as Map;
      if (f['id'] != null) {
        _investigationFindingId = f['id'].toString();
      }
    }

    if (inc['investigationFindingName'] != null) {
      _investigationFindingName = inc['investigationFindingName'].toString();
    } else if (inc['investigationFinding'] is Map) {
      final f = inc['investigationFinding'] as Map;
      if (f['codeValue'] != null) {
        _investigationFindingName = f['codeValue'].toString();
      }
    }

    if (inc['depsIncidentStatusId'] != null) {
      _incidentStatusId = inc['depsIncidentStatusId'].toString();
    } else if (inc['incidentStatusId'] != null) {
      _incidentStatusId = inc['incidentStatusId'].toString();
    } else if (inc['depsIncidentStatus'] is Map) {
      final s = inc['depsIncidentStatus'] as Map;
      if (s['id'] != null) {
        _incidentStatusId = s['id'].toString();
      }
    }

    if (inc['incidentStatusName'] != null) {
      _incidentStatusName = inc['incidentStatusName'].toString();
    } else if (inc['depsIncidentStatus'] is Map) {
      final s = inc['depsIncidentStatus'] as Map;
      if (s['codeValue'] != null) {
        _incidentStatusName = s['codeValue'].toString();
      }
    }

    _assessedClaimAmountController.text = inc['assessedClaimAmount']?.toString() ?? '';
    _recoverySettledAmountController.text = inc['recoverySettledAmount']?.toString() ?? '';

    if (inc['recoverySettlementModeId'] != null) {
      _settlementModeId = inc['recoverySettlementModeId'].toString();
    } else if (inc['settlementModeId'] != null) {
      _settlementModeId = inc['settlementModeId'].toString();
    } else if (inc['recoverySettlementMode'] is Map) {
      final m = inc['recoverySettlementMode'] as Map;
      if (m['id'] != null) {
        _settlementModeId = m['id'].toString();
      }
    }

    if (inc['settlementModeName'] != null) {
      _settlementModeName = inc['settlementModeName'].toString();
    } else if (inc['recoverySettlementMode'] is Map) {
      final m = inc['recoverySettlementMode'] as Map;
      if (m['codeValue'] != null) {
        _settlementModeName = m['codeValue'].toString();
      }
    }

    if (inc['investigationFindingRemarks'] != null) {
      _findingRemarksController.text = inc['investigationFindingRemarks'].toString();
    } else if (inc['findingRemarks'] != null) {
      _findingRemarksController.text = inc['findingRemarks'].toString();
    }

    if (inc['supervisorRemarks'] != null) {
      _supervisorRemarksController.text = inc['supervisorRemarks'].toString();
    }

    if (inc['responsiblePersons'] is List) {
      _responsiblePersonsList.addAll(
        (inc['responsiblePersons'] as List)
            .whereType<Map>()
            .map((r) => Map<String, dynamic>.from(r)),
      );
    }
  }

  @override
  void dispose() {
    _assessedClaimAmountController.dispose();
    _recoverySettledAmountController.dispose();
    _findingRemarksController.dispose();
    _supervisorRemarksController.dispose();
    super.dispose();
  }

  Future<void> _onSaveInvestigation() async {
    final inc = widget.incident;
    final incidentId = inc['id']?.toString() ?? inc['depsIncidentId']?.toString();

    if (incidentId == null || incidentId.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Incident ID is missing.',
        isError: true,
      );
      return;
    }

    final controller = Get.find<DepsController>();
    setState(() => _isSaving = true);

    final payload = <String, dynamic>{
      "depsIncidentId": incidentId,
      if (_investigatorId != null && _investigatorId!.isNotEmpty) "investigatorId": _investigatorId,
      if (_investigatorName != null && _investigatorName!.isNotEmpty) "investigatorName": _investigatorName,
      if (_investigationFindingId != null && _investigationFindingId!.isNotEmpty)
        "investigationFindingId": _investigationFindingId,
      "investigationFindingRemarks": _findingRemarksController.text.trim(),
      "assessedClaimAmount": double.tryParse(_assessedClaimAmountController.text.trim()) ?? 0,
      "recoverySettledAmount": double.tryParse(_recoverySettledAmountController.text.trim()) ?? 0,
      if (_settlementModeId != null && _settlementModeId!.isNotEmpty)
        "recoverySettlementModeId": _settlementModeId,
      if (_incidentStatusId != null && _incidentStatusId!.isNotEmpty)
        "depsIncidentStatusId": _incidentStatusId,
      "supervisorRemarks": _supervisorRemarksController.text.trim(),
      "responsiblePersons": _responsiblePersonsList.map((r) {
        return {
          if (r['id'] != null) "id": r['id'],
          "depsIncidentId": r['depsIncidentId'] ?? incidentId,
          "roleId": r['roleId'],
          if (r['roleName'] != null) "roleName": r['roleName'],
          "userId": r['userId'],
          if (r['userName'] != null) "userName": r['userName'],
          "recoveryPercentage": double.tryParse(r['recoveryPercentage']?.toString() ?? '0') ?? 0,
          "recoveryAmount": double.tryParse(r['recoveryAmount']?.toString() ?? '0') ?? 0,
          "remarks": r['remarks'] ?? "",
        };
      }).toList(),
    };

    final success = await controller.saveInvestigation(
      incidentId: incidentId,
      payload: payload,
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        Navigator.of(context).pop();
        widget.onSaved?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settledAmt = double.tryParse(_recoverySettledAmountController.text.trim());
    final assessedAmt = double.tryParse(_assessedClaimAmountController.text.trim());
    final incSettled = double.tryParse(widget.incident['recoverySettledAmount']?.toString() ?? '');
    final incAssessed = double.tryParse(widget.incident['assessedClaimAmount']?.toString() ?? '');
    final incClaim = double.tryParse(widget.incident['claimAmount']?.toString() ?? '');

    final claimVal = (settledAmt != null && settledAmt > 0)
        ? settledAmt
        : ((assessedAmt != null && assessedAmt > 0)
            ? assessedAmt
            : (incSettled ?? incAssessed ?? incClaim ?? 0.0));

    final incNumber = widget.incident['depsIncidentNumber']?.toString();
    final depsType = widget.incident['depsType'] ?? 'Damage';

    return CommonFormDialog(
      title: incNumber != null && incNumber.isNotEmpty
          ? 'Investigation ($incNumber)'
          : 'Incident Investigation',
      headerColor: theme.primaryColor,
      showCloseIcon: true,
      showFooter: true,
      showCloseButton: true,
      closeButtonText: 'Cancel',
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: _isSaving ? 'Saving...' : 'Save Investigation',
      onSaveAndClose: _isSaving ? null : _onSaveInvestigation,
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header summary chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.search_outlined, size: 18, color: theme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'Incident Type: $depsType',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 1. Investigator
            LazyMockupSearchableDropdown<String>(
              label: 'INVESTIGATOR',
              hint: 'Select Investigator...',
              value: _investigatorId,
              selectedOptionData: _investigatorName != null && _investigatorId != null
                  ? {'id': _investigatorId, 'nameCode': _investigatorName}
                  : null,
              endpoint: Endpoints.searchUser(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "nameCode",
                "filters": {
                  "isActive": true
                },
                "select": {
                  "nameCode": true,
                  "id": true
                }
              },
              onChanged: (val) {
                setState(() => _investigatorId = val);
              },
              onOptionSelected: (data) {
                if (data is Map) {
                  _investigatorName = data['nameCode']?.toString();
                }
              },
            ),
            const SizedBox(height: 12),

            // 2. Investigation Finding
            LazyMockupSearchableDropdown<String>(
              label: 'INVESTIGATION FINDING',
              hint: 'Select Investigation Finding...',
              value: _investigationFindingId,
              selectedOptionData: _investigationFindingName != null && _investigationFindingId != null
                  ? {'id': _investigationFindingId, 'codeValue': _investigationFindingName}
                  : null,
              endpoint: Endpoints.searchGeneralCode(),
              optionLabel: 'codeValue',
              optionValue: 'id',
              labelField: 'codeValue',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "codeValue",
                "filters": {
                  "codeType": "DepsInvestigationFinding"
                },
                "select": {
                  "codeValue": true,
                  "id": true
                }
              },
              onChanged: (val) {
                setState(() => _investigationFindingId = val);
              },
              onOptionSelected: (data) {
                if (data is Map) {
                  _investigationFindingName = data['codeValue']?.toString();
                }
              },
            ),
            const SizedBox(height: 12),

            // 3. Incident Status
            LazyMockupSearchableDropdown<String>(
              label: 'INCIDENT STATUS',
              hint: 'Select Incident Status...',
              value: _incidentStatusId,
              selectedOptionData: _incidentStatusName != null && _incidentStatusId != null
                  ? {'id': _incidentStatusId, 'codeValue': _incidentStatusName}
                  : null,
              endpoint: Endpoints.searchGeneralCode(),
              optionLabel: 'codeValue',
              optionValue: 'id',
              labelField: 'codeValue',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "codeValue",
                "filters": {
                  "codeType": "DepsIncidentStatus"
                },
                "select": {
                  "codeValue": true,
                  "id": true
                }
              },
              onChanged: (val) {
                setState(() => _incidentStatusId = val);
              },
              onOptionSelected: (data) {
                if (data is Map) {
                  _incidentStatusName = data['codeValue']?.toString();
                }
              },
            ),
            const SizedBox(height: 12),

            // 4. Assessed Claim Amount & Recovery Settled Amount
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'ASSESSED CLAIM AMOUNT (₹)',
                    hintText: 'Enter assessed amount',
                    controller: _assessedClaimAmountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    label: 'RECOVERY / SETTLED AMOUNT (₹)',
                    hintText: 'Enter recovery amount',
                    controller: _recoverySettledAmountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 5. Recovery Settlement Mode
            LazyMockupSearchableDropdown<String>(
              label: 'RECOVERY SETTLEMENT MODE',
              hint: 'Select Settlement Mode...',
              value: _settlementModeId,
              selectedOptionData: _settlementModeName != null && _settlementModeId != null
                  ? {'id': _settlementModeId, 'codeValue': _settlementModeName}
                  : null,
              endpoint: Endpoints.searchGeneralCode(),
              optionLabel: 'codeValue',
              optionValue: 'id',
              labelField: 'codeValue',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "codeValue",
                "filters": {
                  "codeType": "DepsSettlementMode"
                },
                "select": {
                  "codeValue": true,
                  "id": true
                }
              },
              onChanged: (val) {
                setState(() => _settlementModeId = val);
              },
              onOptionSelected: (data) {
                if (data is Map) {
                  _settlementModeName = data['codeValue']?.toString();
                }
              },
            ),
            const SizedBox(height: 12),

            // 6. Investigation Finding Remarks
            CustomTextField(
              label: 'INVESTIGATION FINDING REMARKS',
              hintText: 'Enter finding remarks...',
              controller: _findingRemarksController,
            ),
            const SizedBox(height: 12),

            // 7. Supervisor Remarks
            CustomTextField(
              label: 'SUPERVISOR REMARKS',
              hintText: 'Enter supervisor remarks...',
              controller: _supervisorRemarksController,
            ),
            const SizedBox(height: 16),

            // 8. Responsible Persons Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RESPONSIBLE PERSONS (${_responsiblePersonsList.length})',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                    letterSpacing: 0.5,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    showResponsiblePersonDialog(
                      context: context,
                      claimVal: claimVal,
                      onSave: (newPerson, editIndex) {
                        setState(() {
                          _responsiblePersonsList.add(newPerson);
                        });
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text(
                    'Add Person',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_responsiblePersonsList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  'No responsible persons added yet. Click "+ Add Person" to assign responsibility.',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _responsiblePersonsList.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 8),
                itemBuilder: (ctx, index) {
                  final item = _responsiblePersonsList[index];
                  final role = item['roleName'] ?? '—';
                  final user = item['userName'] ?? '—';
                  final pct = item['recoveryPercentage'] ?? '0';
                  final amt = item['recoveryAmount'] ?? '0';
                  final remarks = item['remarks']?.toString() ?? '';

                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$role - $user',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Recovery: $pct% (₹$amt)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (remarks.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Remarks: $remarks',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Edit Responsible Person button
                        IconButton(
                          icon: Icon(Icons.edit_outlined, color: theme.primaryColor, size: 18),
                          tooltip: 'Edit Responsible Person',
                          onPressed: () {
                            showResponsiblePersonDialog(
                              context: context,
                              initialData: item,
                              editIndex: index,
                              claimVal: claimVal,
                              onSave: (updatedPerson, editIdx) {
                                if (editIdx != null) {
                                  setState(() {
                                    _responsiblePersonsList[editIdx] = updatedPerson;
                                  });
                                }
                              },
                            );
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        // Delete button
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                          tooltip: 'Delete Responsible Person',
                          onPressed: () {
                            setState(() {
                              _responsiblePersonsList.removeAt(index);
                            });
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
