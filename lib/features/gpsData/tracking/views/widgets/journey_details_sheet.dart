import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import '../../models/live_tracking_model.dart';
import '../../models/journey_detail_model.dart';
import '../../controllers/tracking_controller.dart';
import 'tracking_date_picker_helper.dart';


void showJourneyDetailsSheet(Vehicle vehicle) {
  final trackingController = Get.find<TrackingController>();
  final RxString selectedTimeRange = 'Yesterday'.obs;
  final RxString activeSubFilter = 'All'.obs;
  final Rx<DateTime> customStartDate = DateTime(
    DateTime.now().year,
    DateTime.now().month - 1,
    DateTime.now().day,
    DateTime.now().hour,
    DateTime.now().minute,
    DateTime.now().second,
  ).obs;
  final Rx<DateTime> customEndDate = DateTime.now().obs;
  final isDark = Get.isDarkMode;

  String formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min:$s';
  }

  (String, String) getDateRange(String timeRange) {
    final now = DateTime.now();
    if (timeRange == 'Yesterday') {
      final y = now.subtract(const Duration(days: 1));
      final start = DateTime(y.year, y.month, y.day, 0, 0, 0);
      final end = DateTime(y.year, y.month, y.day, 23, 59, 59);
      return (formatDateTime(start), formatDateTime(end));
    } else if (timeRange == 'Last 24 Hours') {
      final start = now.subtract(const Duration(hours: 24));
      return (formatDateTime(start), formatDateTime(now));
    } else if (timeRange == 'Last Week') {
      final start = now.subtract(const Duration(days: 7));
      return (formatDateTime(start), formatDateTime(now));
    } else if (timeRange == 'Last Month') {
      final start = DateTime(now.year, now.month - 1, now.day, now.hour, now.minute, now.second);
      return (formatDateTime(start), formatDateTime(now));
    } else if (timeRange == 'Custom Range') {
      return (
        formatDateTime(customStartDate.value),
        formatDateTime(customEndDate.value),
      );
    }
    // Default: Yesterday
    final y = now.subtract(const Duration(days: 1));
    return (
      formatDateTime(DateTime(y.year, y.month, y.day, 0, 0, 0)),
      formatDateTime(DateTime(y.year, y.month, y.day, 23, 59, 59)),
    );
  }

  void loadJourneyData() {
    final range = getDateRange(selectedTimeRange.value);
    trackingController.fetchJourneyDetails(
      vehicleId: vehicle.id,
      vehicleNo: vehicle.vehicleNo,
      fromDate: range.$1,
      toDate: range.$2,
    );
  }

  // Initial fetch for default "Yesterday"
  loadJourneyData();

  Get.bottomSheet(
    Container(
      height: Get.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Drag handle indicator
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 40,
              height: 4.5,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Header: Title + Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Journey Details (${vehicle.vehicleNo})',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.refresh_rounded, color: isDark ? Colors.grey.shade400 : AppColors.primary, size: 22),
                      tooltip: 'Refresh',
                      onPressed: loadJourneyData,
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: Colors.grey.shade600, size: 22),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.8, color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),

          // Main scrollable content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Time Filter Dropdown
                  const Text(
                    'Time Filter',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, width: 1.2),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedTimeRange.value,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(12),
                        items: ['Yesterday', 'Last 24 Hours', 'Last Week', 'Last Month', 'Custom Range'].map((range) {
                          return DropdownMenuItem<String>(
                            value: range,
                            child: Text(
                              range,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          selectedTimeRange.value = val;
                          activeSubFilter.value = 'All';
                          loadJourneyData();
                        },
                      ),
                    ),
                  )),
                  Obx(() {
                    if (selectedTimeRange.value != 'Custom Range') {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildCustomDateField(
                              label: 'From',
                              date: customStartDate.value,
                              isDark: isDark,
                              onTap: () async {
                                final picked = await pickTrackingDateTime(
                                  Get.context!,
                                  customStartDate.value,
                                  DateTime.now().subtract(const Duration(days: 90)),
                                  customEndDate.value,
                                  isDark,
                                );
                                if (picked != null) {
                                  customStartDate.value = picked;
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildCustomDateField(
                              label: 'To',
                              date: customEndDate.value,
                              isDark: isDark,
                              onTap: () async {
                                final picked = await pickTrackingDateTime(
                                  Get.context!,
                                  customEndDate.value,
                                  customStartDate.value,
                                  DateTime.now(),
                                  isDark,
                                );
                                if (picked != null) {
                                  customEndDate.value = picked;
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              activeSubFilter.value = 'All';
                              loadJourneyData();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // 2. Loading State / Error State / Loaded Content
                  Obx(() {
                    if (trackingController.isJourneyLoading.value) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 60),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Fetching journey details...',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (trackingController.journeyErrorMessage.value.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline_rounded, color: Colors.red.shade400, size: 38),
                              const SizedBox(height: 10),
                              Text(
                                trackingController.journeyErrorMessage.value,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                onPressed: loadJourneyData,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text('Retry'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final data = trackingController.journeyData.value;
                    final summary = data?.summary ??
                        JourneySummary(
                          runningTime: '0h 0m',
                          stoppedTime: '0h 0m',
                          totalDistance: '0 KM',
                          alertCount: 0,
                          movementCount: 0,
                          stoppageCount: 0,
                        );
                    final allItems = data?.items ?? [];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary Cards row
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              _buildSummaryCard(
                                'Running Time',
                                summary.runningTime,
                                isDark ? Colors.blue.shade300 : Colors.blue.shade800,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'Total Distance',
                                summary.totalDistance,
                                isDark ? Colors.teal.shade300 : Colors.teal.shade800,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'Stopped Time',
                                summary.stoppedTime,
                                isDark ? Colors.red.shade300 : Colors.red.shade800,
                              ),
                              const SizedBox(width: 8),
                              _buildSummaryCard(
                                'Alerts',
                                '${summary.alertCount}',
                                isDark ? Colors.orange.shade300 : Colors.orange.shade800,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Sub-filter badges row
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              _buildFilterBadge('All', allItems.length, activeSubFilter, Colors.grey.shade600),
                              const SizedBox(width: 6),
                              _buildFilterBadge(
                                'Movement',
                                summary.movementCount > 0 ? summary.movementCount : allItems.where((e) => e.type == 'movement').length,
                                activeSubFilter,
                                Colors.teal,
                              ),
                              const SizedBox(width: 6),
                              _buildFilterBadge(
                                'Stoppages',
                                summary.stoppageCount > 0 ? summary.stoppageCount : allItems.where((e) => e.type == 'stoppage').length,
                                activeSubFilter,
                                Colors.red,
                              ),
                              const SizedBox(width: 6),
                              _buildFilterBadge(
                                'Alerts',
                                summary.alertCount > 0 ? summary.alertCount : allItems.where((e) => e.type == 'alert').length,
                                activeSubFilter,
                                Colors.orange,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Filtered Chronological Event Timeline
                        Obx(() {
                          final filter = activeSubFilter.value;
                          final filteredList = allItems.where((item) {
                            final itemType = item.type.toLowerCase().trim();
                            if (filter == 'All') return true;
                            if (filter == 'Movement') return itemType == 'movement' || itemType == 'running';
                            if (filter == 'Stoppages') return itemType == 'stoppage' || itemType == 'stopped';
                            if (filter == 'Alerts') return itemType == 'alert';
                            return true;
                          }).toList();

                            if (filteredList.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 50.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.route_outlined, size: 48, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                                      const SizedBox(height: 10),
                                      Text(
                                        'No itinerary records found for this range.',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            return Stack(
                              children: [
                                // Left vertical timeline connector line
                                Positioned(
                                  left: 20,
                                  top: 15,
                                  bottom: 15,
                                  child: Container(
                                    width: 1.5,
                                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                                  ),
                                ),

                                // Event Items Column
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filteredList.length,
                                  itemBuilder: (context, index) {
                                    final event = filteredList[index];
                                    final Color eventColor = event.type == 'movement'
                                        ? Colors.teal.shade700
                                        : event.type == 'stoppage'
                                            ? Colors.red.shade700
                                            : Colors.orange.shade700;

                                    final resolvedColor = isDark
                                        ? (event.type == 'movement'
                                            ? Colors.teal.shade300
                                            : event.type == 'stoppage'
                                                ? Colors.red.shade300
                                                : Colors.orange.shade300)
                                        : eventColor;

                                    final IconData eventIcon = event.type == 'movement'
                                        ? Icons.arrow_forward_rounded
                                        : event.type == 'stoppage'
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.notifications_rounded;

                                    final String metricBadge = event.distance.isNotEmpty
                                        ? event.distance
                                        : event.duration.isNotEmpty
                                            ? event.duration
                                            : (event.type == 'alert' ? 'Alert' : '');

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Left-anchored event type circle icon
                                          Container(
                                            margin: const EdgeInsets.only(right: 12, top: 4),
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: resolvedColor.withValues(alpha: 0.12),
                                              shape: BoxShape.circle,
                                              border: Border.all(color: resolvedColor.withValues(alpha: 0.25), width: 1.5),
                                            ),
                                            child: Center(
                                              child: Icon(
                                                eventIcon,
                                                size: 18,
                                                color: resolvedColor,
                                              ),
                                            ),
                                          ),

                                          // Event Details Card
                                          Expanded(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                              decoration: BoxDecoration(
                                                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                                borderRadius: BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.03),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                                border: Border.all(
                                                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  // Title + Metric Badge
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          event.title,
                                                          style: TextStyle(
                                                            fontSize: 13.5,
                                                            fontWeight: FontWeight.bold,
                                                            color: resolvedColor,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                      if (metricBadge.isNotEmpty)
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                          decoration: BoxDecoration(
                                                            color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade100,
                                                            borderRadius: BorderRadius.circular(8),
                                                          ),
                                                          child: Text(
                                                            metricBadge,
                                                            style: TextStyle(
                                                              fontSize: 10.5,
                                                              fontWeight: FontWeight.bold,
                                                              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 3),

                                                  // Subtitle / Description text
                                                  if (event.subtitle.isNotEmpty)
                                                    Text(
                                                      event.subtitle,
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),

                                                  // Location (if different from subtitle)
                                                  if (event.location.isNotEmpty && event.location != event.subtitle) ...[
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Icon(Icons.location_on_outlined, size: 12, color: isDark ? Colors.grey.shade500 : Colors.grey.shade500),
                                                        const SizedBox(width: 3),
                                                        Expanded(
                                                          child: Text(
                                                            event.location,
                                                            style: TextStyle(
                                                              fontSize: 10.5,
                                                              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                                                            ),
                                                            maxLines: 2,
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                  const SizedBox(height: 6),

                                                  // Timestamp
                                                  Row(
                                                    children: [
                                                      Icon(Icons.access_time_rounded, size: 12, color: isDark ? Colors.grey.shade500 : Colors.grey.shade400),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        event.timestamp,
                                                        style: TextStyle(
                                                          fontSize: 10.5,
                                                          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                        }),
                      ],
                    );
                  }),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}

Widget _buildSummaryCard(String label, String value, Color color) {
  final isDark = Get.isDarkMode;
  return Container(
    width: 110,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade100, width: 1.2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 6,
          offset: const Offset(0, 2),
        )
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.grey.shade400 : Colors.grey,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

Widget _buildFilterBadge(String label, int count, RxString activeFilter, Color themeColor) {
  final isDark = Get.isDarkMode;

  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => activeFilter.value = label,
    child: Obx(() {
      final bool isActive = activeFilter.value == label;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? themeColor.withValues(alpha: 0.15) : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? themeColor.withValues(alpha: 0.35) : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isActive ? themeColor : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isActive ? themeColor.withValues(alpha: 0.2) : (isDark ? const Color(0xFF0F172A) : Colors.grey.shade100),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isActive ? themeColor : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                ),
              ),
            ),
          ],
        ),
      );
    }),
  );
}

Widget _buildCustomDateField({
  required String label,
  required DateTime date,
  required bool isDark,
  required VoidCallback onTap,
}) {
  final dateStr = DateFormat('dd-MMM-yyyy').format(date);
  final timeStr = DateFormat('hh:mm a').format(date);
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(Icons.calendar_month_rounded, size: 16, color: AppColors.primary),
        ],
      ),
    ),
  );
}
