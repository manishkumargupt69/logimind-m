import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';

class StepDeletedPmTasks extends GetView<JobSheetFormController> {
  const StepDeletedPmTasks({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 16),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Obx(() {
            final deletedItems = controller.deletedPmChecklist;

            if (deletedItems.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 48.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.checklist_rtl, size: 48, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'No deleted preventive tasks',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: deletedItems.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final pm = deletedItems[idx];
                final isOverdue = (pm.overdueKm != null && pm.overdueKm != '—') ||
                    (pm.overdueDays != null && pm.overdueDays != '—');

                final headerBgColor = pm.isMandatory
                    ? Colors.red.withOpacity(0.05)
                    : colorScheme.primary.withOpacity(0.06);

                final titleTextColor = pm.isMandatory
                    ? const Color(0xFF991B1B)
                    : const Color(0xFF1E3A8A);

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
                          color: headerBgColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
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
                                      Text(
                                        'Group: ${pm.workGroupDesc}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => _showRevertPmConfirmationDialog(context, pm, colorScheme),
                              child: Tooltip(
                                message: 'Move to Work List',
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 14,
                                  ),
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

                      Obx(() {
                        if (pm.reason.value.isEmpty) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodyMedium?.color ?? Colors.black87,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Reason for removal: ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(text: pm.reason.value),
                              ],
                            ),
                          ),
                        );
                      }),

                      Padding(
                        padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 6),
                        child: TextField(
                          controller: TextEditingController(text: pm.remarks.value),
                          onChanged: (val) => pm.remarks.value = val,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            hintText: 'Add technical remarks...',
                            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFFF9FAFB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: Colors.grey.shade200, width: 1.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: Colors.grey.shade200, width: 1.0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  void _showRevertPmConfirmationDialog(
    BuildContext context,
    PMChecklistItem pm,
    ColorScheme colorScheme,
  ) {
    final workItemName = pm.workItemName;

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
                  'Revert Preventive Task',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to revert "$workItemName" back to the Work List?',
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
                          'This task will be removed from Missed Preventives and restored to the active Work List (Step 4).',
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
                          _revertPmTask(pm);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text(
                          'Revert',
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

  void _revertPmTask(PMChecklistItem pm) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    final originalIndex = controller.deletedPmChecklist.indexOf(pm);
    final workItemName = pm.workItemName;
    final originalReason = pm.reason.value;

    // 1. Update data lists
    controller.deletedPmChecklist.remove(pm);
    pm.isRemoved.value = false;
    pm.reason.value = '';
    pm.isSelected.value = true;
    controller.pmChecklist.add(pm);
    controller.hasRevertedPmItem.value = true;

    // 2. Show confirmation undo bar
    CommonUndoBar.show(
      message: '$workItemName reverted to Work List',
      onUndo: () {
        // Restore to exact original state in Missed Preventives
        controller.pmChecklist.remove(pm);
        pm.isRemoved.value = true;
        pm.reason.value = originalReason;
        pm.isSelected.value = false;
        final insertPos = (originalIndex >= 0 && originalIndex <= controller.deletedPmChecklist.length)
            ? originalIndex
            : controller.deletedPmChecklist.length;
        controller.deletedPmChecklist.insert(insertPos, pm);
      },
    );
  }
}
