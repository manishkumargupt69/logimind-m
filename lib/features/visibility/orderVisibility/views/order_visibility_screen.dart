import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../common/widgets/visibility_common_widgets.dart';
import '../controllers/order_visibility_controller.dart';
import '../widgets/order_visibility_widgets.dart';

class OrderVisibilityScreen extends GetView<OrderVisibilityController> {
  const OrderVisibilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    if (args != null) {
      final bNo = (args is Map ? (args['bookingNumber'] ?? args['bookingNo'] ?? args['id']) : args)?.toString();
      if (bNo != null && bNo.isNotEmpty && (controller.selectedBookingId.value != bNo || controller.orderTrackingDetails.value == null)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.handleArguments(args);
        });
      }
    }

    return CommonModulePage(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      title: 'order_visibility_title'.tr,
      subtitleWidget: Obx(() {
        final details = controller.orderTrackingDetails.value;
        if (details == null) {
          return Text(
            'order_visibility_select_criteria'.tr,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).appBarTheme.foregroundColor?.withValues(alpha: 0.85) ?? Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          );
        }
        return Text(
          "${'cn_tracking_booking'.tr}: ${details.bookingBasicInfo?.bookingNumber ?? '--'}",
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
        if (controller.selectedBookingId.value.isNotEmpty) {
          final bNo = controller.selectedBookingData['bookingNo']?.toString() ??
              controller.selectedBookingData['bookingNumber']?.toString() ??
              controller.selectedBookingId.value;
          await controller.fetchOrderTrackingDetails(bNo, isRefresh: true);
        }
      },
      body: Column(
        children: [
          OrderVisibilityFilterSection(controller: controller),
          Expanded(
            child: Obx(() {
              final isBookingSelected =
                  controller.selectedBookingId.value.isNotEmpty;
              final isLoading = controller.isLoading.value;
              final errorMessage = controller.errorMessage.value;
              final details = controller.orderTrackingDetails.value;

              if (isLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(
                        'order_visibility_fetching_details'.tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: getSecondaryTextColor(context),
                        ),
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
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 56,
                          color: Colors.redAccent,
                        ),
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
                            final bNo = controller.selectedBookingData['bookingNo']?.toString() ??
                                controller.selectedBookingData['bookingNumber']?.toString() ??
                                controller.selectedBookingId.value;
                            controller.fetchOrderTrackingDetails(bNo);
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text('cn_tracking_retry'.tr),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!isBookingSelected) {
                return CnTrackingEmptyState(
                  icon: Icons.assignment_outlined,
                  message: 'order_visibility_select_booking'.tr,
                );
              }

              if (details == null) {
                return CnTrackingEmptyState(
                  icon: Icons.assignment_late_outlined,
                  message: 'order_visibility_no_details'.tr,
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  if (controller.selectedBookingId.value.isNotEmpty) {
                    final bNo = controller.selectedBookingData['bookingNo']?.toString() ??
                        controller.selectedBookingData['bookingNumber']?.toString() ??
                        controller.selectedBookingId.value;
                    await controller.fetchOrderTrackingDetails(bNo, isRefresh: true);
                  }
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (details.bookingBasicInfo != null) ...[
                        OrderVisibilityTopBanner(
                            info: details.bookingBasicInfo!),
                      ],
                      if (details.bookingMilestoneEvents != null &&
                          details.bookingMilestoneEvents!.isNotEmpty) ...[
                        OrderVisibilityMilestonesCard(
                          events: details.bookingMilestoneEvents!,
                          title: 'order_visibility_booking_milestone_progression'.tr,
                        ),
                      ],
                      if (details.cnCards != null &&
                          details.cnCards!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        buildSectionWrapper(
                          context,
                          "${'cn_tracking_cn_number'.tr} & ${'cn_tracking_current_movement'.tr} (${details.cnCards!.length})",
                          Icons.local_shipping_outlined,
                          details.cnCards!.map((cnCard) =>
                              OrderVisibilityCnCard(cnCard: cnCard)).toList(),
                          initiallyExpanded: true,
                        ),
                      ],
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
