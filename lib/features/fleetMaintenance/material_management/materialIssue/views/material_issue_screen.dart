import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/material_issue_controller.dart';
import '../models/material_issue_model.dart';
import 'widgets/material_issue_card.dart';

class MaterialIssueScreen extends GetView<MaterialIssueController> {
  const MaterialIssueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Material Issue',
        subtitle: 'Total ${controller.totalRecords.value} records',
        showSearch: true,
        isSearchActive: controller.isSearchVisible.value || controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.isSearchVisible.value = false;
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by MR Number...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.onSearch(val);
          },
          onClear: () {
            controller.clearSearch();
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: true,
        onRefresh: controller.refreshList,
        body: Column(
          children: [
            // Category Tabs Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(
                  color: Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: Obx(() => Row(
                  children: controller.categories.map((category) {
                    final isSelected = controller.selectedCategory.value == category;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setCategory(category),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (Get.isDarkMode
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF475569)),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 11,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )),
              ),
            ),

            // Records List or Loading / Empty State
            Expanded(
              child: CommonPagedListView<MaterialIssueModel>(
                controller: controller,
                emptyTitle: 'No Records Found',
                emptySubtitle: 'Try modifying your search or click refresh.',
                emptyIcon: Icons.assignment_outlined,
                emptyAction: isFilterSortActive
                    ? OutlinedButton(
                  onPressed: () {
                    controller.activeFilters.clear();
                    controller.sortBy.value = 'createdAt';
                    controller.sortOrder.value = 'desc';
                    controller.searchQuery.value = '';
                    controller.refreshList();
                  },
                  child: const Text('Clear Filters'),
                )
                    : null,
                itemBuilder: (context, item, index) {
                  return MaterialIssueCard(
                    item: item,
                    showIssueButton: controller.selectedCategory.value == 'Issue',
                    showConsumeButton: controller.selectedCategory.value == 'Consume',
                    showReturnButton: controller.selectedCategory.value == 'Return',
                    showExtraQtys: controller.selectedCategory.value != 'Issue',
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showFilterSortSheet(
      BuildContext context,
      MaterialIssueController controller, {
        FilterSortTab initialTab = FilterSortTab.filter,
      }) async {
    final result = await CommonFilterSortSheet.show(
      context,
      initialTab: initialTab,
      columns: const [
        FilterColumn(
          label: 'MR Number',
          field: 'mrNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Request Type',
          field: 'requestType',
          type: ColumnDataType.dropdown,
          options: ['EMPLOYEE', 'VEHICLE', 'JOBSHEET', 'ORM'],
        ),
        FilterColumn(
          label: 'Item Name',
          field: 'materialRequestDetails.itemName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: [
            'Approved',
            'Partially Issued',
            'Issued',
            'Partially Consumed',
            'Partially Returned',
            'Consumed',
            'Returned',
            'Closed',
          ],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'MR Number', value: 'mrNumber'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Status', value: 'status.codeValue'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.applyDynamicFilters(result.filters);
      controller.applySorting(result.sortBy, result.sortOrder);
    }
  }
}
