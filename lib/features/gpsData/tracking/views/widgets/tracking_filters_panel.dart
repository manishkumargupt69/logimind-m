import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/tracking_controller.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'vehicle_details_sheet.dart';
import 'filter_badges_row.dart';
import 'tracking_date_picker_helper.dart';

class TrackingFiltersPanel extends StatelessWidget {
  const TrackingFiltersPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TrackingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      // Hide filters completely when playback is active to declutter the screen!
      if (controller.isPlaybackActive.value) {
        return const SizedBox.shrink();
      }
      return Positioned(
        top: 12,
        left: 12,
        right: 12,
        child: SafeArea(
          child: Column(
            children: [
              // Expandable Dashboard Filter Card
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.97) : Colors.white.withValues(alpha: 0.97),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Search bar + panel collapse toggle
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                                  width: 1.0,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade50,
                                    child: Icon(
                                      Icons.search,
                                      color: isDark ? Colors.blueGrey.shade300 : Colors.blueGrey.shade700,
                                      size: 20,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 44,
                                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                                  ),
                                  Expanded(
                                    child: TextField(
                                      onChanged: (val) => controller.updateSearchQuery(val),
                                      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                                      decoration: InputDecoration(
                                        hintText: 'Search Vehicle No...',
                                        hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 13),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                        suffixIcon: controller.searchQuery.value.isNotEmpty
                                            ? IconButton(
                                          icon:  Icon(Icons.clear, size: 18, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                                          onPressed: () {
                                            controller.updateSearchQuery('');
                                            FocusScope.of(context).unfocus();
                                          },
                                        )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => controller.isPanelExpanded.value = !controller.isPanelExpanded.value,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    controller.isPanelExpanded.value
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Fleet & Filters',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // 1. Expandable advanced filter input fields (Only dropdowns & dates scroll!)
                      if (controller.isPanelExpanded.value) ...[
                        Divider(height: 12, color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                        const SizedBox(height: 4),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              // Customer Name Dropdown
                              _buildDropdownField(
                                context,
                                label: 'Customer Name',
                                value: controller.selectedCustomer.value,
                                items: controller.customerNames,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedCustomer.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // Owner Dropdown
                              _buildDropdownField(
                                context,
                                label: 'Owner',
                                value: controller.selectedOwner.value,
                                items: controller.ownerNames,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedOwner.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // GPS Provider Dropdown
                              _buildDropdownField(
                                context,
                                label: 'GPS Provider',
                                value: controller.selectedProvider.value,
                                items: controller.gpsProviders,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedProvider.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // GPS Status Dropdown
                              _buildDropdownField(
                                context,
                                label: 'GPS Status',
                                value: controller.selectedGpsFilter.value,
                                items: const ['All', 'GPS Active', 'No GPS'],
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedGpsFilter.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // Vehicle Status Dropdown
                              _buildDropdownField(
                                context,
                                label: 'Vehicle Status',
                                value: controller.selectedStatus.value,
                                items: controller.vehicleStatuses,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedStatus.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // Vehicle Segment Dropdown
                              _buildDropdownField(
                                context,
                                label: 'Vehicle Segment',
                                value: controller.selectedSegment.value,
                                items: controller.vehicleSegments,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedSegment.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // Fleet Traffic Dropdown
                              _buildDropdownField(
                                context,
                                label: 'Fleet Traffic',
                                value: controller.selectedTraffic.value,
                                items: controller.fleetTraffics,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectedTraffic.value = val;
                                    controller.applyFilters();
                                  }
                                },
                              ),
                              const SizedBox(width: 8),

                              // Start Date Picker
                              _buildDatePickerField(
                                context,
                                label: 'Start Date',
                                selectedDate: controller.startDate.value,
                                onDateSelected: (date) {
                                  controller.startDate.value = date;
                                  controller.applyFilters();
                                },
                              ),
                              const SizedBox(width: 8),

                              // End Date Picker
                              _buildDatePickerField(
                                context,
                                label: 'End Date',
                                selectedDate: controller.endDate.value,
                                onDateSelected: (date) {
                                  controller.endDate.value = date;
                                  controller.applyFilters();
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 2. Action Buttons Row (Anchored statically below input fields)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Reset / Clear Filters Action Button
                            OutlinedButton.icon(
                              icon: const Icon(Icons.filter_alt_off_rounded, size: 15, color: Colors.redAccent),
                              label: const Text('Reset', style: TextStyle(color: Colors.redAccent, fontSize: 11.5, fontWeight: FontWeight.bold)),
                              onPressed: () => controller.clearAllFilters(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.4), width: 1.2),
                                backgroundColor: Colors.redAccent.withValues(alpha: 0.05),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Apply Filters Search Button
                            ElevatedButton.icon(
                              icon: const Icon(Icons.search_rounded, size: 15, color: Colors.white),
                              label: const Text('Search', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                controller.applyFilters();
                                FocusScope.of(context).unfocus();
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                backgroundColor: AppColors.primary,
                                elevation: 0.5,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),


                      Divider(height: 16, color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),

                      // 3. Static Vehicle List View (Always visible by default!)
                      SizedBox(
                        height: controller.isPanelExpanded.value
                            ? MediaQuery.of(context).size.height * 0.28 // Shrinks slightly when inputs expand
                            : MediaQuery.of(context).size.height * 0.45, // Taller dynamic view when collapsed!
                        child: controller.filteredVehicles.isEmpty
                            ? Center(
                          child: Text(
                            'No matching vehicles found',
                            style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                          ),
                        )
                            : ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: controller.filteredVehicles.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                          ),
                          itemBuilder: (context, index) {
                            final vehicle = controller.filteredVehicles[index];
                            final statusColor = controller.getVehicleColor(vehicle);
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                              onTap: () {
                                controller.focusOnVehicle(vehicle);
                                controller.isPanelExpanded.value = false; // collapse filters on select
                                showVehicleDetailsSheet(context, vehicle);
                              },
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: statusColor.withValues(alpha: 0.1),
                                child: Icon(Icons.local_shipping, color: statusColor, size: 16),
                              ),
                              title: Text(
                                vehicle.vehicleNo,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                vehicle.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${vehicle.speed.toStringAsFixed(0)} km/h',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    vehicle.ignition ? 'ON' : 'OFF',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: vehicle.ignition ? Colors.green : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Horizontal count filters
              const FilterBadgesRow(),
            ],
          ),
        ),
      );
    });


  }

  Widget _buildDropdownField(
      BuildContext context, {
        required String label,
        required String value,
        required List<String> items,
        required ValueChanged<String?> onChanged,
        bool isFullWidth = false,
      }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeValue = items.contains(value) ? value : 'All';

    Widget dropdownChild = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: safeValue,
              isDense: true,
              isExpanded: isFullWidth,
              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              style: TextStyle(
                fontSize: 11.5,
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: dropdownChild,
      );
    }
    return dropdownChild;
  }

  Widget _buildDatePickerField(
      BuildContext context, {
        required String label,
        required DateTime? selectedDate,
        required ValueChanged<DateTime?> onDateSelected,
      }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayStr = selectedDate != null
        ? "${selectedDate.day.toString().padLeft(2, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.year}"
        : 'dd-mm-yyyy';

    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (ctx, child) => trackingDatePickerTheme(ctx, child, isDark),
        );
        if (date != null) {
          onDateSelected(date);
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 125,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Expanded to allow the text to size dynamically
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8.5,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayStr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: selectedDate != null
                          ? (isDark ? Colors.white : Colors.black)
                          : (isDark ? Colors.grey.shade500 : Colors.grey.shade500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.calendar_today_rounded,
              size: 14,
              color: isDark ? Colors.blueGrey.shade300 : Colors.blueGrey.shade600,
            ),
          ],
        ),
      ),
    );
  }
}
