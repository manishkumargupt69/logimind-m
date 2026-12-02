import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/tyre_scrap_retread_claim_controller.dart';
import '../models/tyre_order_models.dart';
import 'tyre_order_details_screen.dart';

class TyreScrapRetreadClaimScreen extends GetView<TyreScrapRetreadClaimController> {
  const TyreScrapRetreadClaimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isSelectedMode = controller.selectedOrderId.value.isNotEmpty;
      final selected = isSelectedMode
          ? controller.orders.firstWhereOrNull(
              (o) => o.id == controller.selectedOrderId.value,
            )
          : null;
      final statusUpper = (selected?.statusCodeValue ?? '').toUpperCase();
      final canDispatchSelected = selected != null &&
          !statusUpper.contains('DISPATCH') &&
          !statusUpper.contains('CLOSED');

      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty || controller.selectedOrderType.value.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.orders.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        leading: isSelectedMode
            ? IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                tooltip: 'Clear selection',
                onPressed: () => controller.selectedOrderId.value = '',
              )
            : null,
        title: isSelectedMode ? '1 Selected' : 'Tyre Orders',
        subtitle: isSelectedMode ? null : 'Total $count orders',
        customAppBarActions: isSelectedMode
            ? [
                if (selected != null)
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, color: Colors.white),
                    tooltip: 'View Details',
                    onPressed: () => _openDetails(selected),
                  ),
                if (selected != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    tooltip: 'Edit Order',
                    onPressed: () => _openEdit(selected),
                  ),
                if (canDispatchSelected)
                  IconButton(
                    icon: const Icon(Icons.near_me_outlined, color: Colors.white),
                    tooltip: 'Dispatch',
                    onPressed: () => controller.dispatchOrder(
                      context: context,
                      record: selected,
                    ),
                  ),
                const SizedBox(width: 8),
              ]
            : null,
        showSearch: !isSelectedMode,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.isSearchVisible.value = false;
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Bill No, Vendor, Location, Tyre...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: !isSelectedMode,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: !isSelectedMode,
        onRefresh: controller.refreshList,
        floatingActionButton: GradientFloatingActionButton(
          label: 'Create',
          onTap: () async {
            await Get.toNamed(AppRoutes.tyreScrapRetreadClaimForm);
            controller.fetch(reset: true);
          },
        ),
        body: Column(
          children: [

            // Quick Filter Chips (All, Claim, Remould, Scrap)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(() {
                  final current = controller.selectedOrderType.value;
                  return Row(
                    children: [
                      _buildFilterChip(
                        label: 'All',
                        isSelected: current.isEmpty,
                        onTap: () => controller.selectedOrderType.value = '',
                        theme: theme,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'Claim',
                        isSelected: current.toLowerCase() == 'claim',
                        onTap: () => controller.setOrderTypeFilter('Claim'),
                        theme: theme,
                        accentColor: const Color(0xFF0284C7),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'Remould',
                        isSelected: current.toLowerCase() == 'remould',
                        onTap: () => controller.setOrderTypeFilter('Remould'),
                        theme: theme,
                        accentColor: const Color(0xFF7C3AED),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'Scrap',
                        isSelected: current.toLowerCase() == 'scrap',
                        onTap: () => controller.setOrderTypeFilter('Scrap'),
                        theme: theme,
                        accentColor: const Color(0xFFEA580C),
                      ),
                    ],
                  );
                }),
              ),
            ),

            // Reactive Tyre Orders List Panel
            Expanded(
              child: CommonPagedListView<TyreOrderRecord>(
                controller: controller,
                items: controller.filteredOrders,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                emptyIcon: Icons.tire_repair_outlined,
                emptyTitle: 'No Tyre Orders found',
                emptySubtitle: controller.errorMessage.value.isEmpty
                    ? 'Try modifying your search or click refresh.'
                    : controller.errorMessage.value,
                itemBuilder: (context, item, index) => _TyreOrderCard(
                  record: item,
                  onView: () => _openDetails(item),
                  onEdit: () => _openEdit(item),
                  onDispatch: () => controller.dispatchOrder(
                    context: context,
                    record: item,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemeData theme,
    Color? accentColor,
  }) {
    final activeColor = accentColor ?? theme.primaryColor;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  void _openDetails(TyreOrderRecord record) {
    Get.to(
      () => TyreOrderDetailsScreen(order: record),
      arguments: record,
    );
  }

  void _openEdit(TyreOrderRecord record) async {
    await Get.toNamed(
      AppRoutes.tyreScrapRetreadClaimForm,
      arguments: {
        'orderId': record.id,
        'isEdit': true,
      },
    );
    controller.fetch(reset: true);
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Order Type',
          field: 'orderType',
          type: ColumnDataType.dropdown,
          options: ['Claim', 'Remould', 'Scrap'],
        ),
        FilterColumn(
          label: 'Bill Number',
          field: 'billNo',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Draft', 'Pending', 'Approved', 'Dispatched', 'Received', 'Closed', 'Cancelled'],
        ),
        FilterColumn(
          label: 'Vendor',
          field: 'vendor.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Location',
          field: 'location.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Bill Date',
          field: 'billDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Bill Number', value: 'billNo'),
        SortOption(label: 'Bill Date', value: 'billDate'),
        SortOption(label: 'Order Type', value: 'orderType'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Status', value: 'status.codeValue'),
        SortOption(label: 'Vendor', value: 'vendor.nameCode'),
        SortOption(label: 'Location', value: 'location.nameCode'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.fetch(reset: true);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TYRE ORDER CARD WIDGET (MATCHING JOBSHEET CARD UI EXACTLY)
// ─────────────────────────────────────────────────────────────────────────────

class _TyreOrderCard extends StatelessWidget {
  final TyreOrderRecord record;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onDispatch;

  const _TyreOrderCard({
    required this.record,
    this.onView,
    this.onEdit,
    this.onDispatch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<TyreScrapRetreadClaimController>();

    // Fallbacks
    final billNoText = record.billNo != null && record.billNo!.isNotEmpty
        ? record.billNo!
        : 'DRAFT ORDER';

    // Parse created date
    String formattedDate = '';
    try {
      final dateStr = record.billDate ?? record.createdAt;
      if (dateStr != null && dateStr.isNotEmpty) {
        final parsed = DateTime.parse(
          dateStr.contains(' ') && !dateStr.contains('T')
              ? dateStr.replaceFirst(' ', 'T')
              : dateStr,
        );
        formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedDate = record.billDate ?? record.createdAt ?? '';
    }

    // Format location
    final String locationText = record.locationNameCode != null && record.locationNameCode!.isNotEmpty
        ? record.locationNameCode!
        : 'Location';

    // Order type
    final String orderTypeText = record.orderType ?? 'Order';

    // Vendor Name
    final String vendorText = record.vendorNameCode ?? '—';

    // Store Name
    final String storeText = record.storeName ?? '—';

    // Created By
    final String createdByText = record.createdBy ?? '—';

    // Scrap Date
    String formattedScrapDate = '';
    try {
      if (record.scrapDate != null && record.scrapDate!.isNotEmpty) {
        final parsed = DateTime.parse(
          record.scrapDate!.contains(' ') && !record.scrapDate!.contains('T')
              ? record.scrapDate!.replaceFirst(' ', 'T')
              : record.scrapDate!,
        );
        formattedScrapDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedScrapDate = record.scrapDate ?? '';
    }

    final statusUpper = (record.statusCodeValue ?? '').toUpperCase();
    final bool canDispatch = !statusUpper.contains('DISPATCH') && !statusUpper.contains('CLOSED');

    return Obx(() {
      final isSelected = controller.selectedOrderId.value == record.id;
      return CommonCard(
        isSelected: isSelected,
        onLongPress: () {
          if (controller.selectedOrderId.value == record.id) {
            controller.selectedOrderId.value = '';
          } else {
            controller.selectedOrderId.value = record.id;
          }
        },
        onTap: () {
          if (controller.selectedOrderId.value.isNotEmpty) {
            if (controller.selectedOrderId.value == record.id) {
              controller.selectedOrderId.value = '';
            } else {
              controller.selectedOrderId.value = record.id;
            }
          } else {
            onView?.call();
          }
        },
        header: CommonCardHeader(
          title: billNoText,
          date: formattedDate.isNotEmpty ? formattedDate : null,
          subtitle: '$orderTypeText Order',
          actions: [
            CommonCardMenuButton<String>(
              onSelected: (val) {
                if (val == 'view') {
                  onView?.call();
                } else if (val == 'edit') {
                  onEdit?.call();
                } else if (val == 'dispatch') {
                  onDispatch?.call();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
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
                if (onEdit != null)
                  const PopupMenuItem(
                    value: 'edit',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                        SizedBox(width: 8),
                        Text('Edit Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                if (onDispatch != null && canDispatch)
                  const PopupMenuItem(
                    value: 'dispatch',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.near_me_outlined, size: 16, color: Color(0xFF047857)),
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
            // Row 1: Vendor Name | Badges (Order Type + Status)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    vendorText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonCardBadge.type(orderTypeText),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(record.statusCodeValue ?? 'DRAFT'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Location | Store
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    locationText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                CommonCardMetaText(
                  label: 'STORE',
                  value: storeText,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 3: Metrics (3 columns with vertical dividers)
            CommonCardStatsRow(
              items: [
                CommonCardStatItem(
                  label: 'TOTAL TYRES',
                  value: '${record.noOfTyres} tyres',
                  alignment: CrossAxisAlignment.start,
                ),
                CommonCardStatItem(
                  label: 'BALANCE QTY',
                  value: '${record.balanceQty} qty',
                  alignment: CrossAxisAlignment.center,
                ),
                CommonCardStatItem(
                  label: 'ATTACHED',
                  value: '${record.tyres.length} tyres',
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 4: Created By | Scrap Date with Chevron
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: CommonCardRow(
                    leftLabel: 'CREATED BY',
                    leftValue: createdByText,
                    rightLabel: formattedScrapDate.isNotEmpty ? 'SCRAP DATE' : null,
                    rightValue: formattedScrapDate.isNotEmpty ? formattedScrapDate : null,
                    leftFlex: 3,
                    rightFlex: 2,
                    rightAlignRightColumn: true,
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: onView,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(2.0),
                    child: Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
              ],
            ),

            // Attached Tyres Preview chips (if tyres present)
            if (record.tyres.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.tire_repair,
                      size: 13,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        record.tyres
                            .map((t) => t.tyre?.tyreNumber ?? '—')
                            .where((tyreNo) => tyreNo != '—')
                            .join(', '),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}
