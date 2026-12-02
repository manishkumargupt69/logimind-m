import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../common/widgets/visibility_common_widgets.dart';
import '../controllers/trip_tracking_controller.dart';
import '../widgets/trip_tracking_widgets.dart';

class TripTrackingScreen extends GetView<TripTrackingController> {
  const TripTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonModulePage(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      title: 'trip_tracking_title'.tr,
      subtitleWidget: Obx(() {
        final details = controller.tripTrackingDetails.value;
        if (details == null) {
          return Text(
            'trip_tracking_select_trip'.tr,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).appBarTheme.foregroundColor?.withValues(alpha: 0.85) ?? Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          );
        }
        return Text(
          "${'cn_tracking_trip_no'.tr}: ${details.basicInfo?.tripNumber ?? '--'}",
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).appBarTheme.foregroundColor?.withValues(alpha: 0.85) ?? Colors.white70,
            fontWeight: FontWeight.w400,
          ),
        );
      }),
      showBackButton: true,
      onBackPressed: () => Get.back(),
      showSearch: false,
      showRefresh: true,
      onRefresh: () async {
        if (controller.selectedTripId.value.isNotEmpty) {
          final tripNum = controller.selectedTripData['tripNumber']?.toString() ??
              controller.selectedTripId.value;
          await controller.fetchTripTrackingDetails(tripNum, isRefresh: true);
        }
      },
      body: Column(
        children: [
          TripTrackingFilterSection(controller: controller),
          Expanded(
            child: Obx(() {
              final isTripSelected = controller.selectedTripId.value.isNotEmpty;
              final isLoading = controller.isLoading.value;
              final errorMessage = controller.errorMessage.value;
              final details = controller.tripTrackingDetails.value;

              if (isLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(
                        'trip_tracking_fetching_details'.tr,
                        style: TextStyle(fontSize: 12, color: getSecondaryTextColor(context)),
                      ),
                    ],
                  ),
                );
              }

              if (errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 56, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: getSecondaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            final tripNum = controller.selectedTripData['tripNumber']?.toString() ??
                                controller.selectedTripId.value;
                            controller.fetchTripTrackingDetails(tripNum);
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text('trip_tracking_retry'.tr),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!isTripSelected) {
                return CnTrackingEmptyState(
                  icon: Icons.directions_bus_outlined,
                  message: 'trip_tracking_select_tracking'.tr,
                );
              }

              if (details == null) {
                return CnTrackingEmptyState(
                  icon: Icons.assignment_late_outlined,
                  message: 'trip_tracking_no_details'.tr,
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  if (controller.selectedTripId.value.isNotEmpty) {
                    final tripNum = controller.selectedTripData['tripNumber']?.toString() ??
                        controller.selectedTripId.value;
                    await controller.fetchTripTrackingDetails(tripNum, isRefresh: true);
                  }
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (details.basicInfo != null) ...[
                        TripTrackingBasicInfoCard(info: details.basicInfo!),
                        TripTrackingStatsCard(info: details.basicInfo!),
                        TripTrackingAssociatedRecordsCard(info: details.basicInfo!),
                      ],
                      TripTrackingMilestonesCard(events: details.milestoneEvents),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
