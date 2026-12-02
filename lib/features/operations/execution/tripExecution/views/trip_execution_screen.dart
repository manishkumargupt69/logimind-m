import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import '../controllers/trip_execution_controller.dart';
import 'widgets/trip_execution_card.dart';
import 'widgets/trip_event_dialog.dart';

class TripExecutionScreen extends StatefulWidget {
  const TripExecutionScreen({super.key});

  @override
  State<TripExecutionScreen> createState() => _TripExecutionScreenState();
}

class _TripExecutionScreenState extends State<TripExecutionScreen> {
  final controller = Get.find<TripExecutionController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty || controller.showCancelled.value;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.tripList.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Trip Execution',
        subtitle: 'Total $count trips',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by trip#, vehicle, driver, customer...',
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
        body: Column(
          children: [
            // Status Chips & Cancelled toggle row
            _buildStatusFilterRow(theme),

            // Total Records Counter Bar
            _buildCounterBar(),

            // Main Trip List
            Expanded(child: _buildTripList()),
          ],
        ),
      );
    });
  }

  Widget _buildStatusFilterRow(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: theme.cardColor,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(() {
                final currentTab = controller.selectedStatusTab.value;
                final isCancelled = controller.showCancelled.value;

                return Row(
                  children: [
                    // Trip Event Button at the very first position
                    InkWell(
                      onTap: () => _onTripEventPressed(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_note_rounded,
                              size: 14,
                              color: Colors.black87,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Trip Event',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _buildTabChip('All', currentTab == 'All', () => controller.setStatusTab('All')),
                    const SizedBox(width: 8),
                    _buildTabChip('Started', currentTab == 'Started', () => controller.setStatusTab('Started')),
                    const SizedBox(width: 8),
                    _buildTabChip('Released', currentTab == 'Released', () => controller.setStatusTab('Released')),
                    const SizedBox(width: 12),
                    // Vertical divider
                    Container(height: 20, width: 1, color: const Color(0xFFCBD5E1)),
                    const SizedBox(width: 12),
                    // View Cancelled chip
                    InkWell(
                      onTap: () => controller.toggleCancelled(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCancelled ? Colors.red.shade50 : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isCancelled ? Colors.red.shade400 : const Color(0xFFE2E8F0),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isCancelled ? Icons.check_circle_rounded : Icons.cancel_outlined,
                              size: 14,
                              color: isCancelled ? Colors.red.shade700 : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Cancelled',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isCancelled ? Colors.red.shade700 : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  void _onTripEventPressed(BuildContext context) {
    if (controller.filteredTrips.length == 1) {
      Get.dialog(
        TripEventDialog(
          trip: controller.filteredTrips.first,
          onEventAdded: controller.refreshList,
        ),
      );
    } else if (controller.filteredTrips.isNotEmpty) {
      _showTripSelectionSheet(context);
    } else {
      Get.snackbar(
        'Trip Event',
        'No trips available to add an event.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void _showTripSelectionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Trip for Event',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.filteredTrips.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final trip = controller.filteredTrips[index];
                  final vehicle = trip.vehicleNumber ?? trip.vehicle?.vehicleNumber ?? 'No Vehicle';
                  return InkWell(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      Get.dialog(
                        TripEventDialog(
                          trip: trip,
                          onEventAdded: controller.refreshList,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.local_shipping_outlined,
                              color: Color(0xFFD97706),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  trip.tripNumber,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterBar() {
    return Obx(() {
      final count = controller.filteredTrips.length;
      final total = controller.totalRecords.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        color: Get.isDarkMode ? const Color(0xFF1E293B) : AppColors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Showing $count of $total trips',
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
            ),
            if (controller.isLoading.value)
              const SizedBox(
                height: 12,
                width: 12,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildTripList() {
    return CommonPagedListView<TripPlanningRecord>(
      controller: controller,
      items: controller.filteredTrips,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      emptyIcon: Icons.alt_route_rounded,
      emptyTitle: 'No Execution Trips Found',
      emptySubtitle: 'There are no trips matching your active filter criteria.',
      emptyAction: OutlinedButton.icon(
        onPressed: () {
          controller.searchQuery.value = '';
          controller.selectedStatusTab.value = 'All';
          controller.showCancelled.value = false;
          controller.resetFilters();
        },
        icon: const Icon(Icons.filter_alt_off, size: 18),
        label: const Text('Reset Filters'),
      ),
      itemBuilder: (context, trip, index) => TripExecutionCard(trip: trip),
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
          label: 'Customer Name',
          field: 'customerName',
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
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Started', 'Released', 'Completed'],
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Trip Number', value: 'tripNumber'),
        SortOption(label: 'Distance (KM)', value: 'routeKm'),
        SortOption(label: 'Vehicle Number', value: 'vehicle.vehicleNumber'),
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

  Widget _buildTabChip(String label, bool isSelected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? theme.primaryColor : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
