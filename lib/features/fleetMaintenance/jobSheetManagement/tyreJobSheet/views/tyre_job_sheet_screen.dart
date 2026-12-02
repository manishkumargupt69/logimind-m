import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/models/job_sheet_models.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/views/job_sheet_details_screen.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/tyre_job_sheet_controller.dart';

class TyreJobSheetScreen extends GetView<TyreJobSheetController> {
  const TyreJobSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.tyreJobSheets.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Tyre Job Sheets',
        subtitle: 'Total $count job sheets',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.isSearchVisible.value = false;
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Job Sheet No. or Vehicle...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        body: CommonPagedListView<JobSheetRecord>(
          controller: controller,
          items: controller.filteredTyreJobSheets,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.build_circle_outlined,
          emptyTitle: 'No Tyre Job Sheets found',
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          itemBuilder: (context, item, index) => _TyreJobSheetCard(
            record: item,
          ),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Tyre Job Sheet Number',
          field: 'tyrejobSheetNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vehicle Number',
          field: 'vehicleNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Workshop Type',
          field: 'workshopType',
          type: ColumnDataType.dropdown,
          options: ['OWN', 'VENDOR'],
        ),
        FilterColumn(
          label: 'Driver Name',
          field: 'driverName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vehicle In Date',
          field: 'vehicleInDate',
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
        SortOption(label: 'Tyre Job Sheet Number', value: 'tyrejobSheetNumber'),
        SortOption(label: 'Vehicle Number', value: 'vehicleNumber'),
        SortOption(label: 'Workshop Type', value: 'workshopType'),
        SortOption(label: 'Vehicle In Date', value: 'vehicleInDate'),
        SortOption(label: 'Created Date', value: 'createdAt'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.fetchTyreJobSheets(reset: true);
    }
  }
}

class _TyreJobSheetCard extends StatelessWidget {
  final JobSheetRecord record;

