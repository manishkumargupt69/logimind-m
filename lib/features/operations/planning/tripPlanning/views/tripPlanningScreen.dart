import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/tripPlanningController.dart';
import '../models/tripPlanningModels.dart';
import 'widgets/tripPlanningCard.dart';
import 'widgets/empty_trip_dialog.dart';
import 'widgets/trip_action_dialogs.dart';
import 'bid_response_screen.dart';
import 'package:transportation/core/widgets/widgets.dart';

class TripPlanningScreen extends GetView<TripPlanningController> {
  const TripPlanningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isSelectedMode = controller.selectedTripId.value.isNotEmpty;
      final selTrip = controller.selectedTrip.value;

      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty || controller.showCancelled.value;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.tripList.length;

      final showCancelled = controller.showCancelled.value;

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (controller.selectedTripId.value.isNotEmpty) {
            controller.selectedTripId.value = '';
            controller.selectedTrip.value = null;
          } else if (controller.isSearchVisible.value) {
            controller.isSearchVisible.value = false;
            controller.searchQuery.value = '';
          } else {
            Get.back();
          }
        },
        child: CommonModulePage(
          backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
          leading: isSelectedMode
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: 'Clear selection',
                  onPressed: () {
                    controller.selectedTripId.value = '';
                    controller.selectedTrip.value = null;
                  },
                )
              : null,
          title: isSelectedMode ? '1 Selected' : 'Trip Planning',
          subtitle: isSelectedMode ? null : 'Total $count trips',
          customAppBarActions: isSelectedMode && selTrip != null
              ? [
                  IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                    tooltip: 'Bid Response',
                    onPressed: () => Get.to(() => BidResponseScreen(trip: selTrip)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    tooltip: 'Release Trip',
                    onPressed: () => ReleaseTripDialog.show(context, selTrip),
                  ),
                  IconButton(
                    icon: const Icon(Icons.account_tree_outlined, color: Colors.white),
                    tooltip: 'Resource Allocation',
                    onPressed: () => Get.toNamed(AppRoutes.resourceAllocation, arguments: selTrip),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    tooltip: 'More actions',
                    onSelected: (val) {
                      if (val == 'start') _showStartTripDialog(context, selTrip);
                      if (val == 'end') _showEndTripDialog(context, selTrip);
                      if (val == 'cancel') _showCancelTripDialog(context, selTrip);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'start',
                        height: 38,
                        child: Row(
                          children: [
                            Icon(Icons.play_arrow_outlined, size: 16, color: Color(0xFF10B981)),
                            SizedBox(width: 8),
                            Text('Start Trip', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'end',
                        height: 38,
                        child: Row(
                          children: [
                            Icon(Icons.stop_outlined, size: 16, color: Color(0xFFEF4444)),
                            SizedBox(width: 8),
                            Text('End Trip', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'cancel',
                        height: 38,
                        child: Row(
                          children: [
                            Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFDC2626)),
                            SizedBox(width: 8),
                            Text('Cancel Trip', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                ]
              : null,
          showSearch: !isSelectedMode,
          isSearchOpen: controller.isSearchVisible.value,
          isSearchActive: controller.isSearchVisible.value || controller.searchQuery.value.isNotEmpty,
          onSearchToggle: () {
            final nowOpen = !controller.isSearchVisible.value;
            controller.isSearchVisible.value = nowOpen;
            if (!nowOpen) {
              controller.searchQuery.value = '';
            }
          },
          onSearchClosed: () {
            controller.isSearchVisible.value = false;
            controller.searchQuery.value = '';
          },
          searchBar: CommonSearchBar(
            hintText: 'Search by Trip, Vehicle, Driver, Route...',
            initialValue: controller.searchQuery.value,
            onSearch: (val) {
              controller.searchQuery.value = val;
            },
            onClear: () {
              controller.searchQuery.value = '';
            },
          ),
          searchTrailing: null,
          showFilterSort: !isSelectedMode,
          isFilterSortActive: isFilterSortActive,
          onFilterSortPressed: () => _showFilterSortSheet(context),
          showRefresh: !isSelectedMode,
          onRefresh: controller.refreshList,
          floatingActionButton: GradientFloatingActionButton(
            label: 'Plan Job',
            onTap: () => Get.toNamed(AppRoutes.tripPlanningForm),
          ),
          body: Obx(() {
            final isSearchOpen = controller.isSearchVisible.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Action Buttons (Left-Aligned, visible only when search is closed)
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child: (!isSearchOpen && !isSelectedMode)
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              // 1. Cancelled toggle button with icon & text
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    controller.showCancelled.value = !showCancelled;
                                    controller.fetchTrips(reset: true);
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: showCancelled
                                          ? (Get.isDarkMode ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2))
                                          : (Get.isDarkMode ? const Color(0xFF1E293B) : Colors.white),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: showCancelled
                                            ? const Color(0xFFEF4444)
                                            : (Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                        width: 1.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (showCancelled ? Colors.red : Colors.black).withValues(alpha: showCancelled ? 0.15 : 0.04),
                                          offset: const Offset(0, 1.5),
                                          blurRadius: 3,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          showCancelled ? Icons.check_circle_rounded : Icons.cancel_outlined,
                                          size: 15,
                                          color: showCancelled
                                              ? const Color(0xFFDC2626)
                                              : (Get.isDarkMode ? Colors.white70 : const Color(0xFF64748B)),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          'Cancelled',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: showCancelled ? FontWeight.w700 : FontWeight.w600,
                                            color: showCancelled
                                                ? const Color(0xFFDC2626)
                                                : (Get.isDarkMode ? Colors.white70 : const Color(0xFF475569)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // 2. Add Empty Trip Button with icon & text
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (context) => const EmptyTripDialog(),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(horizontal: 11),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          theme.primaryColor,
                                          theme.primaryColor.withValues(alpha: 0.88),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: theme.primaryColor.withValues(alpha: 0.28),
                                          offset: const Offset(0, 2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.local_shipping_outlined,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Empty Trip',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity, height: 0),
                ),

                // Main Content List
                Expanded(
                  child: CommonPagedListView<TripPlanningRecord>(
                    controller: controller,
                    items: controller.filteredTripList,
                    emptyTitle: 'No Trip Planning records found',
                    emptySubtitle: controller.errorMessage.value.isEmpty
                        ? 'Try searching another keyword or clear filters.'
                        : controller.errorMessage.value,
                    itemBuilder: (context, trip, index) => TripPlanningCard(trip: trip),
                  ),
                ),
              ],
            );
          }),
        ),
      );
    });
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
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: [
            'Created',
            'Submitted',
            'Allocated',
            'Quotation Received',
            'Started',
            'Closed',
            'Ended',
            'Released',
            'Cancelled'
          ],
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Trip Number', value: 'tripNumber'),
        SortOption(label: 'Distance', value: 'routeKm'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.fetchTrips(reset: true);
    }
  }

  void _showStartTripDialog(BuildContext context, TripPlanningRecord trip) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StartTripDialog(trip: trip),
    );
  }

  void _showEndTripDialog(BuildContext context, TripPlanningRecord trip) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EndTripDialog(trip: trip),
    );
  }

  void _showCancelTripDialog(BuildContext context, TripPlanningRecord trip) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CancelTripDialog(trip: trip),
    );
  }
}