import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/task_controller.dart';
import 'document_picker_bottom_sheet.dart';
import 'image_preview_dialog.dart';

class TaskActionDialog extends StatefulWidget {
  final String id;
  final String title;
  final bool showDateTime;
  final Future<String?> Function(String id, String? dateTime, String remarks) onSubmit;

  const TaskActionDialog({
    super.key,
    required this.id,
    required this.title,
    required this.showDateTime,
    required this.onSubmit,
  });

  static void show(
    BuildContext context, {
    required String id,
    required String title,
    required bool showDateTime,
    required Future<String?> Function(String id, String? dateTime, String remarks) onSubmit,
  }) {
    Get.dialog(
      TaskActionDialog(
        id: id,
        title: title,
        showDateTime: showDateTime,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<TaskActionDialog> createState() => _TaskActionDialogState();
}

class _TaskActionDialogState extends State<TaskActionDialog> {
  late final TextEditingController remarksCtrl;
  late final TextEditingController displayCtrl;
  late final Rxn<DateTime> dateValue;

  @override
  void initState() {
    super.initState();
    remarksCtrl = TextEditingController();
    dateValue = Rxn<DateTime>(DateTime.now());
    displayCtrl = TextEditingController(
      text: dateValue.value == null
          ? ""
          : DateFormat('dd-MMM-yyyy HH:mm').format(dateValue.value!),
    );
    final controller = Get.find<TaskController>();
    controller.selectedTaskFile.value = null;
  }

  @override
  void dispose() {
    remarksCtrl.dispose();
    displayCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TaskController>();
    final theme = Theme.of(context);

    return Obx(
      () => CommonFormDialog(
        title: widget.title,
        onClose: () => Get.back(),
        showCloseButton: true,
        closeButtonText: "Cancel",
        showSaveAndCloseButton: true,
        saveAndCloseButtonText: "Submit",
        isSavingAndClosing: controller.isActionLoading.value,
        onSaveAndClose: controller.isActionLoading.value
            ? null
            : () async {
                if (widget.showDateTime && dateValue.value == null) {
                  showCommonDialog(
                    title: "Validation Error",
                    message: "Date & Time is mandatory",
                    isError: true,
                  );
                  return;
                }
                if (remarksCtrl.text.trim().isEmpty) {
                  showCommonDialog(
                    title: "Validation Error",
                    message: "Remarks is mandatory",
                    isError: true,
                  );
                  return;
                }

                try {
                  String? formattedDt;
                  if (widget.showDateTime && dateValue.value != null) {
                    formattedDt = DateFormat('yyyy-MM-dd HH:mm:ss').format(dateValue.value!);
                  }

                  final successMsg = await widget.onSubmit(widget.id, formattedDt, remarksCtrl.text);
                  if (Get.isDialogOpen ?? false) Get.back();
                  if (successMsg != null) {
                    SnackbarHelper.clearAll();
                    SnackbarHelper.showSuccess(successMsg);
                  }
                } catch (e) {
                  if (Get.isDialogOpen ?? false) Get.back();
                  SnackbarHelper.clearAll();
                  SnackbarHelper.showError(e.toString());
                }
              },
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showDateTime) ...[
              Obx(() {
                displayCtrl.text = dateValue.value == null
                    ? ""
                    : DateFormat('dd-MMM-yyyy HH:mm').format(dateValue.value!);
                return CustomTextField(
                  controller: displayCtrl,
                  label: "Date & Time",
                  hintText: "Select Date & Time",
                  isRequired: true,
                  readOnly: true,
                  suffixIcon: const Icon(Icons.calendar_today, size: 20),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: dateValue.value ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (date != null && context.mounted) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(dateValue.value ?? DateTime.now()),
                      );
                      if (time != null) {
                        dateValue.value = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                      }
                    }
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
            CustomTextField(
              controller: remarksCtrl,
              label: "Remarks",
              hintText: "Enter remarks...",
              isRequired: true,
              maxLines: 1,
            ),
            const SizedBox(height: 16),
            const Text(
              "Upload Document",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final file = controller.selectedTaskFile.value;
              final hasFile = file != null;
              final isDark = theme.brightness == Brightness.dark;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (hasFile) {
                        ImagePreviewDialog.show(
                          context,
                          path: file['path'],
                          title: file['name'],
                        );
                      } else {
                        DocumentPickerBottomSheet.show(
                          context,
                          onCameraSelected: () => controller.pickTaskDocument(true),
                          onGallerySelected: () => controller.pickTaskDocument(false),
                        );
                      }
                    },
                    child: Container(
                      height: 72,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: hasFile
                            ? (isDark ? const Color(0xFF1B382B) : const Color(0xFFE8F5E9))
                            : (isDark ? const Color(0xFF221F3B) : const Color(0xFFF5F3FF)),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: hasFile
                              ? const Color(0xFF81C784)
                              : theme.primaryColor.withValues(alpha: 0.3),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (hasFile)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: io.File(file['path']).existsSync()
                                    ? Image.file(
                                        io.File(file['path']),
                                        width: 32,
                                        height: 32,
                                        fit: BoxFit.cover,
                                      )
                                    : Icon(
                                        Icons.description,
                                        size: 24,
                                        color: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
                                      ),
                              )
                            else
                              Icon(
                                Icons.add_circle_outline_outlined,
                                color: theme.primaryColor,
                                size: 24,
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hasFile ? 'File Selected' : 'Upload Files',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: hasFile
                                          ? (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
                                          : theme.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    hasFile
                                        ? file['name']
                                        : 'Click to select and upload document',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: hasFile
                                          ? (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
                                          : (isDark ? Colors.white70 : Colors.black54),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasFile)
                              GestureDetector(
                                onTap: () {
                                  controller.removeTaskDocument();
                                },
                                child: const Icon(Icons.close, size: 18, color: Colors.red),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