  const _TyreJobSheetCard({
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<TyreJobSheetController>();

    // Fallbacks
    final vehicleNo = record.vehicleNumber != null && record.vehicleNumber!.isNotEmpty
        ? record.vehicleNumber!
        : 'Vehicle';

    // Parse created date
    String formattedDate = '';
    try {
      if (record.createdAt != null && record.createdAt!.isNotEmpty) {
        final parsed = DateTime.parse(record.createdAt!);
        formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedDate = record.createdAt ?? '';
    }

    // Format location
    final String locationText = record.locationName != null && record.locationName!.isNotEmpty
        ? record.locationName!
        : 'Location';

    // Parse Supervisor name and code
    final String rawSupervisor = record.supervisorName ?? '—';
    String supervisorNameText = rawSupervisor;
    String supervisorCodeText = '';
    if (rawSupervisor.contains('(')) {
      final parts = rawSupervisor.split('(');
      supervisorNameText = parts[0].trim();
      supervisorCodeText = '(${parts[1].trim()}';
      if (!supervisorCodeText.endsWith(')')) {
        supervisorCodeText += ')';
      }
    }

    // Parse Tyre Supervisor name and code
    final String rawTyreSupervisor = record.tyreSupervisor?['nameCode']?.toString() ??
        record.tyreSupervisor?['name']?.toString() ??
        '—';
    String tyreSupervisorNameText = rawTyreSupervisor;
    String tyreSupervisorCodeText = '';
    if (rawTyreSupervisor.contains('(')) {
      final parts = rawTyreSupervisor.split('(');
      tyreSupervisorNameText = parts[0].trim();
      tyreSupervisorCodeText = '(${parts[1].trim()}';
      if (!tyreSupervisorCodeText.endsWith(')')) {
        tyreSupervisorCodeText += ')';
      }
    }

    // Parse Out Date
    String formattedOutDate = '';
    try {
      if (record.vehicleOutDate != null && record.vehicleOutDate!.isNotEmpty) {
        final parsed = DateTime.parse(record.vehicleOutDate!);
        formattedOutDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedOutDate = record.vehicleOutDate ?? '';
    }

    // Append date to workshop text if it is OUTSIDE
    final String workshopText = record.workshopType == 'OUTSIDE'
        ? '${record.vendorName ?? 'OUTSIDE'}${formattedOutDate.isNotEmpty ? ' ($formattedOutDate)' : ''}'
        : (record.workshopType ?? 'OWN');

    void openDetails() {
      Get.to(
        () => JobSheetDetailsScreen(
          jobSheet: record,
          appBarTitle: 'Tyre Job Sheet Details',
          category: 'TYRE MAINTENANCE',
        ),
      );
    }

    return Obx(() {
      final isSelected = controller.selectedJobSheetId.value == record.id;
      return CommonCard(
        isSelected: isSelected,
        onLongPress: () {
          if (controller.selectedJobSheetId.value == record.id) {
            controller.selectedJobSheetId.value = '';
          } else {
            controller.selectedJobSheetId.value = record.id;
          }
        },
        onTap: () {
          if (controller.selectedJobSheetId.value.isNotEmpty) {
            if (controller.selectedJobSheetId.value == record.id) {
              controller.selectedJobSheetId.value = '';
            } else {
              controller.selectedJobSheetId.value = record.id;
            }
          } else {
            openDetails();
          }
        },
        header: CommonCardHeader(
          title: vehicleNo,
          date: formattedDate.isNotEmpty ? formattedDate : null,
          subtitle: record.jobSheetNumber,
          actions: [
            CommonCardMenuButton<String>(
              onSelected: (val) async {
                if (val == 'view') {
                  openDetails();
                } else if (val == 'edit') {
                  final result = await Get.toNamed(
                    AppRoutes.tyreJobSheetForm,
                    arguments: {
                      'id': record.id,
                      'jobSheet': record,
                    },
                  );
                  if (result == true) {
                    controller.refreshList();
                  }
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
                const PopupMenuItem(
                  value: 'edit',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                      SizedBox(width: 8),
                      Text('Edit Form', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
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
            // Row 1: Driver Name | Badges inline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    record.driverName ?? '—',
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
                    CommonCardBadge.type(workshopText),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(record.status?['codeValue'] ?? 'DRAFT'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Location | Model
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
                  label: 'MODEL',
                  value: record.vehicleModelName ?? '—',
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 3: KM Readings (3 columns with dividers)
            CommonCardStatsRow(
              items: [
                CommonCardStatItem(
                  label: 'CURRENT KM',
                  value: record.kmReading != null
                      ? '${NumberFormat('#,##,###').format(record.kmReading)} km'
                      : '—',
                  alignment: CrossAxisAlignment.start,
                ),
                CommonCardStatItem(
                  label: 'PREVIOUS KM',
                  value: record.prevKmReading != null
                      ? '${NumberFormat('#,##,###').format(record.prevKmReading)} km'
                      : '—',
                  alignment: CrossAxisAlignment.center,
                ),
                CommonCardStatItem(
                  label: 'RUN KM',
                  value: record.kmRun != null
                      ? '${NumberFormat('#,##,###').format(record.kmRun)} km'
                      : '—',
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 4: Supervisor | Tyre Supervisor (with trailing chevron)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: CommonCardRow(
                    leftLabel: 'SUPERVISOR',
                    leftValue: supervisorCodeText.isNotEmpty
                        ? '$supervisorNameText $supervisorCodeText'
                        : supervisorNameText,
                    rightLabel: 'TYRE SUPERVISOR',
                    rightValue: tyreSupervisorCodeText.isNotEmpty
                        ? '$tyreSupervisorNameText $tyreSupervisorCodeText'
                        : tyreSupervisorNameText,
                    leftFlex: 3,
                    rightFlex: 2,
                    rightAlignRightColumn: true,
                    showDivider: false,
                    maxLines: 1,
                    valueFontSize: 12,
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: openDetails,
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
          ],
        ),
      );
    });
  }
}
