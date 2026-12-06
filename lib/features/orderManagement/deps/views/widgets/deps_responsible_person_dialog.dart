import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/services/api/endpoints.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../core/widgets/dialogs/common_dialog.dart';
import '../../../../../core/widgets/dialogs/common_form_dialog.dart';
import '../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../../../../core/widgets/inputs/custom_text_field.dart';

void showResponsiblePersonDialog({
  required BuildContext context,
  Map<String, dynamic>? initialData,
  int? editIndex,
  required Function(Map<String, dynamic> person, int? editIndex) onSave,
  double claimVal = 0.0,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => DepsResponsiblePersonDialog(
      initialData: initialData,
      editIndex: editIndex,
      onSave: onSave,
      claimVal: claimVal,
    ),
  );
}

class DepsResponsiblePersonDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final int? editIndex;
  final Function(Map<String, dynamic> person, int? editIndex) onSave;
  final double claimVal;

  const DepsResponsiblePersonDialog({
    super.key,
    this.initialData,
    this.editIndex,
    required this.onSave,
    this.claimVal = 0.0,
  });

  @override
  State<DepsResponsiblePersonDialog> createState() => _DepsResponsiblePersonDialogState();
}

class _DepsResponsiblePersonDialogState extends State<DepsResponsiblePersonDialog> {
  String? popupRoleId;
  String? popupRoleName;
  String? popupUserId;
  String? popupUserName;

  late final TextEditingController recoveryPercentCtrl;
  late final TextEditingController recoveryAmountCtrl;
  late final TextEditingController remarksCtrl;

  @override
  void initState() {
    super.initState();
    popupRoleId = widget.initialData?['roleId']?.toString();
    popupRoleName = widget.initialData?['roleName']?.toString();
    popupUserId = widget.initialData?['userId']?.toString();
    popupUserName = widget.initialData?['userName']?.toString();

    recoveryPercentCtrl = TextEditingController(
      text: widget.initialData?['recoveryPercentage']?.toString() ?? '',
    );
    recoveryAmountCtrl = TextEditingController(
      text: widget.initialData?['recoveryAmount']?.toString() ?? '',
    );
    remarksCtrl = TextEditingController(
      text: widget.initialData?['remarks']?.toString() ?? '',
    );

    if (widget.claimVal > 0) {
      if (recoveryPercentCtrl.text.isNotEmpty && recoveryAmountCtrl.text.isEmpty) {
        final pct = double.tryParse(recoveryPercentCtrl.text.trim());
        if (pct != null) {
          recoveryAmountCtrl.text = ((widget.claimVal * pct) / 100.0).toStringAsFixed(2);
        }
      } else if (recoveryAmountCtrl.text.isNotEmpty && recoveryPercentCtrl.text.isEmpty) {
        final amt = double.tryParse(recoveryAmountCtrl.text.trim());
        if (amt != null) {
          recoveryPercentCtrl.text = ((amt / widget.claimVal) * 100.0).toStringAsFixed(1);
        }
      }
    }
  }

