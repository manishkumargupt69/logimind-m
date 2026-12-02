import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import '../controllers/cn_tracking_controller.dart';
import '../../common/widgets/visibility_common_widgets.dart';
import '../widgets/cn_tracking_details_sections.dart';
import '../widgets/cn_tracking_filter_section.dart';
import '../widgets/cn_tracking_route_flow_card.dart';

class CnTrackingScreen extends GetView<CnTrackingController> {
  const CnTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonModulePage(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      title: 'cn_tracking_title'.tr,
      subtitleWidget: Obx(() {
        final details = controller.cnTrackingDetails.value;
        if (details == null) {
          return Text(
            'cn_tracking_select_criteria'.tr,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).appBarTheme.foregroundColor?.withValues(alpha: 0.85) ?? Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          );
        }
        return Text(
          "CN: ${details.cn?.cnNumber ?? '--'}",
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
        if (controller.selectedGcId.value.isNotEmpty) {
          final cnNum = controller.selectedGcData['gcNumber']?.toString() ??
              controller.selectedGcData['cnNumber']?.toString() ??
              controller.selectedGcId.value;
          await controller.fetchCnTrackingDetails(cnNum, isRefresh: true);
        }
      },
      body: Column(
        children: [
          CnTrackingFilterSection(controller: controller),
          Expanded(
            child: Obx(() {
              final isGcSelected = controller.selectedGcId.value.isNotEmpty;
              final isLoading = controller.isLoading.value;
              final errorMessage = controller.errorMessage.value;
              final details = controller.cnTrackingDetails.value;

              if (isLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(
                        'cn_tracking_fetching_details'.tr,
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
                            final cnNum = controller.selectedGcData['gcNumber']?.toString() ??
                                controller.selectedGcData['cnNumber']?.toString() ??
                                controller.selectedGcId.value;
                            controller.fetchCnTrackingDetails(cnNum);
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text('cn_tracking_retry'.tr),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!isGcSelected) {
                return CnTrackingEmptyState(
                  icon: Icons.local_shipping_outlined,
                  message: 'cn_tracking_select_cn'.tr,
                );
              }

              if (details == null) {
                return CnTrackingEmptyState(
                  icon: Icons.assignment_late_outlined,
                  message: 'cn_tracking_no_details'.tr,
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  if (controller.selectedGcId.value.isNotEmpty) {
                    final cnNum = controller.selectedGcData['gcNumber']?.toString() ??
                        controller.selectedGcData['cnNumber']?.toString() ??
                        controller.selectedGcId.value;
                    await controller.fetchCnTrackingDetails(cnNum, isRefresh: true);
                  }
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (details.cn != null) ...[
                        CnTrackingTopBanner(cn: details.cn!),
                        const SizedBox(height: 12),
                      ],
                      if (details.route != null)
                        CnTrackingRouteFlowCard(route: details.route!),
                      CnTrackingJourneyTimelineCard(journey: details.journey),
                      if (details.currentMovement != null)
                        CnTrackingCurrentMovementCard(movement: details.currentMovement!),
                      CnTrackingShipmentDeliveryCard(
                        shipment: details.shipment,
                        delivery: details.delivery,
                      ),
                      CnTrackingArticlesSection(articles: details.articles),
                      CnTrackingDocumentsSection(documents: details.documents),
                      CnTrackingSupportCard(support: details.support),
                      if (details.lastUpdated != null && details.lastUpdated!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          child: Center(
                            child: Text(
                              "${'cn_tracking_last_updated'.tr}: ${FormattingUtils.formatDateString(details.lastUpdated) ?? details.lastUpdated}",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: getSecondaryTextColor(context),
                              ),
                            ),
                          ),
                        ),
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
