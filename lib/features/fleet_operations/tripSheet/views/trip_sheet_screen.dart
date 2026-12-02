import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/trip_sheet_controller.dart';
import '../models/trip_sheet_model.dart';
import 'trip_sheet_detail_sheet.dart';

class TripSheetScreen extends GetView<TripSheetController> {
  const TripSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final searchActive = controller.searchQuery.value.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.tripSheetList.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'trip_sheet'.tr,
        subtitle: 'Total $count records',
        showSearch: true,
        isSearchActive: searchActive,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.refreshList();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by trip#, vehicle, driver...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
            controller.refreshList();
          },
          onClear: () {
            controller.searchQuery.value = '';
            controller.refreshList();
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: FloatingActionButton(
          heroTag: 'trip_sheet_add_fab',
          onPressed: () {
            controller.resetForm();
            Get.toNamed(AppRoutes.tripSheetForm, arguments: {"type": "TRIPSHEET_NEW"});
          },
          backgroundColor: Theme.of(context).primaryColor,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<TripSheetModel>(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          emptyIcon: Icons.assignment_late_outlined,
          emptyTitle: 'no_trip_sheets_found'.tr,
          emptySubtitle: searchActive || isFilterSortActive
              ? 'Try adjusting your search or filter criteria.'
              : 'Try searching another keyword or click refresh.',
          emptyAction: searchActive || isFilterSortActive
              ? OutlinedButton(
                  onPressed: () {
                    controller.searchQuery.value = '';
                    controller.resetFilters();
                  },
                  child: const Text('Clear Filters'),
                )
              : null,
          itemBuilder: (context, trip, index) => _TripSheetCard(trip: trip),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Trip Sheet Number',
          field: 'tripSheetNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vehicle Number',
          field: 'vehicle.vehicleNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Driver Name',
          field: 'driver.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Branch',
          field: 'branch.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['RELEASED', 'DRAFT', 'CLOSED', 'CANCELLED'],
        ),
        FilterColumn(
          label: 'From Date',
          field: 'fromDate',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Trip Sheet Number', value: 'tripSheetNumber'),
        SortOption(label: 'From Date', value: 'fromDate'),
      ],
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
}

class _TripSheetCard extends StatelessWidget {
  final TripSheetModel trip;
  const _TripSheetCard({required this.trip});

  String _fmtDate(String d) {
    if (d.isEmpty || d == 'N/A' || d == 'null' || d == '—') return '—';
    try {
      final parsed = DateTime.tryParse(d);
      if (parsed != null) {
        return DateFormat('dd/MM/yyyy HH:mm').format(parsed.toLocal());
      }
      return d;
    } catch (_) {
      return d;
    }
  }

  String _fmtDateShort(String d) {
    if (d.isEmpty || d == 'N/A' || d == 'null' || d == '—') return '—';
    try {
      final parsed = DateTime.tryParse(d);
      if (parsed != null) {
        return DateFormat('dd/MM/yyyy').format(parsed.toLocal());
      }
      return d;
    } catch (_) {
      return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final c = Get.find<TripSheetController>();
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    final tripNo = trip.tripSheetNumber ?? 'TRIP';
    final vehicleNo = (trip.vehicleNumber ?? '').trim();
    final displayTitle = (vehicleNo.isNotEmpty && vehicleNo != 'null' && vehicleNo != '—') ? vehicleNo : tripNo;
    final displaySubtitle = (vehicleNo.isNotEmpty && vehicleNo != 'null' && vehicleNo != '—' && displayTitle != tripNo) ? tripNo : null;
    final createdDate = _fmtDateShort(trip.createdAt ?? '');
    final driver = trip.driverNameCode ?? '—';
    final branch = trip.branchNameCode ?? '—';
    final fromDate = _fmtDate(trip.fromDate ?? '');
    final toDate = _fmtDate(trip.toDate ?? '');
    final status = trip.statusCodeValue ?? 'RELEASED';

    return CommonCard(
      onTap: () => showTripSheetDetailSheet(context, trip),
      header: CommonCardHeader(
        title: displayTitle,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    displayTitle,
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
                if (createdDate != '—') ...[
                  const SizedBox(width: 8),
                  Text(
                    createdDate,
                    style: const TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                if (displaySubtitle != null) ...[
                  Text(
                    displaySubtitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (status.isNotEmpty) CommonCardBadge.status(status),
              ],
            ),
          ],
        ),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (val) {
              if (val == 'view') {
                showTripSheetDetailSheet(context, trip);
              } else if (val == 'edit') {
                c.setEditData(trip);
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
                    Text('view_details'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'edit',
                height: 38,
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                    const SizedBox(width: 8),
                    Text('edit'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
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
          // Row 1: Driver Name on left | Branch Badge on right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  driver,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (branch != '—') ...[
                const SizedBox(width: 12),
                CommonCardBadge.type(branch),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Schedule Stats Row (2 columns with vertical divider)
          CommonCardStatsRow(
            items: [
              CommonCardStatItem(
                label: 'FROM DATE',
                value: fromDate,
              ),
              CommonCardStatItem(
                label: 'TO DATE',
                value: toDate,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
