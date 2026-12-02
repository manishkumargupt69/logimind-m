import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/view/dispatch_dispatch_detail_sheet.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/controller/dispatched_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';

class StnDispatchScreen extends GetView<DispatchedStnController> {
  const StnDispatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Dispatched STN',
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
        body: CommonPagedListView<StnItem>(
          controller: controller,
          emptyTitle: 'No dispatched stock transfers found',
          emptyIcon: Icons.inventory_2_rounded,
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
            return _DispatchCard(dataItem: item);
          },
        ),
      );
    });
  }

  void _showFilterSortSheet(
    BuildContext context,
    DispatchedStnController controller, {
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
          label: 'Dispatch Date',
          field: 'dispatchDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['IN-TRANSIT', 'RECEIVED', 'SUBMITTED', 'DRAFT'],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'STN No', value: 'stnNo'),
        SortOption(label: 'Transfer Date', value: 'stockTransferDate'),
        SortOption(label: 'Dispatch Date', value: 'dispatchDate'),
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

class _DispatchCard extends StatelessWidget {
  final StnItem dataItem;
  const _DispatchCard({required this.dataItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final stnNo = dataItem.stnNo.isEmpty ? 'STN' : dataItem.stnNo;
    final transferDate = formatStnDateShort(dataItem.stockTransferDate);
    final dispatchDate = formatStnDateShort(dataItem.dispatchDate);

    return CommonCard(
      onTap: () => openStnDispatchDetailSheet(context, dataItem.id),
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
                  'LINE ITEMS: ${dataItem.lines.length}',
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
                    dataItem.itemGroup.isEmpty ? 'Stock Transfer' : dataItem.itemGroup,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                      fontSize: 11.5,
                    ),
                  ),
                  if (dataItem.status.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    CommonCardBadge.status(dataItem.status),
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
                openStnDispatchDetailSheet(context, dataItem.id);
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
            fromLocation: dataItem.fromLocation,
            fromStore: dataItem.fromStore,
            toLocation: dataItem.toLocation,
            toStore: dataItem.toStore,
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
                label: 'CREATED BY',
                value: dataItem.createdBy.isEmpty ? '-' : dataItem.createdBy,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
