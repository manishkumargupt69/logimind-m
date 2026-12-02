import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/trip_management_controller.dart';
import '../models/trip_management_model.dart';
import 'widgets/trip_management_card.dart';

class TripManagementScreen extends GetView<TripManagementController> {
  const TripManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final searchActive = controller.searchQuery.value.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty &&
          controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty ||
          controller.selectedStatusTab.value != 'All';
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.items.length;

      return CommonModulePage(
        backgroundColor: isDark ? AppColors.black : AppColors.white,
        title: 'Trip Management',
        subtitle: 'Total $count records',
        showSearch: true,
        isSearchActive: searchActive,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.refreshList();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by trip#, vehicle, driver, route...',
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
        body: Column(
          children: [
            // Status Filter Tabs
            _buildStatusTabs(context),

            // Paginated List
            Expanded(
              child: CommonPagedListView<TripManagementModel>(
                controller: controller,
                items: controller.searchQuery.value.isEmpty
                    ? null
                    : controller.filteredList,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 80),
                emptyIcon: Icons.local_shipping_outlined,
                emptyTitle: 'No Trips Found',
                emptySubtitle: searchActive || isFilterSortActive
                    ? 'Try adjusting your search query or active filters.'
                    : 'No trip records available at this moment.',
                emptyAction: searchActive || isFilterSortActive
                    ? OutlinedButton.icon(
                        icon: const Icon(Icons.clear_all_rounded, size: 16),
                        onPressed: controller.resetFilters,
                        label: const Text('Reset All Filters'),
                      )
                    : null,
                itemBuilder: (context, trip, index) =>
                    TripManagementCard(trip: trip),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatusTabs(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: controller.statusTabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = controller.statusTabs[index];
          return Obx(() {
            final isSelected = controller.selectedStatusTab.value == tab;

            return ChoiceChip(
              label: Text(tab),
              selected: isSelected,
              onSelected: (_) => controller.onStatusTabChanged(tab),
              showCheckmark: false,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.grey.shade300 : const Color(0xFF475569)),
              ),
              selectedColor: theme.primaryColor,
              backgroundColor: isDark
                  ? const Color(0xFF1E293B)
                  : const Color(0xFFF1F5F9),
              side: BorderSide(
                color: isSelected
                    ? theme.primaryColor
                    : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
            );
          });
        },
      ),
    );
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Trip Number',
          field: 'tripNumber',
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
          label: 'Source',
          field: 'source',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Destination',
          field: 'destination',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Route Name',
          field: 'routeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Customer Name',
          field: 'customer.name',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Created', 'Started', 'Released', 'Ended', 'Cancelled'],
        ),
        FilterColumn(
          label: 'Load Status',
          field: 'loadStatus',
          type: ColumnDataType.dropdown,
          options: ['EMPTY', 'LOADED'],
        ),
        FilterColumn(
          label: 'Ownership Type',
          field: 'ownershipType',
          type: ColumnDataType.dropdown,
          options: ['Own', 'Market', 'Attached'],
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Trip Number', value: 'tripNumber'),
        SortOption(label: 'Route Distance (KM)', value: 'routeKm'),
        SortOption(label: 'Total Weight', value: 'totalWeight'),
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
