import 'package:flutter/material.dart';

import '../../models/mechanic_work_transfer_model.dart';

class MechanicWorkTransferCard extends StatelessWidget {
  final MechanicTaskItem task;
  final bool isSelected;
  final bool isTransferListMode;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onRemove;

  const MechanicWorkTransferCard({
    super.key,
    required this.task,
    this.isSelected = false,
    this.isTransferListMode = false,
    this.onToggleSelect,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2430) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? primary
                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? primary.withValues(alpha: 0.12)
                  : (isDark
                      ? Colors.black.withValues(alpha: 0.25)
                      : const Color.fromRGBO(0, 0, 0, 0.04)),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: isTransferListMode ? null : onToggleSelect,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Checkbox + JS: JobSheetNumber + [Status] Badge  ---  BR: Branch Name
                  Row(
                    children: [
                      if (!isTransferListMode) ...[
                        GestureDetector(
                          onTap: onToggleSelect,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: isSelected
                                    ? primary
                                    : (isDark
                                        ? const Color(0xFF64748B)
                                        : const Color(0xFF94A3B8)),
                                width: 1.5,
                              ),
                              color: isSelected ? primary : Colors.transparent,
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      // JS: JobSheetNumber
                      Text(
                        'JS: ${task.jobSheetNumber}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Status Badge (like [Current Trip] in Image 2)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark
                              ? primary.withValues(alpha: 0.2)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: isDark
                                ? primary.withValues(alpha: 0.4)
                                : const Color(0xFFBFDBFE),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          task.assignmentStatus.isNotEmpty
                              ? task.assignmentStatus
                              : 'Pending',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Branch on right (like BR: BR2411260003 in Image 2)
                      if (task.branchName != null &&
                          task.branchName!.isNotEmpty) ...[
                        Text(
                          'BR: ${task.branchName!.toUpperCase()}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: primary,
                          ),
                        ),
                      ],
                      if (isTransferListMode && onRemove != null) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: onRemove,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF7F1D1D)
                                      .withValues(alpha: 0.3)
                                  : const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 2: Location / Route Row (Pin Icon, Vehicle Number -> Branch/Location)
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.vehicleNumber,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1E293B),
                        ),
                      ),
                      if (task.locationName != null &&
                          task.locationName!.isNotEmpty) ...[
                        Text(
                          '  →  ${task.locationName}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 3: Work Item Name & Sub-Group Pill / Badges
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          task.workItemName ?? 'Unnamed Work Item',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (task.workSubGroupName != null &&
                          task.workSubGroupName!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E3A8A)
                                    .withValues(alpha: 0.3)
                                : const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF3B82F6)
                                      .withValues(alpha: 0.3)
                                  : const Color(0xFFC7D2FE),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            task.workSubGroupName!,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFF93C5FD)
                                  : const Color(0xFF4338CA),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Row 4: Work Item Code & Assigned timestamp
                  Row(
                    children: [
                      if (task.workItemCode != null &&
                          task.workItemCode!.isNotEmpty) ...[
                        Text(
                          task.workItemCode!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        Text(
                          '  •  ',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? const Color(0xFF64748B)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                      if (task.assignedAt != null &&
                          task.assignedAt!.isNotEmpty) ...[
                        Text(
                          'Assigned: ${task.assignedAt!}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? const Color(0xFF64748B)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
