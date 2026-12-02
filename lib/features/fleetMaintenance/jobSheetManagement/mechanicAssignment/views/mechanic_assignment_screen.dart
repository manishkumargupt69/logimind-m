import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/buttons/custom_icon_buttons.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/common_search_bar.dart';
import 'package:transportation/core/widgets/lists/common_paged_list_view.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/core/widgets/sheets/common_filter_sort_sheet.dart';
import '../controllers/mechanic_assignment_controller.dart';
import '../models/mechanic_assignment_model.dart';
import 'widgets/fab_reassign_dialog.dart';
import 'widgets/mechanic_assignment_dialog.dart';
import 'widgets/reassign_mechanic_dialog.dart';
import 'widgets/sliding_mode_toggle.dart';

class MechanicAssignmentScreen extends GetView<MechanicAssignmentController> {
  const MechanicAssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Work Assignment',
        subtitle: 'Total ${controller.totalRecords.value} records',
        showSearch: controller.isSelectionMade,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search Vehicle or Job Sheet...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.onSearch(val);
          },
          onClear: () {
            controller.clearSearch();
          },
        ),
        showFilterSort: controller.isSelectionMade,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: controller.isSelectionMade,
        onRefresh: controller.refreshList,
        bottomNavigationBar: _buildBottomActionBar(context),
        body: Column(
          children: [
            _buildModeToggle(context),
            _buildWorkItemSelector(context),
            _buildSelectionHeader(context),
            Expanded(
              child: CommonPagedListView<JobSheetWorkItem>(
                controller: controller,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                emptyTitle: controller.selectedWorkItem.value == null
                    ? 'Please select a work item to continue'
                    : (controller.isReassignMode.value
                        ? 'No assigned mechanics found.'
                        : 'No Job Sheets found for this work item.'),
                emptyIcon: controller.selectedWorkItem.value == null
                    ? Icons.touch_app_outlined
                    : Icons.assignment_outlined,
                emptySubtitle: controller.selectedWorkItem.value == null
                    ? ''
                    : 'Try modifying your search or filters.',
                emptyAction: !controller.isSelectionMade ? const SizedBox.shrink() : null,
                itemBuilder: (context, item, index) {
                  return _buildJobSheetCard(context, item);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showFilterSortSheet(BuildContext context, MechanicAssignmentController controller) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Job Sheet Number',
          field: 'jobSheet.jobSheetNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vehicle Number',
          field: 'jobSheet.vehicleNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.text,
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Vehicle Number', value: 'jobSheet.vehicleNumber'),
        SortOption(label: 'Job Sheet Number', value: 'jobSheet.jobSheetNumber'),
        SortOption(label: 'Status', value: 'status.codeValue'),
        SortOption(label: 'Created Date', value: 'createdAt'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.applyFilterAndSort(
        filters: result.filters,
        sortField: result.sortBy,
        order: result.sortOrder,
      );
    }
  }

  Widget _buildModeToggle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Obx(() {
        final isReassign = controller.isReassignMode.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 200,
              child: SlidingModeToggle(
                isRightSelected: isReassign,
                leftLabel: "Assign",
                rightLabel: "Reassign",
                onToggle: (val) => controller.toggleMode(val),
              ),
            ),
            if (isReassign) ...[
              const SizedBox(width: 8),
              CustomFilledIconButton(
                onPressed: () {
                  if (controller.selectedWorkItem.value == null) {
                    showCommonDialog(
                      title: "Required",
                      message: "Please select a Work Item first.",
                      isError: true,
                    );
                  } else {
                    Get.dialog(const FabReassignDialog());
                  }
                },
                text: "+ Add Mechanic",
                borderRadius: 7,
                height: 38,
                backgroundColor: controller.selectedWorkItem.value == null
                    ? Colors.grey.shade700
                    : AppColors.primary,
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildWorkItemSelector(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: isDark ? AppColors.black : Colors.white,
      child: Obx(() {
        final isReassign = controller.isReassignMode.value;
        return LazyMockupSearchableDropdown<String>(
          key: ValueKey(isReassign),
          label: "Work Item",
          hint: "Select Work Item",
          value: controller.selectedWorkItem.value?.workItemId,
          endpoint: Endpoints.listJobSheetWorkItems(),
          payload: isReassign
              ? {
                  "sortBy": "nameCode",
                  "sortOrder": "asc",
                  "select": {"id": true, "nameCode": true, "itemName": true, "itemCode": true, "workSubGroupId": true},
                  "filters": {
                    "workSubGroupId": {"not": null}
                  },
                  "reAssign": true
                }
              : {
                  "sortBy": "nameCode",
                  "sortOrder": "desc",
                  "select": {},
                },
          autoSort: false,
          optionLabel: "workItem.itemName",
          optionValue: "workItemId",
          labelField: "workItem.itemName",
          onChanged: (val) {
            if (val == null) {
              controller.onWorkItemChanged(null);
            }
          },
          onOptionSelected: (data) {
            if (data != null) {
              controller.selectedWorkItem.value = WorkItemOption.fromJson(data);
              controller.onWorkItemChanged(controller.selectedWorkItem.value?.workItemId);
            }
          },
        );
      }),
    );
  }

  Widget _buildSelectionHeader(BuildContext context) {
    return Obx(() {
      if (controller.items.isEmpty) return const SizedBox.shrink();
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: isDark ? AppColors.grey800.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.05),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (!controller.isReassignMode.value)
              Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: controller.isAllSelected,
                      onChanged: (v) => controller.toggleSelectAll(),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text("Select All", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
                ],
              )
            else
              Text("Select Job Sheet", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
            Text("${controller.selectedJobSheetIds.length} Selected",
                style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    });
  }

  Widget _buildBottomActionBar(BuildContext context) {
    return Obx(() {
      if (controller.selectedJobSheetIds.isEmpty) return const SizedBox.shrink();
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return CommonFormActionBar(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          // Left Column: Selected Count & Instructions Info
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${controller.selectedJobSheetIds.length} Selected",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                controller.isReassignMode.value
                    ? "Select a job to reassign mechanic"
                    : "Select jobs to assign mechanic",
                style: TextStyle(
                  color: isDark ? const Color(0xFFCBD5E1) : Colors.black54,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          // Right Action Button
          CommonFormButton.primary(
            onPressed: () {
              if (controller.selectedJobSheetIds.isEmpty) return;
              final selectedId = controller.selectedJobSheetIds.first;
              final selectedItem = controller.items.firstWhereOrNull(
                (item) => item.id == selectedId,
              );
              if (selectedItem == null) {
                controller.selectedJobSheetIds.clear();
                return;
              }

              if (controller.isReassignMode.value) {
                Get.dialog(ReassignMechanicDialog(item: selectedItem));
              } else {
                controller.clearAssignment();
                Get.dialog(MechanicAssignmentDialog(item: selectedItem));
              }
            },
            icon: controller.isReassignMode.value ? Icons.published_with_changes : Icons.person_add_alt_1,
            label: controller.isReassignMode.value ? "Reassign" : "Assign Mechanic",
          ),
        ],
      );
    });
  }

  Widget _buildJobSheetCard(BuildContext context, JobSheetWorkItem item) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;
    final isReassign = controller.isReassignMode.value;

    return Obx(() {
      final isSelected = controller.selectedJobSheetIds.contains(item.id);
      return CommonCard(
        isSelected: isSelected,
        onTap: () => controller.toggleSelection(item),
        header: CommonCardHeader(
          title: item.vehicleNumber ?? '--',
          leading: Row(
            children: [
              Text(
                item.vehicleNumber ?? '--',
                style: TextStyle(
                  color: isDark ? Colors.white : primaryColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 18.0,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  item.jobSheetNumber ?? '--',
                  style: TextStyle(
                    color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            if (isReassign && item.status != null) ...[
              CommonCardBadge.status(item.status!),
              const SizedBox(width: 8),
            ],
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: isSelected,
                onChanged: (v) => controller.toggleSelection(item),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                activeColor: primaryColor,
              ),
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildRichInfoRow(Icons.build_circle_outlined, "Work Item: ", item.itemName ?? '—', isDark),
            const SizedBox(height: 10),
            if (isReassign) ...[
              _buildRichInfoRow(Icons.engineering_outlined, "Assigned Mechanic: ", item.assignedMechanicName ?? '—', isDark),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildRichInfoRow(Icons.play_arrow_outlined, "Start: ", _fmtDt(item.startDate), isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildRichInfoRow(Icons.pause_circle_outline, "Hold: ", _fmtDt(item.holdDate), isDark)),
                ],
              ),
            ] else ...[
              _buildRichInfoRow(Icons.category_outlined, "Work Sub Group: ", item.workSubGroupName ?? '—', isDark),
            ],
          ],
        ),
      );
    });
  }

  String _fmtDt(String? dt) {
    if (dt == null || dt.isEmpty || dt == 'null') return '—';
    try {
      DateTime parsed = DateTime.parse(dt);
      return DateFormat('dd MMM yy hh:mm a').format(parsed);
    } catch (_) {
      return dt;
    }
  }

  Widget _buildRichInfoRow(IconData icon, String label, String value, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 14, color: isDark ? Colors.grey.shade400 : Colors.black.withValues(alpha: 0.4)),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
