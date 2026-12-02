import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/on_hand_inventory_details_controllers.dart';
import '../model/on_hand_inventory_details_model.dart';
import 'on_hand_inventory_card.dart';

class OnHandInventoryScreen extends GetView<OnHandInventoryController> {
  const OnHandInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSearchOpen = controller.searchQuery.value.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'locationId';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'OnHand Inventory',
        subtitle: 'Total ${controller.totalRecords.value} records',
        showSearch: true,
        isSearchActive: isSearchOpen,
        onSearchClosed: () {
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Item Name...',
          initialValue: controller.searchQuery.value,
          onSearch: (value) {
            controller.onSearch(value);
          },
          onClear: () {
            controller.clearSearch();
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        body: CommonPagedListView<OnHandInventoryModel>(
          controller: controller,
          emptyTitle: 'No inventory records found',
          emptyIcon: Icons.inventory_outlined,
          emptySubtitle: 'Try modifying your search or click refresh.',
          emptyAction: isFilterSortActive
              ? OutlinedButton(
                  onPressed: () {
                    controller.activeFilters.clear();
                    controller.sortBy.value = 'locationId';
                    controller.sortOrder.value = 'desc';
                    controller.clearSearch();
                  },
                  child: const Text('Clear Filters'),
                )
              : null,
          itemBuilder: (context, item, index) {
            return OnHandInventoryCard(item: item);
          },
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Item Name',
          field: 'item.itemName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Store',
          field: 'store.storeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Stock Status',
          field: 'stockStatus.nameCode',
          type: ColumnDataType.text,
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Location', value: 'locationId'),
        SortOption(label: 'Stock Qty', value: 'stockQty'),
        SortOption(label: 'Created Date', value: 'createdAt'),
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
