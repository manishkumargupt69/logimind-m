import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/inputs/common_search_bar.dart';
import 'package:transportation/core/widgets/lists/common_paged_list_view.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/core/widgets/sheets/common_filter_sort_sheet.dart';
import '../controllers/workflow_log_controller.dart';
import '../models/approval_model.dart';
import '../widgets/approval_card.dart';
import 'approval_detail_screen.dart';

class WorkflowLogScreen extends GetView<WorkflowLogController> {
  const WorkflowLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final totalRecords = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.items.length;

      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Workflow Log',
        subtitle: 'Total $totalRecords records',
        showBackButton: true,
        onBackPressed: () => Get.back(),
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () => controller.clearSearch(),
        searchBar: CommonSearchBar(
          hintText: 'Search by Document Name...',
          initialValue: controller.searchQuery.value,
          onSearch: (value) => controller.onSearch(value),
          onClear: () => controller.clearSearch(),
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: () async => controller.refreshList(),
        body: CommonPagedListView<ApprovalModel>(
          items: controller.items,
          isLoading: controller.isLoading.value,
          isLoadingMore: controller.isLoadingMore.value,
          hasMore: controller.hasMore,
          totalRecords: controller.totalRecords.value,
          errorMessage: controller.searchQuery.value.isNotEmpty ? '' : null,
          onRefresh: () async => controller.refreshList(),
          onLoadMore: controller.loadMore,
          emptyTitle: 'No workflow logs found',
          emptyIcon: Icons.history_outlined,
          emptySubtitle: isFilterSortActive
              ? 'Try modifying your search or click clear filters.'
              : 'Try modifying your search query or pull down to refresh.',
          emptyAction: isFilterSortActive
              ? OutlinedButton(
                  onPressed: () => controller.clearFilters(),
                  child: const Text('Clear Filters'),
                )
              : null,
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          itemBuilder: (context, approval, index) {
            return PendingApprovalCard(
              approval: approval,
              cardType: ApprovalCardType.history,
              showActions: false,
              showDecisionInfo: true,
              showAgeing: true,
              onTitleTap: () => _openDetails(approval),
              onViewDetails: () => _openDetails(approval),
            );
          },
        ),
      );
    });
  }

  void _openDetails(ApprovalModel approval) {
    Get.to(() => ApprovalDetailScreen(
      approval: approval,
      isHistory: true,
    ));
  }

  void _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Document Name',
          field: 'documentName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Document Type',
          field: 'documentType.codeValue',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Department',
          field: 'department.nameCode',
          type: ColumnDataType.text,
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Document Name', value: 'documentName'),
        SortOption(label: 'Amount', value: 'amount'),
        SortOption(label: 'Level', value: 'level'),
        SortOption(label: 'Created Date', value: 'createdAt'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.refreshList();
    }
  }
}
