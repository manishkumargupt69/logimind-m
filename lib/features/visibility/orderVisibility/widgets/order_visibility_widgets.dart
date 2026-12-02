import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../common/widgets/visibility_common_widgets.dart';
import '../controllers/order_visibility_controller.dart';
import '../models/order_visibility_model.dart';

class OrderVisibilityFilterSection extends StatelessWidget {
  final OrderVisibilityController controller;

  const OrderVisibilityFilterSection({super.key, required this.controller});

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
        final mode = controller.searchType.value;
        final hasCustomer = controller.selectedCustomerId.value.isNotEmpty;

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: SearchableDropdown<String>(
                    label: "cn_tracking_search_by".tr,
                    hint: "cn_tracking_select_mode".tr,
                    value: mode,
                    items: [
                      SearchableDropdownItem(
                        value: 'Customer',
                        label: 'cn_tracking_customer'.tr,
                      ),
                      SearchableDropdownItem(
                        value: 'Booking',
                        label: 'cn_tracking_booking'.tr,
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.onSearchTypeChanged(val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPrimarySelectorForMode(mode),
                ),
              ],
            ),
            if (mode == 'Customer' && hasCustomer) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _buildBookingDropdownForCustomer(
                      controller.selectedCustomerId.value,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildPrimarySelectorForMode(String mode) {
    if (mode == 'Customer') {
      return LazyMockupSearchableDropdown<String>(
        label: "cn_tracking_customer".tr,
        hint: "cn_tracking_select_customer".tr,
        value: controller.selectedCustomerId.value.isEmpty
            ? null
            : controller.selectedCustomerId.value,
        selectedOptionData: controller.selectedCustomerId.value.isEmpty
            ? null
            : controller.selectedCustomerData,
        endpoint: controller.customerSearchEndpoint,
        payload: controller.customerSearchPayload,
        optionLabel: "nameCode",
        optionValue: "id",
        labelField: "nameCode",
        onChanged: (val) {},
        onOptionSelected: (data) {
          if (data != null) {
            controller.onCustomerSelected(
              data['id']?.toString(),
              Map<String, dynamic>.from(data),
            );
          } else {
            controller.onCustomerSelected(null, null);
          }
        },
      );
    } else {
      return LazyMockupSearchableDropdown<String>(
        label: "cn_tracking_booking".tr,
        hint: "cn_tracking_select_booking".tr,
        value: controller.selectedBookingId.value.isEmpty
            ? null
            : controller.selectedBookingId.value,
        selectedOptionData: controller.selectedBookingId.value.isEmpty
            ? null
            : controller.selectedBookingData,
        endpoint: controller.bookingSearchEndpoint,
        payload: controller.bookingSearchPayload,
        optionLabel: "bookingNo",
        optionValue: "bookingNo",
        labelField: "bookingNo",
        onChanged: (val) {},
        onOptionSelected: (data) {
          if (data != null) {
            controller.onBookingSelected(
              data['bookingNo']?.toString(),
              Map<String, dynamic>.from(data),
            );
          } else {
            controller.onBookingSelected(null, null);
          }
        },
      );
    }
  }

  Widget _buildBookingDropdownForCustomer(String customerId) {
    return LazyMockupSearchableDropdown<String>(
      label: "cn_tracking_booking".tr,
      hint: "cn_tracking_select_booking".tr,
      value: controller.selectedBookingId.value.isEmpty
          ? null
          : controller.selectedBookingId.value,
      selectedOptionData: controller.selectedBookingId.value.isEmpty
          ? null
          : controller.selectedBookingData,
      endpoint: controller.bookingSearchEndpoint,
      payload: controller.getBookingSearchPayloadForCustomer(customerId),
      optionLabel: "bookingNo",
      optionValue: "bookingNo",
      labelField: "bookingNo",
      onChanged: (val) {},
      onOptionSelected: (data) {
        if (data != null) {
          controller.onBookingSelected(
            data['bookingNo']?.toString(),
            Map<String, dynamic>.from(data),
          );
        } else {
          controller.onBookingSelected(null, null);
        }
      },
    );
  }
}

class OrderVisibilityTopBanner extends StatelessWidget {
  final OrderBookingBasicInfoModel info;

  const OrderVisibilityTopBanner({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final bookingNo = info.bookingNumber ?? '--';
    final customer = info.customerName?.trim() ?? '--';
    final consignor = info.consignorName ?? '--';
    final consignee = info.consigneeName ?? '--';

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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.assignment_outlined, size: 20, color: primaryColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${'cn_tracking_booking'.tr.toUpperCase()}: $bookingNo",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: isDark ? Colors.white : primaryColor,
                      ),
                    ),
                    if (customer != '--') ...[
                      const SizedBox(height: 2),
                      Text(
                        "${'cn_tracking_customer'.tr}: $customer",
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: getSecondaryTextColor(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          buildInfoRowGroup([
            infoItem(context, 'cn_tracking_consignor', consignor),
          ]),
          buildInfoRowGroup([
            infoItem(context, 'cn_tracking_consignee', consignee),
          ]),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStatChip(
                  context,
                  label: 'cn_tracking_total_packages'.tr,
                  value: info.totalPackages ?? "--",
                  icon: Icons.inventory_2_outlined,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatChip(
                  context,
                  label: 'cn_tracking_total_weight'.tr,
                  value: info.totalWeight ?? "--",
                  icon: Icons.scale_outlined,
                  color: Colors.amber.shade700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatChip(
                  context,
                  label: 'trip_tracking_total_cns'.tr,
                  value: info.totalCns ?? "--",
                  icon: Icons.local_shipping_outlined,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: getTextColor(context),
            ),
          ),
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

class OrderVisibilityMilestonesCard extends StatelessWidget {
  final List<OrderMilestoneEventModel>? events;
  final String? title;

  const OrderVisibilityMilestonesCard({
    super.key,
    required this.events,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    if (events == null || events!.isEmpty) return const SizedBox.shrink();
    return VisibilityMilestonesCard(
      title: title ?? 'order_visibility_booking_milestone_progression'.tr,
      items: events!.map((e) => MilestoneItemData(status: e.status, timeStamp: e.timeStamp)).toList(),
    );
  }
}

class OrderVisibilityCnCard extends GetView<OrderVisibilityController> {
  final OrderCnCardModel cnCard;

  const OrderVisibilityCnCard({super.key, required this.cnCard});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final cnNo = cnCard.heading ?? cnCard.basicInfo?.cnNumber ?? '--';
    final info = cnCard.basicInfo;
    final trips = cnCard.routeTrips;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.assignment_outlined, size: 18, color: primaryColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "CN: $cnNo",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: getTextColor(context),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => controller.navigateToCnTracking(cnNo),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'cn_tracking_track_cn'.tr,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 10, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: true,
              tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              visualDensity: VisualDensity.compact,
              title: Text(
                'cn_tracking_shipment_delivery_details'.tr,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: getSecondaryTextColor(context),
                ),
              ),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (info != null) ...[
                      buildInfoRowGroup([
                        infoItem(context, 'cn_tracking_total_packages', info.packageCount),
                        infoItem(context, 'cn_tracking_total_weight', info.totalWeight,
                            alignment: Alignment.centerRight),
                      ]),
                      if (info.consignorName != null)
                        buildInfoRowGroup([
                          infoItem(context, 'cn_tracking_consignor', info.consignorName),
                        ]),
                      if (info.consigneeName != null)
                        buildInfoRowGroup([
                          infoItem(context, 'cn_tracking_consignee', info.consigneeName),
                        ]),
                    ],
                    if (cnCard.milestoneEvents != null &&
                        cnCard.milestoneEvents!.isNotEmpty) ...[
                      const Divider(height: 16),
                      OrderVisibilityMilestonesCard(
                        events: cnCard.milestoneEvents,
                        title: 'cn_tracking_journey_tracking'.tr,
                      ),
                    ],
                    if (trips != null && trips.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'cn_tracking_branch_route_flow'.tr,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...trips.map((trip) => _buildTripCard(context, trip)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripCard(BuildContext context, OrderRouteTripModel trip) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final tripNo = trip.tripNumber ?? '--';
    final driver = trip.driverName ?? '--';
    final vehicle = trip.vehicleNumber ?? '--';
    final startHub = trip.startHub ?? '--';
    final endHub = trip.endHub ?? '--';

    final bool isValidTrip = trip.tripNumber != null &&
        trip.tripNumber!.isNotEmpty &&
        trip.tripNumber != '--';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: getCardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.directions_bus_outlined,
                      size: 16, color: primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    "${'cn_tracking_trip_no'.tr}: $tripNo",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: getTextColor(context),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: isValidTrip
                    ? () => controller.navigateToTripTracking(trip.tripNumber!)
                    : () {
                        showCommonDialog(
                          title: 'Notice',
                          message: 'Trip number is not available or pending for tracking.',
                          isError: false,
                        );
                      },
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Row(
                    children: [
                      Text(
                        isValidTrip ? 'trip_tracking_title'.tr : 'Unavailable',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isValidTrip ? primaryColor : getSecondaryTextColor(context),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        isValidTrip ? Icons.arrow_forward_ios_rounded : Icons.block_rounded,
                        size: 9,
                        color: isValidTrip ? primaryColor : getSecondaryTextColor(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 13, color: Colors.green),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  "$startHub  ➔  $endHub",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: getTextColor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          buildInfoRowGroup([
            infoItem(context, 'cn_tracking_driver', driver),
            infoItem(context, 'cn_tracking_vehicle_no', vehicle,
                alignment: Alignment.centerRight),
          ]),
          if (trip.segments != null && trip.segments!.isNotEmpty) ...[
            const Divider(height: 12),
            ...trip.segments!.map((seg) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Leg #${seg.sequence ?? 1}: ${seg.fromHub ?? ''} ➔ ${seg.toHub ?? ''}",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: getSecondaryTextColor(context),
                        ),
                      ),
                      if (seg.status != null)
                        CommonCardBadge.status(seg.status!),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
