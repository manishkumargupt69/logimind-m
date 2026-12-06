import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import '../controllers/mechanic_work_transfer_controller.dart';
import '../models/mechanic_work_transfer_model.dart';
import 'widgets/mechanic_work_transfer_card.dart';

class MechanicWorkTransferScreen extends GetView<MechanicWorkTransferController> {
  const MechanicWorkTransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Obx(() {
      final source = controller.selectedSourceMechanic.value;
      final assignedCount = controller.allAssignedTasks.length;
      final transferCount = controller.transferList.length;

      return CommonModulePage(
        backgroundColor: isDark ? AppColors.black : const Color(0xFFF8FAFC),
        title: 'Mechanic Work Transfer',
        subtitle: source != null
            ? '$assignedCount Assigned • $transferCount in Transfer List'
            : 'Transfer assigned tasks between mechanics',
        showSearch: false,
        showRefresh: source != null,
        onRefresh: controller.fetchTasks,
        bottomNavigationBar: _buildBottomActionBar(context),
        body: Column(
          children: [
            // Top Selection Form Card
            _buildSelectionFormCard(context),

            // Below Form: Shown when a Source Mechanic is selected
            if (source == null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 54,
                        color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Select a Source Mechanic to begin',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose the mechanic whose work you want to transfer.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Search Input Field
              _buildSearchBar(context),

              // Horizontal Tabs with Underline Indicator & Select All (Matching Image 2)
              _buildTabsAndSelectAllBar(context),

              // Action Toolbar (Mark for Transfer / Transfer All / Clear)
              _buildActionToolbar(context),

              // Task List
              Expanded(
                child: _buildTaskList(context),
              ),
            ],
          ],
        ),
      );
    });
  }

  /// Top Selection Form matching browser fields:
  /// - Source Mechanic (Work to Transfer) *
  /// - Destination Mechanic (Transfer To)
  /// - Transfer Remarks
  Widget _buildSelectionFormCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B26) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFE2E8F0),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Source Mechanic Dropdown
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: LazyMockupSearchableDropdown<String>(
                  label: "SOURCE MECHANIC (WORK TO TRANSFER) *",
                  hint: "Select Mechanic whose work to transfer",
                  value: controller.selectedSourceMechanic.value?.id,
                  endpoint: Endpoints.searchMechanic(),
                  payload: const {
                    "sortOrder": "asc",
                    "sortBy": "name",
                    "limit": 50,
                    "filters": {"isActive": true},
                    "select": {"name": true, "id": true},
                    "page": 1,
                  },
                  optionLabel: "name",
                  optionValue: "id",
                  labelField: "name",
                  onChanged: (val) {
                    if (val == null) {
                      controller.onSourceMechanicSelected(null);
                    }
                  },
                  onOptionSelected: (data) {
                    if (data != null && data is Map) {
                      final item = MechanicMasterItem.fromJson(Map<String, dynamic>.from(data));
                      controller.onSourceMechanicSelected(item);
                    }
                  },
                ),
              ),
              if (controller.selectedSourceMechanic.value != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: IconButton(
                    onPressed: () => controller.onSourceMechanicSelected(null),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    tooltip: 'Clear Source Mechanic',
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(8),
                      backgroundColor: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFF1F5F9),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Destination Mechanic Dropdown
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: LazyMockupSearchableDropdown<String>(
                  label: "DESTINATION MECHANIC (TRANSFER TO)",
                  hint: "Select Mechanic to transfer to (Optional)",
                  value: controller.selectedDestinationMechanic.value?.id,
                  endpoint: Endpoints.searchMechanic(),
                  payload: const {
                    "sortOrder": "asc",
                    "sortBy": "name",
                    "limit": 50,
                    "filters": {"isActive": true},
                    "select": {"name": true, "id": true},
                    "page": 1,
                  },
                  optionLabel: "name",
                  optionValue: "id",
                  labelField: "name",
                  onChanged: (val) {
                    if (val == null) {
                      controller.onDestinationMechanicSelected(null);
                    }
                  },
                  onOptionSelected: (data) {
                    if (data != null && data is Map) {
                      final item = MechanicMasterItem.fromJson(Map<String, dynamic>.from(data));
                      controller.onDestinationMechanicSelected(item);
                    }
                  },
                ),
              ),
              if (controller.selectedDestinationMechanic.value != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: IconButton(
                    onPressed: () => controller.onDestinationMechanicSelected(null),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    tooltip: 'Clear Destination Mechanic',
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(8),
                      backgroundColor: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFF1F5F9),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Transfer Remarks
          Text(
            'Transfer Remarks',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.remarksController,
            maxLines: 2,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            decoration: InputDecoration(
              hintText: 'Enter remarks / reason for reassigning',
              hintStyle: TextStyle(
                fontSize: 12.5,
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: isDark ? const Color(0xFF1E2430) : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: theme.primaryColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Compact Search Bar
  Widget _buildSearchBar(BuildContext context) {
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2430) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              size: 18,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller.searchController,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Filter / Search tasks...',
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
            if (controller.searchQuery.value.isNotEmpty)
              GestureDetector(
                onTap: controller.searchController.clear,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Horizontal Underline Tab Bar with Select All on the right (matches Image 2 style)
  Widget _buildTabsAndSelectAllBar(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;

    final availableCount = controller.allAssignedTasks.length - controller.transferList.length;
    final transferCount = controller.transferList.length;
    final isAssignedTab = controller.currentTab.value == 0;
    final availableTasks = controller.filteredAssignedTasks;

    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          // Tab 1: Assigned Work
          _buildTabItem(
            title: 'Assigned Work ($availableCount)',
            isActive: isAssignedTab,
            onTap: () => controller.currentTab.value = 0,
            theme: theme,
          ),
          const SizedBox(width: 16),

          // Tab 2: Transfer List
          _buildTabItem(
            title: 'Transfer List ($transferCount)',
            isActive: !isAssignedTab,
            onTap: () => controller.currentTab.value = 1,
            theme: theme,
          ),

          const Spacer(),

          // Extreme Right: Select All + Checkbox (matching Image 2)
          if (isAssignedTab && availableTasks.isNotEmpty)
            GestureDetector(
              onTap: () => controller.toggleSelectAll(!controller.isAllSelected),
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Select All',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: controller.isAllSelected,
                      onChanged: (val) => controller.toggleSelectAll(val ?? false),
                      activeColor: primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: BorderSide(
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                        width: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Single Tab with Bottom Underline Indicator
  Widget _buildTabItem({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 10.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? theme.primaryColor : Colors.transparent,
              width: 2.2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            color: isActive ? theme.primaryColor : Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  /// Action Toolbar below the Tabs
  Widget _buildActionToolbar(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isAssignedTab = controller.currentTab.value == 0;
    final availableTasks = controller.filteredAssignedTasks;
    final selectedCount = controller.selectedTaskIds.length;
    final transferCount = controller.transferList.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          if (isAssignedTab) ...[
            if (selectedCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$selectedCount selected',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB45309),
                  ),
                ),
              )
            else
              Text(
                '${availableTasks.length} task(s) available',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            const Spacer(),
            // Mark for Transfer Button
            OutlinedButton.icon(
              onPressed: selectedCount > 0 ? controller.markForTransfer : null,
              icon: const Icon(Icons.playlist_add_rounded, size: 16),
              label: Text('Mark${selectedCount > 0 ? ' ($selectedCount)' : ''}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFD97706),
                side: BorderSide(
                  color: selectedCount > 0
                      ? const Color(0xFFD97706)
                      : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Transfer All Button
            ElevatedButton.icon(
              onPressed: availableTasks.isNotEmpty ? controller.transferAll : null,
              icon: const Icon(Icons.keyboard_double_arrow_right_rounded, size: 16),
              label: Text('Transfer All (${availableTasks.length})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                disabledBackgroundColor: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE2E8F0),
                disabledForegroundColor: isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF94A3B8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                visualDensity: VisualDensity.compact,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ] else ...[
            // Transfer List Tab Actions
            Text(
              '$transferCount task(s) in Transfer List',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const Spacer(),
            if (transferCount > 0)
              TextButton.icon(
                onPressed: controller.clearTransferList,
                icon: const Icon(Icons.delete_sweep_outlined, size: 16, color: Color(0xFFDC2626)),
                label: const Text(
                  'Clear List',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDC2626),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// Task list widget rendering cards
  Widget _buildTaskList(BuildContext context) {
    final isDark = context.isDarkMode;

    if (controller.isLoadingTasks.value) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final isAssignedTab = controller.currentTab.value == 0;
    final tasks = isAssignedTab
        ? controller.filteredAssignedTasks
        : controller.filteredTransferList;

    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isAssignedTab
                    ? Icons.assignment_turned_in_outlined
                    : Icons.playlist_remove_rounded,
                size: 48,
                color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
              ),
              const SizedBox(height: 12),
              Text(
                isAssignedTab
                    ? (controller.searchQuery.value.isNotEmpty
                        ? 'No tasks matching "${controller.searchQuery.value}"'
                        : 'No pending tasks assigned to this mechanic')
                    : 'No items in transfer list',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
              if (!isAssignedTab) ...[
                const SizedBox(height: 4),
                Text(
                  'Select tasks from Assigned Work and click "Mark" or "Transfer All".',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 2, bottom: 20),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final isSelected = controller.selectedTaskIds.contains(task.assignmentId);

        return MechanicWorkTransferCard(
          task: task,
          isSelected: isSelected,
          isTransferListMode: !isAssignedTab,
          onToggleSelect: () => controller.toggleTaskSelection(task.assignmentId),
          onRemove: () => controller.removeFromTransferList(task.assignmentId),
        );
      },
    );
  }

  /// Sticky Bottom Action Bar with summary and Transfer Work button
  Widget? _buildBottomActionBar(BuildContext context) {
    final transferCount = controller.transferList.length;
    if (transferCount == 0 && controller.selectedSourceMechanic.value == null) {
      return null;
    }

    final isDark = context.isDarkMode;
    final destMechanic = controller.selectedDestinationMechanic.value;
    final isSubmitting = controller.isSubmitting.value;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B26) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Transfer Status Summary Info Row
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  transferCount > 0
                      ? 'Transferring: $transferCount task(s) to ${destMechanic?.name ?? 'Select Destination Mechanic'}'
                      : 'Stage tasks into Transfer List to proceed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: destMechanic != null && transferCount > 0
                        ? const Color(0xFFD97706)
                        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Transfer Work Button
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: (transferCount > 0 && !isSubmitting)
                  ? () => controller.confirmAndTransferWork(context)
                  : null,
              icon: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.swap_horiz_rounded, size: 20),
              label: Text(
                isSubmitting
                    ? 'Transferring Tasks...'
                    : 'Transfer Work ($transferCount)',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                disabledBackgroundColor: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE2E8F0),
                disabledForegroundColor: isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF94A3B8),
                elevation: transferCount > 0 ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
