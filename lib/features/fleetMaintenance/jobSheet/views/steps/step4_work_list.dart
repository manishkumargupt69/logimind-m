import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io' as io;
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'steps_shared_widgets.dart';

final RxSet<String> _removingPmUniqueIds = <String>{}.obs;

class Step4WorkList extends GetView<JobSheetFormController> {
  const Step4WorkList({super.key});

  void _showAddManualTaskDialog(BuildContext context, {bool isEditing = false}) {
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
                          Text(
                            isEditing ? 'Edit Task' : 'Add Manually',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final count = controller.complaints.where((c) {
                              if (c.complaintController.text != 'Manually Added') return false;
                              if (!c.moveToWorkList.value) return false;
                              return true;
                            }).length;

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
                          controller.clearManualForm();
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
                        LazyMockupSearchableDropdown<String>(
                          label: 'ITEM SUB GROUP',
                          isRequired: true,
                          hint: 'Select Item Sub Group',
                          value: controller.manualSelectedWorkGroupId.value.isEmpty
                              ? null
                              : controller.manualSelectedWorkGroupId.value,
                          endpoint: Endpoints.searchItemSubGroup(),
                          optionLabel: 'nameCode',
                          optionValue: 'id',
                          labelField: 'nameCode',
                          autoSort: false,
                          selectedOptionData: controller.manualSelectedWorkGroupId.value.isEmpty
                              ? null
                              : {
                            'id': controller.manualSelectedWorkGroupId.value,
                            'nameCode': controller.manualSelectedWorkGroupLabel.value,
                          },
                          payload: const {
                            "sortOrder": "asc",
                            "sortBy": "nameCode",
                            "page": 1,
                            "limit": 10,
                            "select": {
                              "id": true,
                              "itemSubGroupName": true,
                              "nameCode": true,
                              "itemGroup": {
                                "select": {
                                  "itemGroupName": true,
                                },
                              },
                            },
                            "filters": {
                              "itemGroup": {
                                "itemGroupName": "Fleet Maintenance",
                              },
                            },
                          },
                          /*

                            },
                          },
                          payload: const {
                            "page": 0,
                            "limit": 100,
                            "select": {
                              "id": true,
                              // test multi
                              // line
                              "itemWorkSubGroup": {
                                "select": {
                                  "id": true,
                                  "codeType": true,
                                  "codeValue": true,
                                },
                              },
                            },
                            "filters": {
                              "itemWorkGroupMaster": {
                                "itemWorkGroup": {"codeValue": "Fleet Maintenance"},
                              },
                            },
                          },
                          */
                          onChanged: (val) => controller.onManualWorkGroupChanged(val),
                          onOptionSelected: (opt) {
                            if (opt != null) {
                              controller.manualSelectedWorkGroupLabel.value =
                                  opt['nameCode']?.toString() ??
                                  opt['itemSubGroupName']?.toString() ??
                                  '';
                            }
                          },
                        ),
                        const SizedBox(height: 12),

                        Obx(() {
                          final hasGroup = controller.manualSelectedWorkGroupId.value.isNotEmpty;
                          if (!hasGroup) {
                            return const SizedBox.shrink();
                          }
                          if (controller.manualIsLoadingWorkItems.value) {
                            return const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Center(child: CircularProgressIndicator()),
                                SizedBox(height: 12),
                              ],
                            );
                          }
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LazyMockupMultiSearchableDropdown<String>(
                                label: 'WORK ITEM',
                                isRequired: true,
                                hint: 'Select Work Item',
                                values: controller.manualSelectedWorkItemId.value.isEmpty
                                    ? <String>[]
                                    : controller.manualSelectedWorkItemId.value.split(',').map((e) => e.trim()).toList(),
                                endpoint: Endpoints.searchItem(),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                selectedOptionsData: controller.manualSelectedWorkItemId.value.isEmpty
                                    ? <Map<String, dynamic>>[]
                                    : List<Map<String, dynamic>>.from(
                                  controller.manualSelectedWorkItemId.value.split(',').asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final idVal = entry.value.trim();
                                    final labels = controller.manualSelectedWorkItemLabel.value.split(',');
                                    final labelVal = idx < labels.length ? labels[idx].trim() : idVal;
                                    return {
                                      'id': idVal,
                                      'nameCode': labelVal,
                                    };
                                  }),
                                ),
                                payload: {
                                  "page": 1,
                                  "limit": 10,
                                  "sortBy": "nameCode",
                                  "sortOrder": "asc",
                                  "select": {
                                    "id": true,
                                    "nameCode": true,
                                    "itemName": true,
                                    "itemCode": true,
                                    "itemSubGroupId": true,
                                    "workSubGroupId": true,
                                    "item": true,
                                  },
                                  "filters": {
                                    "itemSubGroupId": controller.manualSelectedWorkGroupId.value,
                                    "goodsService": {
                                      "codeValue": "Services",
                                    },
                                  },
                                },
                                /*
                                  "filters": {
                                    "itemSubGroupId": {
                                      "equals": controller.manualSelectedWorkGroupId.value,
                                    },
                                    "goodsService": {
                                      "codeValue": {
                                        "equals": "Services",
                                      },
                                    },
                                  },
                                },
                                */
                                onChanged: (val) {
                                  controller.manualSelectedWorkItemId.value = val?.join(', ') ?? '';
                                },
                                onOptionSelected: (opt) {
                                  if (opt != null && opt.isNotEmpty) {
                                    final labels = opt.map((e) => e['nameCode']?.toString() ?? '').join(', ');
                                    controller.manualSelectedWorkItemLabel.value = labels;
                                  } else {
                                    controller.manualSelectedWorkItemLabel.value = '';
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        }),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'VOICE NOTE RECORDED',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Obx(() => CustomAudioRecorderField(
                              isRecording: controller.isRecording.value,
                              audioPath: controller.currentRecordPath.value,
                              onStartRecording: () => controller.startRecording(),
                              onStopRecording: () => controller.stopRecording(),
                              onDeleteAudio: () => controller.currentRecordPath.value = '',
                              currentlyPlayingPath: controller.currentlyPlayingPath.value,
                              audioPlayerState: controller.audioPlayerState.value,
                              audioDuration: controller.audioDuration.value,
                              audioPosition: controller.audioPosition.value,
                              onPlayAudio: (path) => controller.playAudio(path),
                              onSeekAudio: (newPos) => controller.seekAudio(newPos),
                            )),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'REMARKS',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: controller.manualRemarksCtrl,
                              maxLines: 3,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Add additional details or context...',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 14,
                                ),
                                contentPadding: const EdgeInsets.all(16),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                    width: 1.0,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: colorScheme.primary,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                controller.clearManualForm();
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
                                    if (controller.manualSelectedWorkGroupId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Item Sub Group selection is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.manualSelectedWorkItemId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Work Item selection is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final wasEditing = isEditing;
                                    final success = controller.addOrUpdateManualWorkItem();
                                    if (success) {
                                      Get.snackbar(
                                        'Success',
                                        wasEditing
                                            ? 'Task updated successfully.'
                                            : 'Task added successfully.',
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
                                    if (controller.manualSelectedWorkGroupId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Item Sub Group selection is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.manualSelectedWorkItemId.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Work Item selection is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final wasEditing = isEditing;
                                    final success = controller.addOrUpdateManualWorkItem();
                                    if (success) {
                                      Navigator.of(context).pop();
                                      Get.snackbar(
                                        'Success',
                                        wasEditing
                                            ? 'Task updated successfully.'
                                            : 'Task added successfully.',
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

  Widget _buildStep4MechanicsRow(
      BuildContext context,
      String workGroupId,
      String workItemId,
      String workItemLabel, {
      String? workGroupLabel,
      String? itemWorkStatus,
      }) {
    return Obx(() {
      final itemMechs = controller.assignedMechanics
          .where(
            (m) =>
        m['workGroupId'] == workGroupId &&
            m['workItemId'] == workItemId,
      )
          .toList();

      final bool hasMechs = itemMechs.isNotEmpty;
      final colorScheme = Theme.of(context).colorScheme;

      return Padding(
        padding: const EdgeInsets.only(left: 10, right: 10, top: 4, bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (hasMechs) ...[
                    ...itemMechs.map((m) {
                      final name = m['name']?.toString() ?? '';
                      String initials = '—';
                      final parts = name.trim().split(' ');
                      if (parts.length >= 2) {
                        initials = (parts[0][0] + parts[1][0]).toUpperCase();
                      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
                        initials = parts[0][0].toUpperCase();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 11,
                              backgroundColor: const Color(0xFFE8EEFB),
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4A68D6),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (m['skillLevel'] != null && m['skillLevel'].toString().isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F8F0),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        m['skillLevel'].toString(),
                                        style: const TextStyle(
                                          color: Color(0xFF16A34A),
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ] else ...[
                    const Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Unassigned',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                controller.fetchPopupMechanics(workGroupId);
                _showManageMechanicsDialog(
                  context,
                  workGroupId,
                  workItemId,
                  workItemLabel,
                  workGroupLabel: workGroupLabel,
                  itemWorkStatus: itemWorkStatus,
                );
              },
              child: Text(
                hasMechs ? 'Manage' : 'Assign',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAccordionBanner({
    required String title,
    required int count,
    required bool isExpanded,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: iconColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Colors.grey.shade600,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPmRemarksBlock(BuildContext context, PMChecklistItem pm) {
    return Obx(() {
      final textVal = pm.remarks.value;
      return InkWell(
        onTap: () => _showEditPmRemarksDialog(context, pm),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ExpandableRemarksText(
                  text: textVal.isNotEmpty ? textVal : 'Add remarks...',
                  isItalicPlaceholder: true,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.edit_outlined, size: 12, color: Colors.grey),
            ],
          ),
        ),
      );
    });
  }

  void _showEditPmRemarksDialog(BuildContext context, PMChecklistItem pm) {
    final textCtrl = TextEditingController(text: pm.remarks.value);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'Edit PM Remarks',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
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

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: textCtrl,
                        maxLines: 3,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter technical remarks...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 14,
                          ),
                          contentPadding: const EdgeInsets.all(16),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1.0,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: colorScheme.primary,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              foregroundColor: Colors.grey.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                            ),
                            onPressed: () {
                              pm.remarks.value = textCtrl.text.trim();
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Save',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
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
          ),
        );
      },
    );
  }

  void _showManageMechanicsDialog(
    BuildContext context,
    String workGroupId,
    String workItemId,
    String workItemLabel, {
    String? workGroupLabel,
    String? itemWorkStatus,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        String effectiveWorkGroupId = workGroupId.trim();
        String effectiveWorkGroupLabel = (workGroupLabel ?? '').trim();

        if (effectiveWorkGroupId.isEmpty && effectiveWorkGroupLabel.isNotEmpty) {
          final match = controller.workGroups.firstWhereOrNull((g) {
            final sub = g['itemWorkSubGroup'] ?? {};
            final val = (sub['codeValue']?.toString() ?? g['codeValue']?.toString() ?? '').trim().toLowerCase();
            return val == effectiveWorkGroupLabel.toLowerCase();
          });
          if (match != null) {
            effectiveWorkGroupId = match['id']?.toString() ?? '';
          }
        }

        if (effectiveWorkGroupLabel.isEmpty && effectiveWorkGroupId.isNotEmpty) {
          final match = controller.workGroups.firstWhereOrNull((g) =>
              g['id']?.toString() == effectiveWorkGroupId ||
              g['itemWorkSubGroup']?['id']?.toString() == effectiveWorkGroupId ||
              g['itemWorkSubGroup']?['itemWorkSubGroupId']?.toString() == effectiveWorkGroupId);
          if (match != null) {
            final sub = match['itemWorkSubGroup'] ?? {};
            effectiveWorkGroupLabel = sub['codeValue']?.toString() ?? match['codeValue']?.toString() ?? '';
          }
        }

        final queryGroupId = effectiveWorkGroupId.isNotEmpty ? effectiveWorkGroupId : workGroupId;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Manage Mechanics',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(
                          Icons.close,
                          color: Colors.black54,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  color: const Color(0xFFF1F3FB),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Obx(() {
                    if (controller.isLoadingPopupMechanics.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.popupMechanicOptions.isEmpty) {
                      return const Text(
                        'No mechanics found for this work group.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: LazyMockupSearchableDropdown<String>(
                            label: 'Find mechanic...',
                            hint: 'Select Mechanic',
                            value:
                            controller.selectedPopupMechanicId.value.isEmpty
                                ? null
                                : controller.selectedPopupMechanicId.value,
                            endpoint: Uri.parse(
                              '${Endpoints.baseUrl}/mechanicMaster/search-mechanicMaster',
                            ),
                            optionLabel: 'name',
                            optionValue: 'id',
                            labelField: 'name',
                            responseTransform: (res) {
                              final rawList = res['data']?['data'] as List? ?? [];
                              final assignedIds = controller.assignedMechanics
                                  .where((m) =>
                                      (m['workGroupId'] == queryGroupId || m['workGroupId'] == workGroupId) &&
                                      m['workItemId'] == workItemId)
                                  .map((m) => m['mechanicId']?.toString())
                                  .toSet();
                              return rawList.where((m) => !assignedIds.contains(m['id']?.toString())).toList();
                            },
                            selectedOptionData:
                            controller.selectedPopupMechanicId.value.isEmpty
                                ? null
                                : {
                              'id': controller
                                  .selectedPopupMechanicId
                                  .value,
                              'name':
                              controller.popupMechanicOptions
                                  .firstWhereOrNull(
                                    (m) =>
                                m['id'] ==
                                    controller
                                        .selectedPopupMechanicId
                                        .value,
                              )?['name'] ??
                                  '',
                            },
                            payload: {
                              'page': 1,
                              'limit': 100,
                              'sortBy': 'createdAt',
                              'sortOrder': 'desc',
                              'include': {
                                'mechanicType': {
                                  'select': {'codeValue': true},
                                },
                                'skillMatrix': {
                                  'select': {
                                    'workSubGroupId': true,
                                    'workSubGroup': {
                                      'select': {
                                        'itemWorkSubGroupId': true,
                                        'itemWorkSubGroup': {
                                          'select': {'codeValue': true},
                                        },
                                      },
                                    },
                                    'skillLevel': {
                                      'select': {'codeValue': true},
                                    },
                                    'fromDate': true,
                                    'toDate': true,
                                  },
                                },
                              },
                              'filters': {
                                'skillMatrix.workSubGroupId': queryGroupId,
                              },
                            },
                            trailingBuilder: (context, item) {
                              final skill = controller.extractMechanicSkill(
                                item,
                                targetWorkSubGroupId: queryGroupId,
                                targetWorkGroupLabel: effectiveWorkGroupLabel,
                              );
                              if (skill.isEmpty) return const SizedBox.shrink();
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F8F0),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  skill,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF16A34A),
                                  ),
                                ),
                              );
                            },
                            onChanged: (val) =>
                            controller.selectedPopupMechanicId.value =
                                val ?? '',
                            onOptionSelected: (opt) {
                              if (opt != null) {
                                final match = controller.popupMechanicOptions
                                    .firstWhereOrNull(
                                      (m) => m['id'] == opt['id'],
                                );
                                if (match == null) {
                                  controller.popupMechanicOptions.add(
                                    Map<String, dynamic>.from(opt),
                                  );
                                }
                                controller.selectedPopupMechanicId.value = opt['id']?.toString() ?? '';

                                controller.assignMechanicToItem(
                                  queryGroupId,
                                  workItemId,
                                  workGroupLabel: effectiveWorkGroupLabel,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    );
                  }),
                ),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: Obx(() {
                    final itemMechs = controller.assignedMechanics
                        .where(
                          (m) =>
                              m['workGroupId'] == workGroupId &&
                              m['workItemId'] == workItemId,
                        )
                        .toList();

                    if (itemMechs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 36),
                        child: Text(
                          'No mechanics assigned to this group yet.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      shrinkWrap: true,
                      itemCount: itemMechs.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, color: Color(0xFFF0F0F0)),
                      itemBuilder: (context, idx) {
                        final m = itemMechs[idx];

                        final pmMatch = controller.pmChecklist.firstWhereOrNull(
                          (p) => p.workItemId.trim().toLowerCase() == workItemId.trim().toLowerCase(),
                        );
                        final compMatch = controller.complaints.firstWhereOrNull(
                          (c) => c.selectedWorkItemId.value.split(',').map((e) => e.trim().toLowerCase()).contains(workItemId.trim().toLowerCase()),
                        );
                        final manualMatch = controller.manualWorkItems.firstWhereOrNull(
                          (man) => (man['workItemId'] ?? man['id'])?.toString().trim().toLowerCase() == workItemId.trim().toLowerCase(),
                        );

                        final resolvedItemStatus = (itemWorkStatus ?? pmMatch?.workStatus.value ?? compMatch?.workStatus.value ?? manualMatch?['workStatus'] ?? manualMatch?['status'])?.toString().trim() ?? '';
                        final cleanItemStatus = resolvedItemStatus.toLowerCase().replaceAll(' ', '').replaceAll('_', '');
                        final bool isItemPending = cleanItemStatus.isEmpty || cleanItemStatus == 'pending' || cleanItemStatus == '—' || cleanItemStatus == '-';

                        final mStatus = (m['statusCode'] ?? (m['status'] is Map ? m['status']['codeValue'] : m['status']))?.toString().trim().toLowerCase().replaceAll(' ', '').replaceAll('_', '') ?? '';
                        final bool isMechPending = mStatus.isEmpty || mStatus == 'pending' || mStatus == '—' || mStatus == '-';
                        final bool canDelete = isItemPending && isMechPending;

                        String initials = '—';
                        final name = m['name']?.toString() ?? '';
                        final parts = name.trim().split(' ');
                        if (parts.length >= 2) {
                          initials = (parts[0][0] + parts[1][0]).toUpperCase();
                        } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
                          initials = parts[0][0].toUpperCase();
                        }

                        final typeVal =
                            (m['mechanicType'] != null &&
                                m['mechanicType'].toString().isNotEmpty)
                            ? m['mechanicType'].toString().toUpperCase()
                            : 'OWN';

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: const Color(0xFFE8EEFB),
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4A68D6),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: typeVal == 'OWN'
                                            ? const Color(0xFFE8F2FF)
                                            : const Color(0xFFECEFF6),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        typeVal,
                                        style: TextStyle(
                                          color: typeVal == 'OWN'
                                              ? const Color(0xFF1B6BD5)
                                              : Colors.grey.shade600,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (m['skillLevel'] != null && m['skillLevel'].toString().isNotEmpty) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8F8F0),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          m['skillLevel'].toString(),
                                          style: const TextStyle(
                                            color: Color(0xFF16A34A),
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              if (canDelete)
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    controller.removeMechanicFromItem(
                                      m['mechanicId'],
                                      workGroupId,
                                      workItemId,
                                    );
                                  },
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  }),
                ),

                const Divider(height: 1, color: Color(0xFFF0F0F0)),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Confirm',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.check_circle_outline, size: 14),
                            ],
                          ),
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

  void _showEditRemarksDialog(BuildContext context, ComplaintItem c) {
    final controllerText = TextEditingController(
      text: c.remarksController.text,
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Edit Remarks',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: CustomTextField(
            label: 'Remarks',
            hintText: 'Enter Remarks',
            controller: controllerText,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                c.remarksController.text = controllerText.text;
                controller.complaints.refresh();
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showRecordAudioDialog(BuildContext context, PMChecklistItem pm) {
    controller.currentRecordPath.value = pm.localAudioPath.value;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Record Voice Note',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        if (controller.isRecording.value) {
                          controller.stopRecording();
                        }
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Obx(() => CustomAudioRecorderField(
                  isRecording: controller.isRecording.value,
                  audioPath: controller.currentRecordPath.value,
                  onStartRecording: () => controller.startRecording(),
                  onStopRecording: () => controller.stopRecording(),
                  onDeleteAudio: () => controller.currentRecordPath.value = '',
                  currentlyPlayingPath: controller.currentlyPlayingPath.value,
                  audioPlayerState: controller.audioPlayerState.value,
                  audioDuration: controller.audioDuration.value,
                  audioPosition: controller.audioPosition.value,
                  onPlayAudio: (path) => controller.playAudio(path),
                  onSeekAudio: (newPos) => controller.seekAudio(newPos),
                )),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (controller.isRecording.value) {
                          controller.stopRecording();
                        }
                        Navigator.pop(context);
                      },
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                      ),
                      onPressed: () {
                        final path = controller.currentRecordPath.value;
                        pm.localAudioPath.value = path;
                        
                        if (path.isNotEmpty) {
                          final file = io.File(path);
                          final size = file.existsSync() ? file.lengthSync() : 0;
                          final name = 'Audio_PM_${pm.workItemId}_${DateTime.now().millisecondsSinceEpoch}.wav';
                          
                          pm.attachments.assignAll([
                            {
                              'name': name,
                              'path': path,
                              'size': size,
                              'isUploaded': false,
                            }
                          ]);
                        } else {
                          pm.attachments.clear();
                        }
                        
                        Navigator.pop(context);
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteWorkItemDialog(
    BuildContext context, {
    required String itemName,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD97706),
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Delete Work Item',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to delete "$itemName"?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 18, color: Color(0xFFB45309)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'If any material is issued on this work item, please update it accordingly.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF92400E),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onConfirm();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRemovePmDialog(BuildContext context, PMChecklistItem pm) {
    final reasonCtrl = TextEditingController();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Remove Preventive Work Item',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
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

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                          children: [
                            const TextSpan(
                              text: 'Work Group: ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: pm.workGroupDesc),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                          children: [
                            const TextSpan(
                              text: 'Work Item: ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: pm.workItemName),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline, size: 18, color: Color(0xFFB45309)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'If any material is issued on this work item, please update it accordingly.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF92400E),
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Text(
                            'Reason',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Text(
                            ' *',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: reasonCtrl,
                        maxLines: 3,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter reason for removal',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 14,
                          ),
                          contentPadding: const EdgeInsets.all(16),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1.0,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: colorScheme.primary,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              foregroundColor: Colors.grey.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                            ),
                            onPressed: () async {
                              final text = reasonCtrl.text.trim();
                              if (text.isEmpty) {
                                showCommonDialog(
                                  title: 'Required Field',
                                  message: 'Please enter a reason for removal.',
                                  isError: true,
                                );
                                return;
                              }
                              pm.reason.value = text;
                              pm.isRemoved.value = true;

                              // 1. Remember original index & name for clean undo
                              final originalIndex = controller.pmChecklist.indexOf(pm);
                              final workItemName = pm.workItemName;

                              // 2. Close modal dialog so user sees the list
                              Navigator.pop(context);

                              // 3. Trigger smooth exit animation (fade + collapse)
                              _removingPmUniqueIds.add(pm.uniqueId);
                              await Future.delayed(const Duration(milliseconds: 280));

                              // 4. Update data lists
                              controller.pmChecklist.remove(pm);
                              controller.deletedPmChecklist.add(pm);
                              _removingPmUniqueIds.remove(pm.uniqueId);

                              // 5. Show confirmation undo bar
                              CommonUndoBar.show(
                                message: '$workItemName removed from schedule',
                                onUndo: () {
                                  // Restore to exact original state
                                  controller.deletedPmChecklist.remove(pm);
                                  pm.isRemoved.value = false;
                                  pm.reason.value = '';
                                  final insertPos = (originalIndex >= 0 && originalIndex <= controller.pmChecklist.length)
                                      ? originalIndex
                                      : controller.pmChecklist.length;
                                  controller.pmChecklist.insert(insertPos, pm);
                                },
                              );
                            },
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Submit',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.check, size: 14),
                              ],
                            ),
                          ),
                        ],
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

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 13,
          color:
              Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black87,
        ),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  Widget _buildWorkStatusBadge(String status) {
    final clean = status.trim();
    if (clean.isEmpty) return const SizedBox.shrink();

    Color bg = const Color(0xFFFEF3C7);
    Color fg = const Color(0xFFB45309);

    final lower = clean.toLowerCase();
    if (lower == 'pending') {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFB45309);
    } else if (lower == 'completed' || lower == 'done') {
      bg = const Color(0xFFD1FAE5);
      fg = const Color(0xFF047857);
    } else if (lower == 'in progress' || lower == 'in_progress' || lower == 'ongoing') {
      bg = const Color(0xFFDBEAFE);
      fg = const Color(0xFF1D4ED8);
    } else if (lower == 'cancelled' || lower == 'rejected') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFB91C1C);
    } else if (lower == '—' || lower == '-' || lower == 'none') {
      bg = const Color(0xFFF1F5F9);
      fg = const Color(0xFF64748B);
    } else {
      bg = const Color(0xFFF1F5F9);
      fg = const Color(0xFF475569);
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 1.5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        clean,
        style: TextStyle(
          color: fg,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        if (!controller.isEditMode) {
          await controller.fetchPmChecklistAndHistory();
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Tasks: ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Obx(() {
                        final pmItems = controller.pmChecklist
                            .where((pm) => pm.isPreventive && !pm.isDriverComplaint.value)
                            .toList();
                        final activeComplaints = controller.complaints.where((c) {
                          if (!c.moveToWorkList.value) return false;
                          if (controller.isComplaintInPreventive(c)) return false;
                          return true;
                        });
                        final total = pmItems.length + activeComplaints.length;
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
                    controller.clearManualForm();
                    _showAddManualTaskDialog(context, isEditing: false);
                  },
                  icon: const Icon(Icons.add, size: 12),
                  label: const Text(
                    'Add Manually',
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
            const SizedBox(height: 8),

            Obx(() {
              final pmItems = controller.pmChecklist
                  .where((pm) => pm.isPreventive && !pm.isDriverComplaint.value)
                  .toList();
              final activeItems = controller.complaints.where((c) {
                if (!c.moveToWorkList.value) return false;
                if (controller.isComplaintInPreventive(c)) return false;
                return true;
              }).toList();

              final movedComplaints = activeItems.where((c) => c.complaintController.text != 'Manually Added').toList();
              final manualTasks = activeItems.where((c) => c.complaintController.text == 'Manually Added').toList();

              if (movedComplaints.isEmpty && pmItems.isEmpty && manualTasks.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32.0),
                  child: Center(child: Text('No work items in the work list.')),
                );
              }

              return ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  if (movedComplaints.isNotEmpty) ...[
                    _buildAccordionBanner(
                      title: 'Complaints Moved to Work List',
                      count: movedComplaints.length,
                      isExpanded: !controller.complaintsCollapsed.value,
                      iconColor: Colors.amber.shade800,
                      onTap: () => controller.complaintsCollapsed.toggle(),
                    ),
                    if (!controller.complaintsCollapsed.value) ...[
                      const SizedBox(height: 8),
                      ...List.generate(movedComplaints.length, (idx) {
                        final c = movedComplaints[idx];
                        final workGroupId = c.selectedWorkGroupId.value;
                        final workItemId = c.selectedWorkItemId.value;
                        final workItemLabel = c.selectedWorkItemLabel.value;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withOpacity(0.06),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Obx(
                                            () => Checkbox(
                                          value: c.isSelected.value,
                                          onChanged: (val) =>
                                          c.isSelected.value = val ?? false,
                                          activeColor: colorScheme.primary,
                                          fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                            if (states.contains(WidgetState.selected)) {
                                              return colorScheme.primary;
                                            }
                                            return Colors.white;
                                          }),
                                          side: BorderSide(
                                            color: Colors.grey.shade400,
                                            width: 1.5,
                                          ),
                                          materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            workItemLabel.isNotEmpty
                                                ? workItemLabel
                                                : 'Manual Task',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Color(0xFF1E3A8A),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  'Group: ${c.selectedWorkGroupLabel.value}',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.grey.shade600,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 1.5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE0E7FF),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Optional',
                                                  style: TextStyle(
                                                    color: Color(0xFF3730A3),
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Obx(() => _buildWorkStatusBadge(c.workStatus.value)),
                                            ],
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
                                            controller.startEditingManualItem(c);
                                            _showAddManualTaskDialog(context, isEditing: true);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE2E8F0),
                                              borderRadius: BorderRadius.circular(6),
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
                                          onTap: () {
                                            final itemName = workItemLabel.isNotEmpty
                                                ? workItemLabel
                                                : (c.selectedWorkGroupLabel.value.isNotEmpty
                                                    ? c.selectedWorkGroupLabel.value
                                                    : 'this task');
                                            _showDeleteWorkItemDialog(
                                              context,
                                              itemName: itemName,
                                              onConfirm: () {
                                                final originalIndex = controller.complaints.indexOf(c);
                                                final isNew = c.id == null;
                                                if (isNew) {
                                                  controller.complaints.remove(c);
                                                } else {
                                                  c.moveToWorkList.value = false;
                                                }

                                                CommonUndoBar.show(
                                                  message: '$itemName removed from work list',
                                                  onUndo: () {
                                                    if (isNew) {
                                                      final insertPos = (originalIndex >= 0 && originalIndex <= controller.complaints.length)
                                                          ? originalIndex
                                                          : controller.complaints.length;
                                                      controller.complaints.insert(insertPos, c);
                                                    } else {
                                                      c.moveToWorkList.value = true;
                                                    }
                                                  },
                                                );
                                              },
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEE2E2),
                                              borderRadius: BorderRadius.circular(6),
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

                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: ExpandableRemarksText(
                                  prefix: 'Remarks: ',
                                  text: c.remarksController.text.isNotEmpty
                                      ? c.remarksController.text
                                      : '—',
                                ),
                              ),

                              Obx(() {
                                final audioPath = c.localAudioPath.value;
                                if (audioPath.isNotEmpty) {
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 10, right: 10, bottom: 4),
                                    child: CapsuleAudioPlayer(
                                      controller: controller,
                                      path: audioPath,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }),

                              if (workGroupId.isNotEmpty && workItemId.isNotEmpty)
                                _buildStep4MechanicsRow(
                                  context,
                                  workGroupId,
                                  workItemId,
                                  workItemLabel,
                                  workGroupLabel: c.selectedWorkGroupLabel.value,
                                  itemWorkStatus: c.workStatus.value,
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 8),
                  ],

                  if (pmItems.isNotEmpty) ...[
                    _buildAccordionBanner(
                      title: 'Preventive Maintenance Schedule',
                      count: pmItems.length,
                      isExpanded: !controller.pmScheduleCollapsed.value,
                      iconColor: colorScheme.primary,
                      onTap: () => controller.pmScheduleCollapsed.toggle(),
                    ),
                    if (!controller.pmScheduleCollapsed.value) ...[
                      const SizedBox(height: 8),
                      ...List.generate(pmItems.length, (idx) {
                        final pm = pmItems[idx];
                        final workGroupId = pm.workGroupId;
                        final workItemId = pm.workItemId;
                        final workItemLabel = pm.workItemName;
                        final isOverdue =
                            (pm.overdueKm != null && pm.overdueKm != '—') ||
                                (pm.overdueDays != null && pm.overdueDays != '—');

                        final headerBgColor = pm.isMandatory
                            ? Colors.red.withOpacity(0.05)
                            : colorScheme.primary.withOpacity(0.06);

                        final titleTextColor = pm.isMandatory
                            ? const Color(0xFF991B1B)
                            : const Color(0xFF1E3A8A);

                        return Obx(() {
                          final isRemoving = _removingPmUniqueIds.contains(pm.uniqueId);

                          return AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeInOutCubic,
                            alignment: Alignment.topCenter,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                              opacity: isRemoving ? 0.0 : 1.0,
                              child: isRemoving
                                  ? const SizedBox(width: double.infinity, height: 0)
                                  : Container(
                                      margin: const EdgeInsets.only(bottom: 12),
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: headerBgColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Obx(
                                            () => Checkbox(
                                          value: pm.isSelected.value,
                                          activeColor: colorScheme.primary,
                                          fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                            if (states.contains(WidgetState.selected)) {
                                              return colorScheme.primary;
                                            }
                                            return Colors.white;
                                          }),
                                          side: BorderSide(
                                            color: Colors.grey.shade400,
                                            width: 1.5,
                                          ),
                                          materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                          onChanged: (val) {
                                            if (pm.isMandatory) {
                                              showCommonDialog(
                                                title: 'Mandatory Task',
                                                message:
                                                'This PM task is mandatory and cannot be deselected.',
                                                isError: true,
                                              );
                                              return;
                                            }
                                            pm.isSelected.value = val ?? false;
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            pm.workItemName,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: titleTextColor,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  'Group: ${pm.workGroupDesc}',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.grey.shade600,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Obx(() => _buildWorkStatusBadge(pm.workStatus.value)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () {
                                        _showRemovePmDialog(context, pm);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEE2E2),
                                          borderRadius: BorderRadius.circular(6),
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
                              ),

                              Padding(
                                padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    if (isOverdue) ...[
                                      if (pm.overdueKm != null && pm.overdueKm != '—') ...[
                                        const Text(
                                          'Overdue KM: ',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        Text(
                                          '${pm.overdueKm}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                      ],
                                      if (pm.overdueDays != null && pm.overdueDays != '—') ...[
                                        const Text(
                                          'Overdue Days: ',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        Text(
                                          '${pm.overdueDays}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ],
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: pm.isMandatory
                                            ? const Color(0xFFFEE2E2)
                                            : const Color(0xFFE0E7FF),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        pm.isMandatory ? 'MANDATORY' : 'Optional',
                                        style: TextStyle(
                                          color: pm.isMandatory
                                              ? const Color(0xFF991B1B)
                                              : const Color(0xFF3730A3),
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (pm.isPreventive) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD1FAE5),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'PREVENTIVE',
                                          style: TextStyle(
                                            color: Color(0xFF065F46),
                                            fontSize: 8,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              _buildPmRemarksBlock(context, pm),

                              Obx(() {
                                final isCurrentPmActive = controller.activePmRecordId.value == pm.uniqueId;
                                return Padding(
                                  padding: const EdgeInsets.only(left: 10, right: 10, bottom: 8),
                                  child: CustomAudioRecorderField(
                                    isRecording: isCurrentPmActive && controller.isRecording.value,
                                    audioPath: pm.localAudioPath.value,
                                    onStartRecording: () async {
                                      controller.activePmRecordId.value = pm.uniqueId;
                                      controller.currentRecordPath.value = '';
                                      await controller.startRecording();
                                    },
                                    onStopRecording: () async {
                                      await controller.stopRecording();
                                      final path = controller.currentRecordPath.value;
                                      if (path.isNotEmpty) {
                                        pm.localAudioPath.value = path;
                                        final file = io.File(path);
                                        final size = file.existsSync() ? file.lengthSync() : 0;
                                        final name = 'Audio_PM_${pm.workItemId}_${DateTime.now().millisecondsSinceEpoch}.wav';
                                        
                                        pm.attachments.assignAll([
                                          {
                                            'name': name,
                                            'path': path,
                                            'size': size,
                                            'isUploaded': false,
                                          }
                                        ]);
                                      }
                                      controller.activePmRecordId.value = '';
                                    },
                                    onDeleteAudio: () {
                                      pm.localAudioPath.value = '';
                                      pm.attachments.clear();
                                      if (isCurrentPmActive) {
                                        controller.currentRecordPath.value = '';
                                      }
                                    },
                                    currentlyPlayingPath: controller.currentlyPlayingPath.value,
                                    audioPlayerState: controller.audioPlayerState.value,
                                    audioDuration: controller.audioDuration.value,
                                    audioPosition: controller.audioPosition.value,
                                    onPlayAudio: (path) => controller.playAudio(path),
                                    onSeekAudio: (newPos) => controller.seekAudio(newPos),
                                  ),
                                );
                              }),

                              if (workGroupId.isNotEmpty && workItemId.isNotEmpty)
                                _buildStep4MechanicsRow(
                                  context,
                                  workGroupId,
                                  workItemId,
                                  workItemLabel,
                                  workGroupLabel: pm.workGroupDesc,
                                  itemWorkStatus: pm.workStatus.value,
                                ),
                            ],
                          ),
                        ),
                            ),
                          );
                        });
                      }),
                    ],
                    const SizedBox(height: 8),
                  ],

                  if (manualTasks.isNotEmpty) ...[
                    _buildAccordionBanner(
                      title: 'Manually Added Tasks',
                      count: manualTasks.length,
                      isExpanded: !controller.manualTasksCollapsed.value,
                      iconColor: Colors.teal.shade700,
                      onTap: () => controller.manualTasksCollapsed.toggle(),
                    ),
                    if (!controller.manualTasksCollapsed.value) ...[
                      const SizedBox(height: 8),
                      ...List.generate(manualTasks.length, (idx) {
                        final c = manualTasks[idx];
                        final workGroupId = c.selectedWorkGroupId.value;
                        final workItemId = c.selectedWorkItemId.value;
                        final workItemLabel = c.selectedWorkItemLabel.value;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withOpacity(0.06),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Obx(
                                            () => Checkbox(
                                          value: c.isSelected.value,
                                          onChanged: (val) =>
                                          c.isSelected.value = val ?? false,
                                          activeColor: colorScheme.primary,
                                          materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            workItemLabel.isNotEmpty
                                                ? workItemLabel
                                                : 'Manual Task',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Color(0xFF1E3A8A),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  'Group: ${c.selectedWorkGroupLabel.value}',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.grey.shade600,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 1.5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE0E7FF),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Optional',
                                                  style: TextStyle(
                                                    color: Color(0xFF3730A3),
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Obx(() => _buildWorkStatusBadge(c.workStatus.value)),
                                            ],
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
                                            controller.startEditingManualItem(c);
                                            _showAddManualTaskDialog(context, isEditing: true);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE2E8F0),
                                              borderRadius: BorderRadius.circular(6),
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
                                          onTap: () {
                                             final itemName = workItemLabel.isNotEmpty
                                                ? workItemLabel
                                                : (c.selectedWorkGroupLabel.value.isNotEmpty
                                                    ? c.selectedWorkGroupLabel.value
                                                    : 'this task');
                                            _showDeleteWorkItemDialog(
                                              context,
                                              itemName: itemName,
                                              onConfirm: () {
                                                final originalIndex = controller.complaints.indexOf(c);
                                                final isNew = c.id == null;
                                                if (isNew) {
                                                  controller.complaints.remove(c);
                                                } else {
                                                  c.moveToWorkList.value = false;
                                                }

                                                CommonUndoBar.show(
                                                  message: '$itemName removed from work list',
                                                  onUndo: () {
                                                    if (isNew) {
                                                      final insertPos = (originalIndex >= 0 && originalIndex <= controller.complaints.length)
                                                          ? originalIndex
                                                          : controller.complaints.length;
                                                      controller.complaints.insert(insertPos, c);
                                                    } else {
                                                      c.moveToWorkList.value = true;
                                                    }
                                                  },
                                                );
                                              },
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEE2E2),
                                              borderRadius: BorderRadius.circular(6),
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

                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: ExpandableRemarksText(
                                  prefix: 'Remarks: ',
                                  text: c.remarksController.text.isNotEmpty
                                      ? c.remarksController.text
                                      : '—',
                                ),
                              ),

                              Obx(() {
                                final audioPath = c.localAudioPath.value;
                                if (audioPath.isNotEmpty) {
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 10, right: 10, bottom: 4),
                                    child: CapsuleAudioPlayer(
                                      controller: controller,
                                      path: audioPath,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }),

                              if (workGroupId.isNotEmpty && workItemId.isNotEmpty)
                                _buildStep4MechanicsRow(
                                  context,
                                  workGroupId,
                                  workItemId,
                                  workItemLabel,
                                  workGroupLabel: c.selectedWorkGroupLabel.value,
                                  itemWorkStatus: c.workStatus.value,
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

}
