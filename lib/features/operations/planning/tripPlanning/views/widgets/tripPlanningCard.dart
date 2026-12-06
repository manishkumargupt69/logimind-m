import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../../models/tripPlanningModels.dart';
import '../tripPlanningDetailsScreen.dart';
import '../bid_response_screen.dart';
import '../../controllers/tripPlanningController.dart';
import 'trip_action_dialogs.dart';

class TripPlanningCard extends StatelessWidget {
  final TripPlanningRecord trip;
  const TripPlanningCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<TripPlanningController>();
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    // Primary ID / Vehicle Number
    final vehicleNo = (trip.vehicleNumber != null &&
            trip.vehicleNumber!.trim().isNotEmpty &&
            trip.vehicleNumber != 'null')
        ? trip.vehicleNumber!.trim()
        : (trip.vehicle?.vehicleNumber != null &&
                trip.vehicle!.vehicleNumber!.trim().isNotEmpty)
            ? trip.vehicle!.vehicleNumber!.trim()
            : 'No Vehicle';

    // Format Date
    String formattedDate = '';
    try {
      final dateStr = trip.createdAt ?? trip.startDate;
      if (dateStr != null && dateStr.isNotEmpty) {
        final parsed = DateTime.parse(dateStr);
        formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedDate = trip.createdAt ?? trip.startDate ?? '';
    }

    // Driver Name
    final driverText = (trip.driverName != null &&
            trip.driverName!.trim().isNotEmpty &&
            trip.driverName != 'null')
        ? trip.driverName!.trim()
        : (trip.driver?.nameCode != null &&
                trip.driver!.nameCode!.trim().isNotEmpty)
            ? trip.driver!.nameCode!.trim()
            : 'Driver: Unassigned';

    // Route Text (Origin → Destination)
    final routeText = '${trip.source} → ${trip.destination}';

    // Vehicle Type Text
    final vehicleTypeText = (trip.vehicleType?.vehicleType != null &&
            trip.vehicleType!.vehicleType!.trim().isNotEmpty)
        ? trip.vehicleType!.vehicleType!.trim()
        : '—';

    // Ownership / Mode Text
    final ownershipText = (trip.ownershipType != null &&
            trip.ownershipType!.trim().isNotEmpty &&
            trip.ownershipType != 'null')
        ? trip.ownershipType!.trim()
        : (trip.mode != null && trip.mode!.trim().isNotEmpty)
            ? trip.mode!.trim()
            : 'OWN';

    // Status Text
    final statusText = trip.status?.codeValue ?? 'CREATED';
    final isCancelled = statusText.toUpperCase() == 'CANCELLED';
    final isReleased = statusText.toUpperCase() == 'RELEASED';

    // Customer Name
    final customerText = (trip.customerName != null &&
            trip.customerName!.trim().isNotEmpty &&
            trip.customerName != 'null')
        ? trip.customerName!.trim()
        : '—';

    // Load Status Text
    final loadStatusText = (trip.loadStatus != null &&
            trip.loadStatus!.trim().isNotEmpty &&
            trip.loadStatus != 'null')
        ? trip.loadStatus!.trim()
        : 'LOADED';

    void openDetails() {
      Get.to(
        () => TripPlanningDetailsScreen(
          trip: trip,
          appBarTitle: 'Trip Planning Details',
          category: 'SHIPMENT REFERENCE',
        ),
        arguments: {
          'trip': trip,
          'appBarTitle': 'Trip Planning Details',
          'category': 'SHIPMENT REFERENCE',
        },
      );
    }

    return Obx(() {
      final isSelected = controller.selectedTripId.value == trip.id;

      return CommonCard(
        isSelected: isSelected,
        onLongPress: () {
          if (controller.selectedTripId.value == trip.id) {
            controller.selectedTripId.value = '';
            controller.selectedTrip.value = null;
          } else {
            controller.selectedTripId.value = trip.id;
            controller.selectedTrip.value = trip;
          }
        },
        onTap: () {
          if (controller.selectedTripId.value.isNotEmpty) {
            if (controller.selectedTripId.value == trip.id) {
              controller.selectedTripId.value = '';
              controller.selectedTrip.value = null;
            } else {
              controller.selectedTripId.value = trip.id;
              controller.selectedTrip.value = trip;
            }
          } else {
            openDetails();
          }
        },
        header: CommonCardHeader(
          title: vehicleNo,
          date: formattedDate,
          subtitle: trip.tripNumber,
          actions: [
            CommonCardMenuButton<String>(
              onSelected: (val) async {
                if (val == 'view') {
                  openDetails();
                } else if (val == 'edit') {
                  final result = await Get.toNamed(
                    AppRoutes.tripPlanningForm,
                    arguments: trip,
                  );
                  if (result == true) {
                    controller.fetchTrips(reset: true);
                  }
                } else if (val == 'bid') {
                  Get.to(() => BidResponseScreen(trip: trip));
                } else if (val == 'release') {
                  ReleaseTripDialog.show(context, trip);
                } else if (val == 'allocate') {
                  final result = await Get.toNamed(
                    AppRoutes.resourceAllocation,
                    arguments: trip,
                  );
                  if (result == true) {
                    controller.fetchTrips(reset: true);
                  }
                } else if (val == 'start') {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => StartTripDialog(trip: trip),
                  );
                } else if (val == 'end') {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => EndTripDialog(trip: trip),
                  );
                } else if (val == 'cancel') {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => CancelTripDialog(trip: trip),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                if (!isCancelled) ...[
                  const PopupMenuItem(
                    value: 'edit',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                        SizedBox(width: 8),
                        Text('Edit Trip', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'allocate',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.account_tree_outlined, size: 16, color: Color(0xFF4F46E5)),
                        SizedBox(width: 8),
                        Text('Resource Allocation', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'bid',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.send_rounded, size: 16, color: Color(0xFF0284C7)),
                        SizedBox(width: 8),
                        Text('Bid Response', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (!isReleased)
                    const PopupMenuItem(
                      value: 'release',
                      height: 38,
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF16A34A)),
                          SizedBox(width: 8),
                          Text('Release', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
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
              ],
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Driver Name | Badges inline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    driverText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonCardBadge.type(ownershipText),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(statusText),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Route | Vehicle Type
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    routeText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                CommonCardMetaText(
                  label: 'TYPE',
                  value: vehicleTypeText,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 3: Stats (3 columns with vertical dividers)
            CommonCardStatsRow(
              items: [
                CommonCardStatItem(
                  label: 'ROUTE KM',
                  value: trip.routeKm > 0
                      ? '${NumberFormat('#,##,###.##').format(trip.routeKm)} km'
                      : '—',
                ),
                CommonCardStatItem(
                  label: 'TOTAL WT',
                  value: trip.totalWeight > 0 ? '${trip.totalWeight} T' : '—',
                  alignment: CrossAxisAlignment.center,
                ),
                CommonCardStatItem(
                  label: 'TOTAL VOL',
                  value: trip.totalVolume > 0 ? '${trip.totalVolume} CBM' : '—',
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 4: Customer | Load Status
            CommonCardRow(
              leftLabel: 'CUSTOMER',
              leftValue: customerText,
              rightLabel: 'LOAD STATUS',
              rightValue: loadStatusText,
              leftFlex: 3,
              rightFlex: 2,
              rightAlignRightColumn: true,
            ),
          ],
        ),
      );
    });
  }
}