  @override
  void dispose() {
    recoveryPercentCtrl.dispose();
    recoveryAmountCtrl.dispose();
    remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editIndex != null;

    return CommonFormDialog(
      title: isEdit ? 'edit_responsible_person'.tr : 'add_responsible_person'.tr,
      headerColor: Theme.of(context).primaryColor,
      showCloseIcon: true,
      showFooter: true,
      showCloseButton: true,
      closeButtonText: 'cancel'.tr,
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: isEdit ? 'update_label'.tr : 'add_incident'.tr,
      onSaveAndClose: () {
        if (popupRoleId == null || popupRoleId!.isEmpty) {
          showCommonDialog(
            title: 'Validation Error',
            message: 'Please select a Role',
            isError: true,
          );
          return;
        }
        if (popupUserId == null || popupUserId!.isEmpty) {
          showCommonDialog(
            title: 'Validation Error',
            message: 'Please select a User',
            isError: true,
          );
          return;
        }

        final personData = <String, dynamic>{
          if (widget.initialData?['id'] != null) 'id': widget.initialData!['id'],
          if (widget.initialData?['depsIncidentId'] != null)
            'depsIncidentId': widget.initialData!['depsIncidentId'],
          'roleId': popupRoleId,
          'roleName': popupRoleName ?? '—',
          'userId': popupUserId,
          'userName': popupUserName ?? '—',
          'recoveryPercentage': recoveryPercentCtrl.text.trim(),
          'recoveryAmount': recoveryAmountCtrl.text.trim(),
          'remarks': remarksCtrl.text.trim(),
        };

        widget.onSave(personData, widget.editIndex);
        Navigator.of(context).pop();
        SnackbarHelper.showSuccess(
          isEdit ? 'Responsible person updated' : 'Responsible person added',
          title: "Success",
        );
      },
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Role Dropdown (DEP-06)
            LazyMockupSearchableDropdown<String>(
              label: 'role_label'.tr,
              hint: 'Select Role...',
              value: popupRoleId,
              selectedOptionData: popupRoleName != null && popupRoleId != null
                  ? {'id': popupRoleId, 'roleName': popupRoleName}
                  : null,
              endpoint: Endpoints.searchRole(),
              optionLabel: 'roleName',
              optionValue: 'id',
              labelField: 'roleName',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "roleName",
                "select": {
                  "roleName": true,
                  "id": true,
                }
              },
              onChanged: (val) {
                setState(() {
                  popupRoleId = val;
                  if (val == null || val.isEmpty) {
                    popupRoleId = null;
                    popupRoleName = null;
                  }
                });
              },
              onOptionSelected: (data) {
                setState(() {
                  if (data is Map) {
                    popupRoleName = data['roleName']?.toString();
                    popupRoleId = data['id']?.toString() ?? popupRoleId;
                  } else if (data == null) {
                    popupRoleId = null;
                    popupRoleName = null;
                  }
                });
              },
            ),
            const SizedBox(height: 12),

            // 2. User Dropdown (DEP-06)
            LazyMockupSearchableDropdown<String>(
              label: 'user_label'.tr,
              hint: 'Select User...',
              value: popupUserId,
              selectedOptionData: popupUserName != null && popupUserId != null
                  ? {'id': popupUserId, 'nameCode': popupUserName}
                  : null,
              endpoint: Endpoints.searchUser(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "nameCode",
                "filters": {
                  "isActive": true,
                },
                "select": {
                  "nameCode": true,
                  "id": true,
                }
              },
              onChanged: (val) {
                setState(() {
                  popupUserId = val;
                  if (val == null || val.isEmpty) {
                    popupUserId = null;
                    popupUserName = null;
                  }
                });
              },
              onOptionSelected: (data) {
                setState(() {
                  if (data is Map) {
                    popupUserName = data['nameCode']?.toString();
                    popupUserId = data['id']?.toString() ?? popupUserId;
                  } else if (data == null) {
                    popupUserId = null;
                    popupUserName = null;
                  }
                });
              },
            ),
            const SizedBox(height: 12),

            // 3. Recovery Percentage & Amount (DEP-07)
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'recovery_percent'.tr,
                    hintText: 'e.g. 50',
                    controller: recoveryPercentCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      if (widget.claimVal > 0) {
                        final pct = double.tryParse(val.trim());
                        if (pct != null) {
                          final calcAmt = (widget.claimVal * pct) / 100.0;
                          final textVal = calcAmt.toStringAsFixed(2);
                          recoveryAmountCtrl.value = TextEditingValue(
                            text: textVal,
                            selection: TextSelection.collapsed(offset: textVal.length),
                          );
                        } else {
                          recoveryAmountCtrl.clear();
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    label: 'recovery_amount'.tr,
                    hintText: '0.00',
                    controller: recoveryAmountCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      if (widget.claimVal > 0) {
                        final amt = double.tryParse(val.trim());
                        if (amt != null) {
                          final calcPct = (amt / widget.claimVal) * 100.0;
                          final textVal = calcPct.toStringAsFixed(1);
                          recoveryPercentCtrl.value = TextEditingValue(
                            text: textVal,
                            selection: TextSelection.collapsed(offset: textVal.length),
                          );
                        } else {
                          recoveryPercentCtrl.clear();
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. Remarks
            CustomTextField(
              label: 'remarks_label'.tr,
              hintText: 'Enter remarks...',
              controller: remarksCtrl,
            ),
          ],
        ),
      ),
    );
  }
}
