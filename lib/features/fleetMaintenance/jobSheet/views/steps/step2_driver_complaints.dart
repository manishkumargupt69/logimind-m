import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:http/http.dart' as http;
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'steps_shared_widgets.dart';

class Step2DriverComplaints extends GetView<JobSheetFormController> {
  const Step2DriverComplaints({super.key});

  void _showViewComplaintDialog(BuildContext context, ComplaintItem c) {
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
              maxHeight: MediaQuery.of(context).size.height * 0.7,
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
                      const Text(
                        'Complaint Details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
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
                        buildField('Item Sub Group', c.selectedWorkGroupLabel.value.isNotEmpty ? c.selectedWorkGroupLabel.value : 'General'),
                        const SizedBox(height: 12),
                        buildField('Work Item', c.selectedWorkItemLabel.value.isNotEmpty ? c.selectedWorkItemLabel.value : '—'),
                        const SizedBox(height: 12),
                        buildField('Date & Time', c.dateController.text.isNotEmpty ? c.dateController.text : '—'),
                        const SizedBox(height: 12),
                        buildField('Complaint', c.complaintController.text.isNotEmpty ? c.complaintController.text : '—'),
                        const SizedBox(height: 12),
                        buildField('Remarks', c.remarksController.text.isNotEmpty ? c.remarksController.text : '—'),
                        const SizedBox(height: 12),
                        buildField('Move To Work List', c.moveToWorkList.value ? 'Yes' : 'No'),
                        if (c.localAudioPath.value.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'AUDIO ATTACHMENT',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          CapsuleAudioPlayer(controller: controller, path: c.localAudioPath.value),
                        ],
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

  void _showDeleteComplaintConfirmationDialog(
    BuildContext context,
    int actualIdx,
    ComplaintItem c,
  ) {
    final workItemName = c.selectedWorkItemLabel.value.isNotEmpty
        ? c.selectedWorkItemLabel.value
        : (c.selectedWorkGroupLabel.value.isNotEmpty
            ? c.selectedWorkGroupLabel.value
            : 'this complaint');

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
                  'Delete Complaint',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to delete "$workItemName"?',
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
                          controller.removeComplaint(actualIdx);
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

  void _showComplaintFormDialog(BuildContext context, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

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
                // Premium Colored Header Bar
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
                            isEditing ? 'Edit Driver Complaint' : 'Add Driver Complaint',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final count = controller.complaints.where((c) => c.complaintController.text != 'Manually Added').length;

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
                          controller.clearComplaintForm();
                          Navigator.pop(context);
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
                // Dialog Body Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildComplaintFormContent(context),
                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left Side: Close Button
                            OutlinedButton(
                              onPressed: () {
                                controller.clearComplaintForm();
                                Navigator.pop(context);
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

                            // Right Side: Save & Save & Close Buttons
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Save Button
                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.formComplaintTextCtrl.text.trim().isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Complaint details are required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final wasEditing = isEditing;
                                    final success = await controller.addOrUpdateFormComplaint();
                                    if (success) {
                                      if (context.mounted && wasEditing) {
                                        Navigator.pop(context);
                                      }
                                      Get.snackbar(
                                        'Success',
                                        wasEditing
                                            ? 'Complaint updated successfully.'
                                            : 'Complaint added successfully.',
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

                                // Save & Close Button
                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.formComplaintTextCtrl.text.trim().isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Complaint details are required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final wasEditing = isEditing;
                                    final success = await controller.addOrUpdateFormComplaint();
                                    if (success) {
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                      Get.snackbar(
                                        'Success',
                                        wasEditing
                                            ? 'Complaint updated successfully.'
                                            : 'Complaint added successfully.',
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

  Widget _buildComplaintFormContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'Complaint',
              hintText: 'Enter complaint details...',
              controller: controller.formComplaintTextCtrl,
              maxLines: 3,
              isRequired: true,
            ),
          ],
        ),
        const SizedBox(height: 12),

        Obx(
              () => LazyMockupSearchableDropdown<String>(
            label: 'Item Sub Group',
            hint: 'Select Item Sub Group',
            value: controller.formSelectedWorkGroupId.value.isEmpty
                ? null
                : controller.formSelectedWorkGroupId.value,
            endpoint: Endpoints.searchItemSubGroup(),
            optionLabel: 'nameCode',
            optionValue: 'id',
            labelField: 'nameCode',
            autoSort: false,
            selectedOptionData:
            controller.formSelectedWorkGroupId.value.isEmpty
                ? null
                : {
              'id': controller.formSelectedWorkGroupId.value,
              'nameCode': controller.formSelectedWorkGroupLabel.value,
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
              'itemWorkSubGroup': {
                'codeValue':
                controller.formSelectedWorkGroupLabel.value,
              },
            },
            payload: const {
              "page": 0,
              "limit": 100,
              "sortBy":"itemWorkSubGroup.codeValue",
              "sortOrder":"asc",
              "select": {
                "id": true,
                "itemWorkGroupMasterId": true,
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
            onChanged: (val) {},
            onOptionSelected: (opt) {
              final mappingId = opt?['id']?.toString() ?? '';
              controller.formSelectedWorkGroupId.value = mappingId;
              controller.formSelectedWorkGroupLabel.value =
                  opt?['nameCode']?.toString() ??
                  opt?['itemSubGroupName']?.toString() ??
                      '';
              controller.formSelectedWorkItemId.value = '';
              controller.formSelectedWorkItemLabel.value = '';
              controller.formWorkItemsList.clear();
              if (mappingId.isNotEmpty) {
                controller.fetchWorkItemsForForm(mappingId);
              }
            },
          ),
        ),
        const SizedBox(height: 12),

        Obx(() {
          final hasGroup = controller.formSelectedWorkGroupId.value.isNotEmpty;
          if (!hasGroup) {
            return const SizedBox.shrink();
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LazyMockupMultiSearchableDropdown<String>(
                label: 'Work Item',
                hint: 'Select Work Item',
                values: controller.formSelectedWorkItemId.value.isEmpty
                    ? <String>[]
                    : controller.formSelectedWorkItemId.value.split(',').map((e) => e.trim()).toList(),
                endpoint: Endpoints.searchItem(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                selectedOptionsData: controller.formSelectedWorkItemId.value.isEmpty
                    ? <Map<String, dynamic>>[]
                    : List<Map<String, dynamic>>.from(
                  controller.formSelectedWorkItemId.value.split(',').asMap().entries.map((entry) {
                    final idx = entry.key;
                    final idVal = entry.value.trim();
                    final labels = controller.formSelectedWorkItemLabel.value.split(',');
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
                    "itemSubGroupId": controller.formSelectedWorkGroupId.value,
                    "goodsService": {
                      "codeValue": "Services",
                    },
                  },
                },
                /*
                  },
                  "filters": {
                    "itemSubGroupId": {
                      "equals": controller.formSelectedWorkGroupId.value,
                    },
                    "goodsService": {
                      "codeValue": {
                        "equals": "Services",
                      },
                    },
                  },
                },
                */
                onChanged: (List<String> values) {
                  controller.formSelectedWorkItemId.value = values.join(', ');
                },
                onOptionSelected: (List<dynamic> options) {
                  controller.formSelectedWorkItemLabel.value = options
                      .map((opt) => opt['nameCode']?.toString() ?? '')
                      .where((s) => s.isNotEmpty)
                      .join(', ');
                },
              ),
              const SizedBox(height: 12),
            ],
          );
        }),

        Obx(
              () => Row(
            children: [
              Checkbox(
                value: controller.formMoveToWorkList.value,
                onChanged: (val) =>
                controller.formMoveToWorkList.value = val ?? false,
                fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                  if (states.contains(WidgetState.selected)) {
                    return colorScheme.primary;
                  }
                  return Colors.white;
                }),
                side: BorderSide(
                  color: Colors.grey.shade400,
                  width: 1.5,
                ),
                shape: const CircleBorder(),
              ),
              const Text(
                'Move to Work List',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4A4A4A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ATTACHMENTS',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final isRecording = controller.isRecording.value;

                if (isRecording) {
                  return ActiveRecordingWidget(
                    onStop: () => controller.stopRecording(),
                    theme: theme,
                    colorScheme: colorScheme,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Action Buttons Row
                    // Action Buttons Row
                    Row(
                      children: [
                        // Mic Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: CircleAvatar(
                            backgroundColor: colorScheme.primary,
                            radius: 16,
                            child: const Icon(Icons.mic, color: Colors.white, size: 18),
                          ),
                          onPressed: () => controller.startRecording(),
                        ),
                        const SizedBox(width: 12),
                        // Camera Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: CircleAvatar(
                            backgroundColor: colorScheme.primary.withOpacity(0.8),
                            radius: 16,
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                          ),
                          onPressed: () => controller.pickComplaintFileFromCamera(context),
                        ),
                        const SizedBox(width: 12),
                        // Gallery Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: CircleAvatar(
                            backgroundColor: colorScheme.primary.withOpacity(0.8),
                            radius: 16,
                            child: const Icon(Icons.folder_open, color: Colors.white, size: 16),
                          ),
                          onPressed: () => controller.pickComplaintFileFromGallery(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(() {
                            final audioAttIdx = controller.formComplaintAttachments.indexWhere((att) {
                              final path = att['path']?.toString() ?? '';
                              final name = att['name']?.toString() ?? '';
                              final cleanPath = path.split('?').first.toLowerCase();
                              return cleanPath.endsWith('.wav') ||
                                  cleanPath.endsWith('.mp3') ||
                                  cleanPath.endsWith('.m4a') ||
                                  name.toLowerCase().contains('audio');
                            });

                            if (audioAttIdx != -1) {
                              final att = controller.formComplaintAttachments[audioAttIdx];
                              return ComplaintsAudioPlayer(
                                controller: controller,
                                path: att['path']?.toString() ?? '',
                                showDelete: true,
                                onDelete: () => controller.formComplaintAttachments.removeAt(audioAttIdx),
                              );
                            }

                            return const Text(
                              'Add Voice, Image or PDF',
                              style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w500),
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // List of Attachments (Non-Audio)
                    Obx(() {
                      final nonAudioAttachments = controller.formComplaintAttachments.where((att) {
                        final path = att['path']?.toString() ?? '';
                        final name = att['name']?.toString() ?? '';
                        final cleanPath = path.split('?').first.toLowerCase();
                        final isAudio = cleanPath.endsWith('.wav') ||
                            cleanPath.endsWith('.mp3') ||
                            cleanPath.endsWith('.m4a') ||
                            name.toLowerCase().contains('audio');
                        return !isAudio;
                      }).toList();

                      if (nonAudioAttachments.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: nonAudioAttachments.map((att) {
                          final attIdx = controller.formComplaintAttachments.indexOf(att);
                          if (attIdx == -1) return const SizedBox.shrink();

                          final path = att['path']?.toString() ?? '';
                          final name = att['name']?.toString() ?? '';
                          final cleanPath = path.split('?').first.toLowerCase();
                          final isPdf = cleanPath.endsWith('.pdf');
                          final isImage = cleanPath.endsWith('.png') ||
                              cleanPath.endsWith('.jpg') ||
                              cleanPath.endsWith('.jpeg') ||
                              cleanPath.endsWith('.gif') ||
                              cleanPath.endsWith('.webp') ||
                              (path.startsWith('http') && !isPdf);

                          if (isImage) {
                            return Stack(
                              children: [
                                GestureDetector(
                                  onTap: () => showImagePreviewDialog(context, path, name),
                                  child: Container(
                                    height: 80,
                                    width: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: path.startsWith('http')
                                        ? Image.network(
                                            path,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => const Center(
                                              child: Icon(Icons.broken_image, color: Colors.grey),
                                            ),
                                          )
                                        : Image.file(
                                            File(path),
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => const Center(
                                              child: Icon(Icons.broken_image, color: Colors.grey),
                                            ),
                                          ),
                                  ),
                                ),
                                // Cross button at the top-right of the image
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () {
                                      controller.formComplaintAttachments.removeAt(attIdx);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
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

                          // PDF / File attachment rendering (compact 80x80 square with top-right cross button)
                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (isPdf) {
                                    _showPdfPreview(context, path, name);
                                  }
                                },
                                child: Container(
                                  height: 80,
                                  width: 80,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1EEFA),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFDDD6FE)),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.description_rounded,
                                      color: Color(0xFF8B5CF6),
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),
                              // Cross button at the top-right of the file
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () {
                                    controller.formComplaintAttachments.removeAt(attIdx);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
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
                        }).toList(),
                      );
                    }),
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'Action / Remarks',
              hintText: 'Enter Remarks',
              controller: controller.formActionRemarksCtrl,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() {
                      final count = controller.complaints.where((c) => c.complaintController.text != 'Manually Added').length;
                      return Text(
                        'ADDED COMPLAINTS ($count)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade500,
                          letterSpacing: 0.5,
                        ),
                      );
                    }),
                    ElevatedButton.icon(
                      onPressed: () {
                        controller.clearComplaintForm();
                        _showComplaintFormDialog(context);
                      },
                      icon: const Icon(Icons.add, size: 14),
                      label: const Text(
                        'Add Complaint',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary.withOpacity(0.08),
                        foregroundColor: colorScheme.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: colorScheme.primary.withOpacity(0.2)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final activeComplaints = controller.complaints.where((c) => c.complaintController.text != 'Manually Added').toList();
                  if (activeComplaints.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('No complaints added yet.')),
                    );
                  }
                  return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeComplaints.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                      itemBuilder: (context, idx) {
                        final c = activeComplaints[idx];
                        final actualIdx = controller.complaints.indexOf(c);
                        return Container(
                          key: ValueKey(c.uniqueId),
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0E7FF),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '#${idx + 1}',
                                        style: const TextStyle(
                                          color: Color(0xFF3730A3),
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c.selectedWorkItemLabel.value.isNotEmpty
                                                ? c.selectedWorkItemLabel.value
                                                : (c.selectedWorkGroupLabel.value.isNotEmpty
                                                ? c.selectedWorkGroupLabel.value
                                                : 'General Complaint'),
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
                                              Text(
                                                'Group: ${c.selectedWorkGroupLabel.value.isNotEmpty ? c.selectedWorkGroupLabel.value : 'General'}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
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
                                          onTap: () => _showViewComplaintDialog(context, c),
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFDBEAFE),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Icon(
                                              Icons.visibility_outlined,
                                              color: Color(0xFF2563EB),
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            if (actualIdx != -1) {
                                              controller.startEditingComplaint(actualIdx);
                                              _showComplaintFormDialog(context, editIndex: actualIdx);
                                            }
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
                                            if (actualIdx != -1) {
                                              _showDeleteComplaintConfirmationDialog(context, actualIdx, c);
                                            }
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
                                padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
                                child: ExpandableRemarksText(
                                  prefix: 'Complaint: ',
                                  text: c.complaintController.text,
                                ),
                              ),
                              if (c.remarksController.text.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(left: 10, right: 10, top: 8),
                                  child: ExpandableRemarksText(
                                    prefix: 'Remarks: ',
                                    text: c.remarksController.text,
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Obx(() {
                                        if (c.attachments.isEmpty) {
                                          return const SizedBox.shrink();
                                        }
                                        final audios = c.attachments.where((att) {
                                          final path = att['path']?.toString() ?? '';
                                          final name = att['name']?.toString() ?? '';
                                          final cleanPath = path.split('?').first.toLowerCase();
                                          return cleanPath.endsWith('.wav') || cleanPath.endsWith('.mp3') || cleanPath.endsWith('.m4a') || name.toLowerCase().contains('audio');
                                        }).toList();

                                        final nonAudios = c.attachments.where((att) {
                                          final path = att['path']?.toString() ?? '';
                                          final name = att['name']?.toString() ?? '';
                                          final cleanPath = path.split('?').first.toLowerCase();
                                          final isAudio = cleanPath.endsWith('.wav') || cleanPath.endsWith('.mp3') || cleanPath.endsWith('.m4a') || name.toLowerCase().contains('audio');
                                          return !isAudio;
                                        }).toList();

                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Audio Players
                                            if (audios.isNotEmpty) ...[
                                              ...audios.map((att) {
                                                final path = att['path']?.toString() ?? '';
                                                return Padding(
                                                  padding: const EdgeInsets.only(bottom: 6.0),
                                                  child: ComplaintsAudioPlayer(
                                                    controller: controller,
                                                    path: path,
                                                  ),
                                                );
                                              }),
                                              const SizedBox(height: 4),
                                            ],

                                            // Non-Audio Attachments (Images & Documents side-by-side)
                                            if (nonAudios.isNotEmpty)
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                crossAxisAlignment: WrapCrossAlignment.start,
                                                children: nonAudios.map((att) {
                                                  final path = att['path']?.toString() ?? '';
                                                  final name = att['name']?.toString() ?? '';
                                                  final cleanPath = path.split('?').first.toLowerCase();
                                                  final isPdf = cleanPath.endsWith('.pdf');
                                                  final isImage = cleanPath.endsWith('.png') ||
                                                      cleanPath.endsWith('.jpg') ||
                                                      cleanPath.endsWith('.jpeg') ||
                                                      cleanPath.endsWith('.gif') ||
                                                      cleanPath.endsWith('.webp') ||
                                                      (path.startsWith('http') && !isPdf);

                                                  if (isImage) {
                                                    return InkWell(
                                                      onTap: () => showImagePreviewDialog(context, path, name),
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: Container(
                                                        height: 80,
                                                        width: 80,
                                                        decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(8),
                                                          border: Border.all(color: Colors.grey.shade300),
                                                        ),
                                                        clipBehavior: Clip.antiAlias,
                                                        child: path.startsWith('http')
                                                            ? Image.network(
                                                                path,
                                                                fit: BoxFit.cover,
                                                                errorBuilder: (context, error, stackTrace) => const Center(
                                                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                                                ),
                                                              )
                                                            : Image.file(
                                                                File(path),
                                                                fit: BoxFit.cover,
                                                                errorBuilder: (context, error, stackTrace) => const Center(
                                                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                                                ),
                                                              ),
                                                      ),
                                                    );
                                                  }

                                                  // PDF / File rendering (compact 80x80 square, no name)
                                                  return InkWell(
                                                    onTap: () {
                                                      if (isPdf) {
                                                        _showPdfPreview(context, path, name);
                                                      }
                                                    },
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Container(
                                                      height: 80,
                                                      width: 80,
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFF1EEFA),
                                                        borderRadius: BorderRadius.circular(8),
                                                        border: Border.all(color: const Color(0xFFDDD6FE)),
                                                      ),
                                                      child: const Center(
                                                        child: Icon(
                                                          Icons.description_rounded,
                                                          color: Color(0xFF8B5CF6),
                                                          size: 32,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                          ],
                                        );
                                      }),
                                    ),
                                    Obx(() {
                                      if (!c.moveToWorkList.value) {
                                        return const SizedBox.shrink();
                                      }
                                      final hasAttachment = c.attachments.isNotEmpty;
                                      return Container(
                                        margin: EdgeInsets.only(left: hasAttachment ? 12 : 0),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE0E7FF),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.done_all,
                                              size: 12,
                                              color: colorScheme.primary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'WORK LIST',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }



  void _showPdfPreview(BuildContext context, String path, String title) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final Uint8List pdfBytes;
      if (path.startsWith('http')) {
        final response = await http.get(Uri.parse(path));
        pdfBytes = response.bodyBytes;
      } else {
        pdfBytes = await File(path).readAsBytes();
      }
      if (context.mounted) {
        Navigator.pop(context); // Close loading indicator
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: title,
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading indicator
      }
      Get.snackbar(
        'Error',
        'Could not open PDF document: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }
}
