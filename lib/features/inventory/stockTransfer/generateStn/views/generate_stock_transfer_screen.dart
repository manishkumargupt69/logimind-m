import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/generate_stock_transfer_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'generate_stock_transfer_detail_sheet.dart';

class GenerateStockTransferScreen extends GetView<GenerateStockTransferController> {
  const GenerateStockTransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    controller.ensureListLoaded();
    final theme = Theme.of(context);

    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Generate STN',
        subtitle: 'Total ${controller.totalRecords.value} records',
        showSearch: true,
        isSearchActive: controller.isSearchVisible.value || controller.query.value.isNotEmpty,
        onSearchClosed: () {
          controller.isSearchVisible.value = false;
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by STN / Location / Store / Status...',
          initialValue: controller.query.value,
          onSearch: (val) => controller.onSearch(val),
          onClear: () => controller.clearSearch(),
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: FloatingActionButton(
          heroTag: 'stn_add_fab',
          onPressed: () => Get.toNamed(AppRoutes.stockTransferNew),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<StnItem>(
          controller: controller,
          emptyTitle: 'No stock transfers found',
          emptyIcon: Icons.swap_horiz_rounded,
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          emptyAction: isFilterSortActive
              ? OutlinedButton(
                  onPressed: () {
                    controller.activeFilters.clear();
                    controller.sortBy.value = 'createdAt';
                    controller.sortOrder.value = 'desc';
                    controller.query.value = '';
                    controller.refreshList();
                  },
                  child: const Text('Clear Filters'),
                )
              : null,
          itemBuilder: (context, item, index) {
            return _StnCard(item: item);
          },
        ),
      );
    });
  }

  void _showFilterSortSheet(
    BuildContext context,
      GenerateStockTransferController controller, {
    FilterSortTab initialTab = FilterSortTab.filter,
  }) async {
    final result = await CommonFilterSortSheet.show(
      context,
      initialTab: initialTab,
      columns: const [
        FilterColumn(
          label: 'STN No',
          field: 'stnNo',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Transfer Date',
          field: 'stockTransferDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'From Location',
          field: 'fromLocation.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'To Location',
          field: 'toLocation.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'From Store',
          field: 'fromStore.storeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'To Store',
          field: 'toStore.storeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Item Group',
          field: 'itemGroup.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['DRAFT', 'SUBMITTED', 'IN-TRANSIT', 'RECEIVED', 'CANCELLED'],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'STN No', value: 'stnNo'),
        SortOption(label: 'Transfer Date', value: 'stockTransferDate'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'From Location', value: 'fromLocation.nameCode'),
        SortOption(label: 'To Location', value: 'toLocation.nameCode'),
        SortOption(label: 'Status', value: 'status.codeValue'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.applyFiltersAndSort(
        filters: result.filters,
        sortBy: result.sortBy,
        sortOrder: result.sortOrder,
      );
    }
  }
}

class _StnCard extends StatelessWidget {
  final StnItem item;
  const _StnCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final stnNo = item.stnNo.isEmpty ? 'STN' : item.stnNo;
    final transferDate = formatStnDateShort(item.stockTransferDate);
    final dispatchDate = formatStnDateShort(item.dispatchDate);
    final receiveDate = formatStnDateShort(item.receiveDate);
    final isDraft = item.status.toLowerCase() == 'draft';

    return CommonCard(
      onTap: () => openStnDetailSheet(context, item),
      header: CommonCardHeader(
        title: stnNo,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    stnNo,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : theme.primaryColor,
                      fontSize: 18.0,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'LINE ITEMS: ${item.lines.length}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    item.itemGroup.isEmpty ? 'Stock Transfer' : item.itemGroup,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                      fontSize: 11.5,
                    ),
                  ),
                  if (item.status.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    CommonCardBadge.status(item.status),
                  ],
                ],
              ),
            ),
          ],
        ),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (val) {
              if (val == 'view') {
                openStnDetailSheet(context, item);
              } else if (val == 'edit') {
                Get.toNamed(
                  AppRoutes.stockTransferNew,
                  arguments: item.id,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'view',
                height: 38,
                child: Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                    SizedBox(width: 8),
                    Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (isDraft)
                const PopupMenuItem<String>(
                  value: 'edit',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                      SizedBox(width: 8),
                      Text('Edit Transfer', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FROM -> TO Location Box
          StnFromToRouteBox(
            fromLocation: item.fromLocation,
            fromStore: item.fromStore,
            toLocation: item.toLocation,
            toStore: item.toStore,
          ),
          const SizedBox(height: 12),

          // Schedule Stats Row
          CommonCardStatsRow(
            items: [
              CommonCardStatItem(
                label: 'TRANSFER DATE',
                value: transferDate,
              ),
              CommonCardStatItem(
                label: 'DISPATCH DATE',
                value: dispatchDate,
                alignment: CrossAxisAlignment.center,
              ),
              CommonCardStatItem(
                label: 'RECEIVE DATE',
                value: receiveDate,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
