import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/support/supportTicket/controllers/support_controller.dart';
import 'package:transportation/features/support/supportTicket/views/create_ticket_screen.dart';
import 'package:transportation/features/support/supportTicket/widgets/assign_user_bottom_sheet.dart';
import 'package:transportation/features/support/supportTicket/widgets/ticket_card.dart';
import 'package:transportation/features/support/supportTicket/widgets/ticket_details_bottom_sheet.dart';
import 'package:transportation/features/support/supportTicket/widgets/update_status_bottom_sheet.dart';

class Ticketsassignedscreen extends StatefulWidget {
  const Ticketsassignedscreen({super.key});

  @override
  State<Ticketsassignedscreen> createState() => _TicketsassignedscreenState();
}

// Alias for standard Dart naming convention
typedef TicketsAssignedScreen = Ticketsassignedscreen;

class _TicketsassignedscreenState extends State<Ticketsassignedscreen> {
  late final SupportController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<SupportController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchAssignedTickets();
    });
  }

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
      initialFilters: controller.assignedActiveFilters,
      initialSortBy: controller.assignedSortBy.value,
      initialSortOrder: controller.assignedSortOrder.value,
      onApply: (result) {
        controller.applyAssignedSorting(result.sortBy, result.sortOrder);
        controller.applyAssignedDynamicFilters(result.filters);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.assignedSortBy.value != 'createdAt' ||
          controller.assignedSortOrder.value != 'desc';
      final hasActiveFilters = controller.assignedActiveFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final ticketsCount = controller.filteredAssignedTickets.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'my_actionable'.tr,
        subtitle: 'Total $ticketsCount assigned tickets',
        showSearch: true,
        isSearchActive: controller.assignedSearchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.assignedSearchQuery.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Ticket No. or Application...',
          initialValue: controller.assignedSearchQuery.value,
          onSearch: (val) {
            controller.assignedSearchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _openFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.fetchAssignedTickets,
        body: Obx(() {
          if (controller.isListLoading.value) {
            return _buildShimmerLoading(context);
          }

          final displayTickets = controller.filteredAssignedTickets;
          if (displayTickets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 64,
                    color: Colors.grey.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'no_assigned_tickets'.tr,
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
            onRefresh: controller.fetchAssignedTickets,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              itemCount: displayTickets.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ticket = displayTickets[index];

                return TicketCard(
                  ticket: ticket,
                  showEditAction: true,
                  isReassignMode: true,
                  onEditPressed: () async {
                    final tId = ticket['id']?.toString();
                    if (tId != null) {
                      await controller.fetchTicketDetails(tId);
                      if (controller.currentTicketDetails != null) {
                        Get.to(() => const CreateTicketScreen());
                      }
                    }
                  },
                  onUpdatePressed: () {
                    final tId = ticket['id']?.toString();
                    final statusId = ticket['status'] is Map
                        ? ticket['status']['id']?.toString()
                        : ticket['statusId']?.toString();
                    final dId = ticket['department'] is Map
                        ? ticket['department']['id']?.toString()
                        : ticket['departmentId']?.toString();
                    if (tId != null && statusId != null) {
                      UpdateStatusBottomSheet.show(
                        context,
                        tId,
                        statusId,
                        controller,
                        departmentId: dId,
                      );
                    }
                  },
                  onAssignPressed: () {
                    final tId = ticket['id']?.toString();
                    final dId = ticket['department'] is Map
                        ? ticket['department']['id']?.toString()
                        : ticket['departmentId']?.toString();
                    if (tId != null) {
                      AssignUserBottomSheet.show(
                        context,
                        tId,
                        controller,
                        departmentId: dId,
                        isReassign: true,
                      );
                    }
                  },
                  onViewDetailsPressed: () {
                    TicketDetailsBottomSheet.show(context, ticket);
                  },
                );
              },
            ),
          );
        }),
      );
    });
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