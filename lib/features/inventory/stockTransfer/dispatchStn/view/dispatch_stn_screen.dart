import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_widgets.dart';

import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/controller/dispatch_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/view/dispatch_stn_detail_page.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/view/widgets/dispatch_dialog.dart';

class DispatchStnScreen extends GetView<DispatchStnController> {
  const DispatchStnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Dispatch STN',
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
          emptyTitle: 'No pending stock transfers found',
          emptyIcon: Icons.pending_actions_rounded,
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
            return _PendingCard(item: item);
          },
        ),
      );
    });
  }

  void _showFilterSortSheet(
    BuildContext context,
    DispatchStnController controller, {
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
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['SUBMITTED', 'DRAFT', 'IN-TRANSIT', 'RECEIVED'],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'STN No', value: 'stnNo'),
        SortOption(label: 'Transfer Date', value: 'stockTransferDate'),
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

class _PendingCard extends StatelessWidget {
  final StnItem item;
  const _PendingCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final stnNo = item.stnNo.isEmpty ? 'STN' : item.stnNo;
    final transferDate = formatStnDateShort(item.stockTransferDate);
    final isSubmitted = item.status.toLowerCase() == 'submitted';

    return CommonCard(
      onTap: () => openStnPendingDetailSheet(context, item.id),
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
                openStnPendingDetailSheet(context, item.id);
              } else if (val == 'dispatch') {
                DispatchDialog.show(context, item.id);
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
              if (isSubmitted)
                const PopupMenuItem<String>(
                  value: 'dispatch',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.local_shipping_outlined, size: 16, color: Color(0xFF2E7D32)),
                      SizedBox(width: 8),
                      Text('Dispatch', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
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
                label: 'CREATED BY',
                value: item.createdBy.isEmpty ? '-' : item.createdBy,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
