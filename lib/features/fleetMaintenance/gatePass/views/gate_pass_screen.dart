import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/gate_pass_controller.dart';
import '../models/gate_pass_models.dart';
import 'gate_pass_details_screen.dart';

class GatePassScreen extends GetView<GatePassController> {
  const GatePassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isSelectedMode = controller.selectedGatePassId.value.isNotEmpty;
      final selected = isSelectedMode
          ? controller.gatePasses.firstWhereOrNull(
              (o) => o.id == controller.selectedGatePassId.value,
            )
          : null;

      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty || controller.selectedOrderType.value.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.gatePasses.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        leading: isSelectedMode
            ? IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                tooltip: 'gatePass.clearSelection'.tr,
                onPressed: () => controller.selectedGatePassId.value = '',
              )
            : null,
        title: isSelectedMode
            ? 'gatePass.oneSelected'.tr
            : 'gatePass.title'.tr,
        subtitle: isSelectedMode
            ? null
            : 'gatePass.totalRecords'.trParams({'count': '$count'}),
        customAppBarActions: isSelectedMode
            ? [
                if (selected != null)
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, color: Colors.white),
                    tooltip: 'buttons.viewDetails'.tr,
                    onPressed: () => _openDetails(selected),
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
          hintText: 'gatePass.searchHint'.tr,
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
        body: Column(
          children: [

            // Quick Filter Chips (All, Remould, Scrap, Claim)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(() {
                  final current = controller.selectedOrderType.value;
                  return Row(
                    children: [
                      _buildFilterChip(
                        label: 'label.all'.tr,
                        isSelected: current.isEmpty,
                        onTap: () => controller.selectedOrderType.value = '',
                        theme: theme,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'gatePass.remould'.tr,
                        isSelected: current.toLowerCase() == 'remould',
                        onTap: () => controller.setOrderTypeFilter('Remould'),
                        theme: theme,
                        accentColor: const Color(0xFF7C3AED),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'gatePass.scrap'.tr,
                        isSelected: current.toLowerCase() == 'scrap',
                        onTap: () => controller.setOrderTypeFilter('Scrap'),
                        theme: theme,
                        accentColor: const Color(0xFFEA580C),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'gatePass.claim'.tr,
                        isSelected: current.toLowerCase() == 'claim',
                        onTap: () => controller.setOrderTypeFilter('Claim'),
                        theme: theme,
                        accentColor: const Color(0xFF0284C7),
                      ),
                    ],
                  );
                }),
              ),
            ),

            // Reactive Gate Passes List Panel
            Expanded(
              child: CommonPagedListView<GatePassRecord>(
                controller: controller,
                items: controller.filteredGatePasses,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                emptyIcon: Icons.receipt_long_outlined,
                emptyTitle: 'gatePass.noRecordsFound'.tr,
                emptySubtitle: controller.errorMessage.value.isEmpty
                    ? 'gatePass.tryModifySearch'.tr
                    : controller.errorMessage.value,
                itemBuilder: (context, item, index) => _GatePassCard(
                  record: item,
                  onView: () => _openDetails(item),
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

  void _openDetails(GatePassRecord record) {
    Get.to(
      () => GatePassDetailsScreen(gatePass: record),
      arguments: record,
    );
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: [
        FilterColumn(
          label: 'label.orderType'.tr,
          field: 'orderType',
          type: ColumnDataType.dropdown,
          options: const ['Remould', 'Scrap', 'Claim'],
        ),
        FilterColumn(
          label: 'label.gpNumber'.tr,
          field: 'gpNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'label.status'.tr,
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: const ['Draft', 'Pending', 'Submitted', 'Approved', 'Completed', 'Closed', 'Cancelled'],
        ),
        FilterColumn(
          label: 'label.vendor'.tr,
          field: 'vendor.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'label.location'.tr,
          field: 'location.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'label.store'.tr,
          field: 'store.storeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'label.gpDate'.tr,
          field: 'gpDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'label.createdAt'.tr,
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: [
        SortOption(label: 'label.gpNumber'.tr, value: 'gpNumber'),
        SortOption(label: 'label.gpDate'.tr, value: 'gpDate'),
        SortOption(label: 'label.orderType'.tr, value: 'orderType'),
        SortOption(label: 'label.createdAt'.tr, value: 'createdAt'),
        SortOption(label: 'label.status'.tr, value: 'status.codeValue'),
        SortOption(label: 'label.vendor'.tr, value: 'vendor.nameCode'),
        SortOption(label: 'label.location'.tr, value: 'location.nameCode'),
        SortOption(label: 'label.store'.tr, value: 'store.storeName'),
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
// GATE PASS CARD WIDGET (MATCHING JOBSHEET CARD UI EXACTLY)
// ─────────────────────────────────────────────────────────────────────────────

class _GatePassCard extends StatelessWidget {
  final GatePassRecord record;
  final VoidCallback? onView;

  const _GatePassCard({
    required this.record,
    this.onView,
  });

  Widget _returnableBadge(bool isReturnable) {
    final bg = isReturnable ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC);
    final textColor = isReturnable ? const Color(0xFF15803D) : const Color(0xFF475569);
    final dotColor = isReturnable ? const Color(0xFF22C55E) : const Color(0xFF94A3B8);
    final label = isReturnable
        ? 'gatePass.returnable'.tr.toUpperCase()
        : 'gatePass.nonReturnable'.tr.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isReturnable ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<GatePassController>();

    final gpNoText = record.gpNumber != null && record.gpNumber!.isNotEmpty
        ? record.gpNumber!
        : 'gatePass.singular'.tr.toUpperCase();

    // Parse created / GP date
    String formattedDate = '';
    try {
      final dateStr = record.gpDate ?? record.createdAt;
      if (dateStr != null && dateStr.isNotEmpty) {
        final parsed = DateTime.parse(
          dateStr.contains(' ') && !dateStr.contains('T')
              ? dateStr.replaceFirst(' ', 'T')
              : dateStr,
        );
        formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedDate = record.gpDate ?? record.createdAt ?? '';
    }

    // Format location
    final String locationText = record.locationNameCode != null && record.locationNameCode!.isNotEmpty
        ? record.locationNameCode!
        : 'label.location'.tr;

    // Order type
    final String orderTypeText = record.orderType ?? 'gatePass.singular'.tr;

    // Vendor Name
    final String vendorText = record.vendorNameCode ?? '—';

    // Store Name
    final String storeText = record.storeName ?? '—';

    // Dispatched By
    final String dispatchByText = record.dispatchBy ?? '—';

    // Dispatch Date
    String formattedDispatchDate = '';
    try {
      if (record.dispatchDate != null && record.dispatchDate!.isNotEmpty) {
        final parsed = DateTime.parse(
          record.dispatchDate!.contains(' ') && !record.dispatchDate!.contains('T')
              ? record.dispatchDate!.replaceFirst(' ', 'T')
              : record.dispatchDate!,
        );
        formattedDispatchDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedDispatchDate = record.dispatchDate ?? '';
    }

    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final isSelected = controller.selectedGatePassId.value == record.id;
      return CommonCard(
        isSelected: isSelected,
        onLongPress: () {
          if (controller.selectedGatePassId.value == record.id) {
            controller.selectedGatePassId.value = '';
          } else {
            controller.selectedGatePassId.value = record.id;
          }
        },
        onTap: () {
          if (controller.selectedGatePassId.value.isNotEmpty) {
            if (controller.selectedGatePassId.value == record.id) {
              controller.selectedGatePassId.value = '';
            } else {
              controller.selectedGatePassId.value = record.id;
            }
          } else {
            onView?.call();
          }
        },
        header: CommonCardHeader(
          title: gpNoText,
          date: formattedDate,
          leading: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      gpNoText,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: theme.primaryColor,
                        fontSize: 18.0,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (formattedDate.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      '$orderTypeText ${'gatePass.singular'.tr}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF334155),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    CommonCardBadge.type(orderTypeText),
                    const SizedBox(width: 4),
                    CommonCardBadge.status(record.statusCodeValue ?? 'Pending'),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            CommonCardMenuButton<String>(
              onSelected: (val) {
                if (val == 'view') {
                  onView?.call();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'view',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 8),
                      Text('buttons.viewDetails'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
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
            // Row 1: Vendor Name | Returnable Badge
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
                const SizedBox(width: 10),
                _returnableBadge(record.isReturnable),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Location & Store
            Row(
              children: [
                Expanded(
                  child: _buildInfoColumn(
                    label: 'label.location'.tr.toUpperCase(),
                    value: locationText,
                    icon: Icons.location_on_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildInfoColumn(
                    label: 'label.store'.tr.toUpperCase(),
                    value: storeText,
                    icon: Icons.storefront_outlined,
                    crossAxisAlignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Row 3: Dispatched By & Dispatch Date
            Row(
              children: [
                Expanded(
                  child: _buildInfoColumn(
                    label: 'gatePass.dispatchedBy'.tr.toUpperCase(),
                    value: dispatchByText,
                    icon: Icons.person_outline,
                  ),
                ),
                if (formattedDispatchDate.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildInfoColumn(
                      label: 'label.dispatchDate'.tr.toUpperCase(),
                      value: formattedDispatchDate,
                      icon: Icons.calendar_today_outlined,
                      crossAxisAlignment: CrossAxisAlignment.end,
                    ),
                  ),
                ],
              ],
            ),

            // Row 4: Remarks (if present)
            if (record.remarks != null && record.remarks!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notes_outlined, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        record.remarks!,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Colors.white70 : const Color(0xFF475569),
                          fontWeight: FontWeight.w500,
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

  Widget _buildInfoColumn({
    required String label,
    required String value,
    required IconData icon,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start,
  }) {
    final isRight = crossAxisAlignment == CrossAxisAlignment.end;
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: const Color(0xFF94A3B8)),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: isRight ? TextAlign.right : TextAlign.left,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
