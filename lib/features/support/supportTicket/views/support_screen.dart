import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/support_controller.dart';
import 'create_ticket_screen.dart';
import '../widgets/ticket_card.dart';
import '../widgets/ticket_details_bottom_sheet.dart';
import '../widgets/update_status_bottom_sheet.dart';
import '../widgets/assign_user_bottom_sheet.dart';
import '../widgets/ticket_history_dialog.dart';
import '../widgets/ticket_chat_dialog.dart';

class SupportScreen extends GetView<SupportController> {
  const SupportScreen({super.key});

  Future<void> _openFilterSortSheet(BuildContext context) async {
    await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Ticket Number',
          field: 'ticketNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Type',
          field: 'type',
          type: ColumnDataType.dropdown,
          options: ['BUG', 'ENHANCEMENT', 'DATA_REQUEST', 'SUPPORT', 'OTHER'],
        ),
        FilterColumn(
          label: 'Priority',
          field: 'priority.codeValue',
          type: ColumnDataType.dropdown,
          options: ['CRITICAL', 'HIGH', 'MEDIUM', 'LOW'],
        ),
        FilterColumn(
          label: 'Severity',
          field: 'severity.codeValue',
          type: ColumnDataType.dropdown,
          options: ['SEV1', 'SEV2', 'SEV3', 'SEV4'],
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['DRAFT', 'SUBMITTED', 'ASSIGNED', 'RESOLVED', 'CLOSED', 'REJECTED'],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Ticket Number', value: 'ticketNumber'),
        SortOption(label: 'Department', value: 'department.nameCode'),
        SortOption(label: 'Application', value: 'application.applicationName'),
        SortOption(label: 'Priority', value: 'priority.codeValue'),
        SortOption(label: 'Severity', value: 'severity.codeValue'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Status', value: 'status.codeValue'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
      onApply: (result) {
        controller.applySorting(result.sortBy, result.sortOrder);
        controller.applyDynamicFilters(result.filters);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value != 'createdAt' || controller.sortOrder.value != 'desc';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final ticketsCount = controller.filteredTickets.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'support_title'.tr,
        subtitle: 'Total $ticketsCount tickets',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Ticket No. or Application...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _openFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.fetchTickets,
        floatingActionButton: GradientFloatingActionButton(
          label: 'create_ticket'.tr,
          onTap: () {
            controller.clearForm();
            Get.to(() => const CreateTicketScreen());
          },
        ),
        body: Column(
          children: [
            _buildStatusFilterRow(context),
            Expanded(
              child: Obx(() {
          if (controller.isListLoading.value) {
            return _buildShimmerLoading(context);
          }

          final displayTickets = controller.filteredTickets;
          if (displayTickets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.confirmation_number_outlined,
                    size: 64,
                    color: Colors.grey.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'no_tickets'.tr,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.fetchTickets,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              itemCount: displayTickets.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ticket = displayTickets[index];
                return TicketCard(
                  ticket: ticket,
                  showEditAction: true,
                  isReassignMode: false,
                  onEditPressed: () async {
                    final ticketId = ticket['id']?.toString();
                    if (ticketId != null) {
                      await controller.fetchTicketDetails(ticketId);
                      if (controller.currentTicketDetails != null) {
                        Get.to(() => const CreateTicketScreen());
                      }
                    }
                  },
                  onUpdatePressed: () {
                    final ticketId = ticket['id']?.toString();
                    final currentStatusId = ticket['status'] is Map
                        ? ticket['status']['id']?.toString()
                        : ticket['statusId']?.toString();
                    final deptId = ticket['department'] is Map
                        ? ticket['department']['id']?.toString()
                        : ticket['departmentId']?.toString();
                    if (ticketId != null && currentStatusId != null) {
                      UpdateStatusBottomSheet.show(
                        context,
                        ticketId,
                        currentStatusId,
                        controller,
                        departmentId: deptId,
                      );
                    }
                  },
                  onAssignPressed: () {
                    final ticketId = ticket['id']?.toString();
                    if (ticketId != null) {
                      final isAssigned = ticket['assignedToId'] != null ||
                          (ticket['assignedTo'] is Map &&
                              ticket['assignedTo']['nameCode'] != null &&
                              ticket['assignedTo']['nameCode'].toString().isNotEmpty);
                      final deptId = ticket['department'] is Map
                          ? ticket['department']['id']?.toString()
                          : ticket['departmentId']?.toString();
                      AssignUserBottomSheet.show(
                        context,
                        ticketId,
                        controller,
                        departmentId: deptId,
                        isReassign: isAssigned,
                      );
                    }
                  },
                  onViewDetailsPressed: () => TicketDetailsBottomSheet.show(context, ticket),
                  onHistoryPressed: () {
                    final ticketId = ticket['id']?.toString();
                    if (ticketId != null) {
                      TicketHistoryDialog.show(context, ticketId, controller);
                    }
                  },
                  onChatPressed: () {
                    final ticketId = ticket['id']?.toString();
                    if (ticketId != null) {
                      TicketChatDialog.show(context, ticketId, controller);
                    }
                  },
                );
              },
            ),
          );
        }),
      ),
    ],
  ),
      );
    });
  }

  Widget _buildStatusFilterRow(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).cardColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Obx(() {
          final current = controller.selectedStatusFilter.value;
          final counts = controller.statusCountMap;

          final allCount = counts['all'] ?? 0;
          final draftCount = counts[SupportController.statusDraftId] ?? 0;
          final assignedCount = counts[SupportController.statusAssignedId] ?? 0;
          final inProgressCount = counts[SupportController.statusInProgressId] ?? 0;

          return Row(
            children: [
              _buildFilterChip(
                label: allCount > 0 ? 'All ($allCount)' : 'All',
                isSelected: current.isEmpty,
                onTap: () => controller.selectStatusFilter(''),
                accentColor: const Color(0xFFEAB308),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                label: draftCount > 0 ? 'Draft ($draftCount)' : 'Draft',
                isSelected: current == SupportController.statusDraftId,
                onTap: () => controller.selectStatusFilter(SupportController.statusDraftId),
                accentColor: const Color(0xFF2563EB),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                label: assignedCount > 0 ? 'Assigned ($assignedCount)' : 'Assigned',
                isSelected: current == SupportController.statusAssignedId,
                onTap: () => controller.selectStatusFilter(SupportController.statusAssignedId),
                accentColor: const Color(0xFF2563EB),
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                label: inProgressCount > 0 ? 'InProgress ($inProgressCount)' : 'InProgress',
                isSelected: current == SupportController.statusInProgressId,
                onTap: () => controller.selectStatusFilter(SupportController.statusInProgressId),
                accentColor: const Color(0xFF2563EB),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required Color accentColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        itemCount: 5,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            height: 140,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          );
        },
      ),
    );
  }
}