import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/hub/consignmentInventory/controllers/consignment_inventory_controller.dart';
import 'package:transportation/features/hub/consignmentInventory/models/consignment_inventory_model.dart';

class ConsignmentInventoryView extends GetView<ConsignmentInventoryController> {
  const ConsignmentInventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSearchOpen = controller.searchQuery.value.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Consignment Inventory',
        subtitle: 'Total ${controller.totalRecords.value} records',
        showSearch: true,
        isSearchActive: isSearchOpen,
        onSearchClosed: () {
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search Consignments...',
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
        body: CommonPagedListView<ConsignmentData>(
          controller: controller,
          emptyTitle: 'No Consignment Inventory records found',
          emptyIcon: Icons.inventory_2_outlined,
          emptySubtitle: 'Try modifying your search or click refresh.',
          emptyAction: isFilterSortActive
              ? OutlinedButton(
                  onPressed: () => controller.resetFiltersAndSort(),
                  child: const Text('Clear Filters'),
                )
              : null,
          itemBuilder: (context, item, index) {
            return _buildConsignmentCard(context, item);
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
          label: 'Doc Number',
          field: 'docNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status',
          type: ColumnDataType.dropdown,
          options: ['Received', 'In-Transit'],
        ),
        FilterColumn(
          label: 'Customer Name',
          field: 'customerName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Receipt Date',
          field: 'receiptDate',
          type: ColumnDataType.date,
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Doc Number', value: 'docNumber'),
        SortOption(label: 'Receipt Date', value: 'receiptDate'),
        SortOption(label: 'Created Date', value: 'createdAt'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.applyFilterSort(
        filters: result.filters,
        newSortBy: result.sortBy,
        newSortOrder: result.sortOrder,
      );
    }
  }

  Widget _buildConsignmentCard(BuildContext context, ConsignmentData item) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final originBranch = item.sourceBranchName ?? '';
    final deliveryBranch = item.destinationBranchName ?? '';
    final ageing = _calculateAgeing(item.receiptDate);

    final String dateSubtitle = 'Receipt Date: ${_formatDate(item.receiptDate)} • $ageing Days';

    return CommonCard(
      header: CommonCardHeader(
        title: item.docNumber ?? '--',
        subtitle: dateSubtitle,
        actions: [
          if (item.status != null && item.status!.isNotEmpty)
            CommonCardBadge.status(item.status!),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Origin -> Destination
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  originBranch.isNotEmpty ? originBranch : '--',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (originBranch.isNotEmpty && deliveryBranch.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: Color(0xFF64748B),
                  ),
                ),
                Expanded(
                  child: Text(
                    deliveryBranch,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Stats Row: Packages | Volume | Weight
          Row(
            children: [
              _buildQtyCol(
                "TOTAL PACKAGES",
                item.totalPackages != null
                    ? NumberFormat('#,##,###').format(item.totalPackages)
                    : '—',
                CrossAxisAlignment.start,
                isDark,
              ),
              _buildQtyCol(
                "TOTAL VOLUME",
                item.totalVolume != null
                    ? '${NumberFormat('#,##,###.##').format(item.totalVolume)} CFT'
                    : '—',
                CrossAxisAlignment.center,
                isDark,
              ),
              _buildQtyCol(
                "TOTAL WEIGHT",
                item.totalWeight != null
                    ? '${NumberFormat('#,##,###.##').format(item.totalWeight)} TON'
                    : '—',
                CrossAxisAlignment.end,
                isDark,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Customer
          const Text(
            "CUSTOMER",
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${item.customerName ?? '--'} (${item.customerCode ?? '--'})',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),

          // Action Badges: Consignor / Consignee / Damage
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBadge(
                icon: Icons.person,
                label: 'CONSIGNOR INFO',
                color: Colors.orange.withValues(alpha: 0.1),
                textColor: Colors.orange,
                onTap: () => _showPartyDetailsPopup(
                  context,
                  title: 'CONSIGNOR DETAILS',
                  name: item.consignorName ?? '--',
                  mobile: item.consignorMobile ?? '--',
                  email: item.consignorEmail ?? '--',
                  address: item.consignorAddress ?? '--',
                ),
              ),
              const Spacer(),
              _buildBadge(
                icon: Icons.person,
                label: 'CONSIGNEE INFO',
                color: Colors.orange.withValues(alpha: 0.1),
                textColor: Colors.orange,
                onTap: () => _showPartyDetailsPopup(
                  context,
                  title: 'CONSIGNEE DETAILS',
                  name: item.consigneeName ?? '--',
                  mobile: item.consigneeMobile ?? '--',
                  email: item.consigneeEmail ?? '--',
                  address: item.consigneeAddress ?? '--',
                ),
              ),
              if (item.damage == true) ...[
                const SizedBox(width: 8),
                _buildBadge(
                  icon: Icons.warning_amber_rounded,
                  label: 'DAMAGE',
                  color: Colors.red.withValues(alpha: 0.1),
                  textColor: Colors.red,
                  onTap: () => _showPartyDetailsPopup(
                    context,
                    title: 'DAMAGE DETAILS',
                    remarks: item.damageRemarks ?? '--',
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget  _buildQtyCol(String label, String value, CrossAxisAlignment alignment, bool isDark) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  void _showPartyDetailsPopup(
    BuildContext context, {
    String? title,
    String? name,
    String? email,
    String? mobile,
    String? address,
    String? remarks,
  }) {
    showCommonFormDialog(
      context: context,
      title: title ?? '',
      showCloseIcon: true,
      showFooter: true,
      showCloseButton: true,
      closeButtonText: 'Close',
      children: [
        if (name != null && name.isNotEmpty) ...[
          _buildDetailRow(Icons.person, name),
          const SizedBox(height: 12),
        ],
        if ((email != null && email.isNotEmpty) || (mobile != null && mobile.isNotEmpty)) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (email != null && email.isNotEmpty)
                Expanded(child: _buildDetailRow(Icons.email, email)),
              if (email != null && email.isNotEmpty && mobile != null && mobile.isNotEmpty)
                const SizedBox(width: 12),
              if (mobile != null && mobile.isNotEmpty)
                Expanded(child: _buildDetailRow(Icons.phone, mobile)),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (address != null && address.isNotEmpty) ...[
          _buildDetailRow(Icons.location_on, address),
          const SizedBox(height: 12),
        ],
        if (remarks != null && remarks.isNotEmpty) ...[
          _buildDetailRow(Icons.warning_amber, remarks),
        ],
      ],
    );
  }

  Widget _buildBadge({
    IconData? icon,
    String? label,
    required Color color,
    required Color textColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: onTap != null ? Border.all(color: textColor.withValues(alpha: 0.2)) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: textColor),
              const SizedBox(width: 6),
            ],
            if (label != null)
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String text, {
    TextAlign textAlign = TextAlign.start,
  }) {
    final isDark = Get.isDarkMode;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 14,
          color: isDark ? const Color(0xFF94A3B8) : Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            textAlign: textAlign,
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.clip,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yy').format(dt);
    } catch (e) {
      return dateStr;
    }
  }

  int _calculateAgeing(String? receiptDate) {
    if (receiptDate == null || receiptDate.trim().isEmpty) return 0;
    try {
      DateTime dt = DateTime.parse(receiptDate);
      return DateTime.now().difference(dt).inDays;
    } catch (e) {
      return 0;
    }
  }
}
