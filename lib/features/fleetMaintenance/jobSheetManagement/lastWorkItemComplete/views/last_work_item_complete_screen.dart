import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/endpoints.dart';

import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/last_work_item_complete_controller.dart';
import '../models/last_work_item_complete_model.dart';

class LastWorkItemCompleteScreen extends GetView<LastWorkItemCompleteController> {
  const LastWorkItemCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isEnabled = controller.isSelectionMade;
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'currentDate';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final isSearchOpen = controller.isSearchVisible.value || controller.searchQuery.value.isNotEmpty;

      return CommonModulePage(
        title: 'Last Work Items',
        subtitle: 'Total ${controller.totalRecords.value} completed',
        showSearch: isEnabled,
        isSearchOpen: isSearchOpen,
        isSearchActive: isSearchOpen,
        onSearchToggle: !isEnabled
            ? null
            : () {
                controller.isSearchVisible.value = !controller.isSearchVisible.value;
                if (!controller.isSearchVisible.value) {
                  controller.clearSearch();
                }
              },
        onSearchClosed: () {
          controller.isSearchVisible.value = false;
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search work item or job sheet...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.onSearch(val);
          },
          onClear: () {
            controller.clearSearch();
          },
        ),
        showFilterSort: isEnabled,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: !isEnabled ? null : () => _showFilterSortSheet(context),
        showRefresh: isEnabled,
        onRefresh: !isEnabled ? null : controller.refreshList,
        body: Column(
          children: [
            _buildVehicleSelector(context),
            Expanded(
              child: CommonPagedListView<LastWorkItemCompleteModel>(
                controller: controller,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                emptyTitle: controller.selectedVehicleId.value.isNotEmpty
                    ? 'No completed work items found for this vehicle'
                    : 'Please select a vehicle to view work items',
                emptyIcon: controller.selectedVehicleId.value.isNotEmpty
                    ? Icons.assignment_outlined
                    : Icons.directions_car_outlined,
                emptySubtitle: controller.selectedVehicleId.value.isNotEmpty
                    ? 'Try modifying your search or filters.'
                    : '',
                emptyAction: !controller.isSelectionMade ? const SizedBox.shrink() : null,
                itemBuilder: (context, item, index) {
                  return _buildWorkItemCard(context, item);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Work Item',
          field: 'workItem.itemName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Job Sheet Number',
          field: 'jobSheet.jobSheetNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Workshop Type',
          field: 'workShopType',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Current Date',
          field: 'currentDate',
          type: ColumnDataType.date,
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Work Item', value: 'workItem.itemName'),
        SortOption(label: 'Job Sheet', value: 'jobSheet.jobSheetNumber'),
        SortOption(label: 'Date', value: 'currentDate'),
        SortOption(label: 'KM Reading', value: 'kmReading'),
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

  Widget _buildVehicleSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LazyMockupSearchableDropdown<String>(
        label: "Select Vehicle",
        hint: "Search vehicle number...",
        value: controller.selectedVehicleId.value.isEmpty ? null : controller.selectedVehicleId.value,
        endpoint: Endpoints.searchVehicle(),
        payload: {
          "sortOrder": "desc",
          "sortBy": "createdAt",
          "page": 1,
          "limit": 10,
          "select": {"id": true, "vehicleNumber": true, "ownershipType": true},
          "filters": {"ownershipType": "Own"}
        },
        optionLabel: "vehicleNumber",
        optionValue: "id",
        labelField: "vehicleNumber",
        onChanged: (val) {
          if (val != null) {
            controller.fetchWorkItems(val);
          } else {
            controller.resetSelection();
          }
        },
      ),
    );
  }

  Widget _buildWorkItemCard(BuildContext context, LastWorkItemCompleteModel item) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;

    final formattedDate = _fmtDt(item.currentDate, isShort: true);

    final String jsNo = (item.jobSheetNumber != null && item.jobSheetNumber!.isNotEmpty)
        ? item.jobSheetNumber!
        : '';
    final String dt = (formattedDate != '—' && formattedDate.isNotEmpty)
        ? formattedDate
        : '';

    return CommonCard(
      header: CommonCardHeader(
        title: item.workItemName ?? '--',
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.workItemName ?? '--',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : primaryColor,
                fontSize: 16.0,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (jsNo.isNotEmpty) ...[
                  Text(
                    jsNo,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                    ),
                  ),
                  if (dt.isNotEmpty)
                    Text(
                      ' • ',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                      ),
                    ),
                ],
                if (dt.isNotEmpty)
                  Text(
                    dt,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          CommonCardBadge.type(item.workShopType ?? '--'),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildQtyCol(
                "KM READING",
                item.kmReading != null ? '${item.kmReading!.toStringAsFixed(0)} km' : '--',
                CrossAxisAlignment.start,
                isDark,
              ),
              _buildQtyCol(
                "NEXT SERVICE KM",
                (item.nextServiceKm != null &&
                        item.nextServiceKm.toString().trim().isNotEmpty &&
                        item.nextServiceKm.toString() != 'null')
                    ? '${item.nextServiceKm} km'
                    : '—',
                CrossAxisAlignment.end,
                isDark,
              ),
            ],
          ),
          if (item.remarks != null && item.remarks!.isNotEmpty && item.remarks != '—') ...[
            const SizedBox(height: 10),
            Text(
              'Remarks: ${item.remarks}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQtyCol(String label, String value, CrossAxisAlignment alignment, bool isDark) {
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

  String _fmtDt(String? dt, {bool isShort = false}) {
    if (dt == null || dt.isEmpty || dt == 'null') return '—';
    try {
      DateTime parsed = DateTime.parse(dt);
      return DateFormat(isShort ? 'dd/MM/yy' : 'dd MMM yy hh:mm a').format(parsed);
    } catch (_) {
      return dt;
    }
  }
}
