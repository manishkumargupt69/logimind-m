import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../common/widgets/visibility_common_widgets.dart';
import '../controllers/trip_tracking_controller.dart';
import '../models/trip_tracking_model.dart';

class TripTrackingFilterSection extends StatelessWidget {
  final TripTrackingController controller;

  const TripTrackingFilterSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(() {
        return LazyMockupSearchableDropdown<String>(
          label: 'cn_tracking_trip_no'.tr,
          hint: 'cn_tracking_select_trip'.tr,
          value: controller.selectedTripId.value.isEmpty
              ? null
              : controller.selectedTripId.value,
          selectedOptionData: controller.selectedTripData.isEmpty
              ? null
              : controller.selectedTripData,
          endpoint: controller.tripSearchEndpoint,
          payload: controller.tripSearchPayload,
          optionLabel: "tripNumber",
          optionValue: "tripNumber",
          labelField: "tripNumber",
          onChanged: (val) {},
          onOptionSelected: (data) {
            if (data != null) {
              controller.onTripSelected(
                data['tripNumber']?.toString(),
                Map<String, dynamic>.from(data),
              );
            } else {
              controller.onTripSelected(null, null);
            }
          },
        );
      }),
    );
  }
}

class TripTrackingBasicInfoCard extends StatelessWidget {
  final TripTrackingBasicInfoModel info;

  const TripTrackingBasicInfoCard({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final tripNo = info.tripNumber ?? '--';
    final vehicleNo = info.vehicleNumber ?? '--';
    final driver = info.driverName ?? '--';
    final route = info.routeInfo ?? '--';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: getCardBorderColor(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.directions_bus_rounded,
                          size: 20, color: primaryColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${'cn_tracking_trip_no'.tr}: $tripNo",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : primaryColor,
                            ),
                          ),
                          if (route != '--') ...[
                            const SizedBox(height: 2),
                            Text(
                              route,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: getSecondaryTextColor(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          buildInfoRowGroup([
            infoItem(context, 'cn_tracking_vehicle_no', vehicleNo),
            infoItem(context, 'cn_tracking_driver', driver, alignment: Alignment.centerRight),
          ]),
        ],
      ),
    );
  }
}

class TripTrackingStatsCard extends StatelessWidget {
  final TripTrackingBasicInfoModel info;

  const TripTrackingStatsCard({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: _buildStatTile(
              context,
              label: 'cn_tracking_total_weight'.tr,
              value: info.totalWeight ?? "--",
              icon: Icons.scale_outlined,
              iconColor: Colors.amber.shade700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatTile(
              context,
              label: 'cn_tracking_total_packages'.tr,
              value: info.packageCount ?? "--",
              icon: Icons.inventory_2_outlined,
              iconColor: Colors.blue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatTile(
              context,
              label: 'trip_tracking_total_cns'.tr,
              value: info.totalCns ?? "--",
              icon: Icons.assignment_outlined,
              iconColor: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatTile(
              context,
              label: 'DEPS',
              value: info.depsCount?.toString() ?? "0",
              icon: Icons.report_problem_outlined,
              iconColor: Colors.deepOrange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: getCardBorderColor(context)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: getTextColor(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: getSecondaryTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class TripTrackingAssociatedRecordsCard extends GetView<TripTrackingController> {
  final TripTrackingBasicInfoModel info;

  const TripTrackingAssociatedRecordsCard({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final hasBookings = info.bookingNumbers != null && info.bookingNumbers!.isNotEmpty;
    final hasCns = info.cnNumbers != null && info.cnNumbers!.isNotEmpty;
    final hasFcas = info.fcaNumbers != null && info.fcaNumbers!.isNotEmpty;

    if (!hasBookings && !hasCns && !hasFcas) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return buildSectionWrapper(
      context,
      'trip_tracking_associated_records'.tr,
      Icons.folder_shared_outlined,
      [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasCns) ...[
                Text(
                  'trip_tracking_cns_tap_track'.tr,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: getSecondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: info.cnNumbers!.map((cnNo) {
                    return InkWell(
                      onTap: () => controller.navigateToCnTracking(cnNo),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_shipping_outlined, size: 13, color: primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              cnNo,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              if (hasBookings) ...[
                Text(
                  'trip_tracking_bookings_tap_track'.tr,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: getSecondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: info.bookingNumbers!.map((bNo) {
                    return InkWell(
                      onTap: () => controller.navigateToOrderVisibility(bNo),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.assignment_outlined, size: 13, color: Colors.blue),
                            const SizedBox(width: 4),
                            Text(
                              bNo,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (hasFcas) const SizedBox(height: 12),
              ],
              if (hasFcas) ...[
                Text(
                  'trip_tracking_fca_numbers'.tr,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: getSecondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: info.fcaNumbers!.map((fca) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        fca,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
      initiallyExpanded: true,
    );
  }
}

class TripTrackingMilestonesCard extends StatelessWidget {
  final List<TripTrackingMilestoneEventModel>? events;

  const TripTrackingMilestonesCard({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    if (events == null || events!.isEmpty) return const SizedBox.shrink();
    return VisibilityMilestonesCard(
      title: 'trip_tracking_milestones'.tr,
      items: events!.map((e) => MilestoneItemData(status: e.status, timeStamp: e.timeStamp)).toList(),
    );
  }
}
