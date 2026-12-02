import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../models/trip_management_model.dart';
import '../../controllers/trip_management_controller.dart';
import '../trip_management_detail_sheet.dart';

class TripManagementCard extends StatelessWidget {
  final TripManagementModel trip;

  const TripManagementCard({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<TripManagementController>();
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    // Vehicle display
    final vehicleNo = trip.effectiveVehicleNumber;

    // Formatted date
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

    // Route Text (Origin → Destination)
    final routeText = trip.routeName != null && trip.routeName!.isNotEmpty
        ? trip.routeName!
        : '${trip.source} → ${trip.destination}';

    // Status & Badges
    final statusText = trip.effectiveStatus;
    final loadStatus = trip.loadStatus ?? 'EMPTY';

    return Obx(() {
      final isSelected = controller.selectedTripId.value == trip.id;

      return CommonCard(
        isSelected: isSelected,
        onLongPress: () => controller.selectTrip(trip),
        onTap: () {
          if (controller.selectedTripId.value.isNotEmpty) {
            controller.selectTrip(trip);
          } else {
            showTripManagementDetailSheet(context, trip);
          }
        },
        header: CommonCardHeader(
          title: vehicleNo,
          date: formattedDate,
          subtitle: trip.tripNumber,
          actions: [
            CommonCardMenuButton<String>(
              onSelected: (val) {
                if (val == 'view') {
                  showTripManagementDetailSheet(context, trip);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined,
                          size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Text(
                        'View Details',
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Route (Single Line)
            Row(
              children: [
                Icon(
                  Icons.alt_route_rounded,
                  size: 15,
                  color: theme.primaryColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    routeText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Driver & Vehicle Type
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 15,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          trip.effectiveDriverName,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CommonCardMetaText(
                  label: 'TYPE',
                  value: trip.vehicleType?.vehicleType ?? '—',
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 3: Stats (Distance, Weight, Volume, Jobs count)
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
                  value: trip.totalWeight > 0 ? '${trip.totalWeight} T' : '0 T',
                  alignment: CrossAxisAlignment.center,
                ),
                CommonCardStatItem(
                  label: 'TOTAL VOL',
                  value: trip.totalVolume > 0
                      ? '${trip.totalVolume} CBM'
                      : '0 CBM',
                  alignment: CrossAxisAlignment.center,
                ),
                CommonCardStatItem(
                  label: 'JOBS',
                  value: '${trip.bookingJobs.length}',
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 4: Branch, Customer & Trip Sheet
            CommonCardRow(
              leftLabel: 'BRANCH',
              leftValue: trip.effectiveBranch,
              rightLabel: 'CUSTOMER',
              rightValue: trip.effectiveCustomerName,
              leftFlex: 2,
              rightFlex: 3,
              rightAlignRightColumn: true,
            ),
            const SizedBox(height: 8),

            // Last Line: Tripsheet (Left) & Badges (Right)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (trip.tripSheet?.tripSheetNumber != null &&
                    trip.tripSheet!.tripSheetNumber!.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'TRIPSHEET: ',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        trip.tripSheet!.tripSheetNumber!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: theme.primaryColor,
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox.shrink(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonCardBadge.type(loadStatus),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(statusText),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
