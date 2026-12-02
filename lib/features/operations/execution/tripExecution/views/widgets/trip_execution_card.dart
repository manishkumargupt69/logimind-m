import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import 'package:transportation/features/operations/planning/tripPlanning/views/tripPlanningDetailsScreen.dart';
import '../../controllers/trip_execution_controller.dart';
import '../trip_execution_detail_screen.dart';
import 'trip_execution_action_dialogs.dart';
import 'trip_event_dialog.dart';

class TripExecutionCard extends StatelessWidget {
  final TripPlanningRecord trip;
  const TripExecutionCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<TripExecutionController>();

    final vehicleNo = trip.vehicleNumber ?? trip.vehicle?.vehicleNumber ?? 'No Vehicle';
    final rawDate = trip.startDate ?? trip.tripPlanStartDate ?? trip.createdAt;
    String formattedDate = '';
    if (rawDate != null && rawDate.isNotEmpty) {
      try {
        final parsed = DateTime.parse(rawDate);
        formattedDate = DateFormat('dd MMM yyyy').format(parsed);
      } catch (_) {
        formattedDate = rawDate;
      }
    }

    final statusCode = trip.status?.codeValue ?? 'Unknown';
    final isEnded = trip.isEnded;
    final isStarted = statusCode.toUpperCase() == 'STARTED';
    final isReleased = statusCode.toUpperCase() == 'RELEASED';
    final isCancelled = trip.isCancelled;

    final customerText = trip.customerName ?? '—';
    final loadStatusText = trip.loadStatus ?? '—';
    final vehicleTypeText = trip.vehicleType?.vehicleType ?? '—';
    final driverText = trip.driverName ?? trip.driver?.nameCode ?? '—';

    return CommonCard(
      onTap: () => Get.to(
        () => TripExecutionDetailScreen(
          tripId: trip.id,
          tripNumber: trip.tripNumber,
        ),
      ),
      header: CommonCardHeader(
        title: vehicleNo,
        date: formattedDate,
        subtitle: trip.tripNumber,
        actions: [
          // Start Trip Action (for Released trips)
          if (isReleased && !isCancelled && !isEnded)
            CommonCardActionButton.start(
              onTap: () => Get.dialog(ExecutionStartTripDialog(trip: trip)),
            ),

          // End Trip Action (for Started trips that are not yet ended)
          if (isStarted && !isCancelled && !isEnded)
            CommonCardActionButton.end(
              onTap: () => Get.dialog(ExecutionEndTripDialog(trip: trip)),
            ),

          // Status indicator for already ended trip
          if (isEnded)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.check_circle_outline_rounded, size: 14, color: Color(0xFF475569)),
                  SizedBox(width: 4),
                  Text(
                    'Trip Ended',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),

          if (((isReleased || isStarted) && !isCancelled) || isEnded)
            const SizedBox(width: 6),

          // Three-dot Dropdown Menu (Styled matching CN & Booking cards)
          Theme(
            data: theme.copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'More actions',
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Icon(
                  Icons.more_vert_rounded,
                  size: 16,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                ),
              ),
              onSelected: (val) {
                if (val == 'view') {
                  Get.to(
                    () => TripPlanningDetailsScreen(
                      trip: trip,
                      appBarTitle: 'Trip Execution Details',
                      category: 'SHIPMENT REFERENCE',
                    ),
                    arguments: {
                      'trip': trip,
                      'appBarTitle': 'Trip Execution Details',
                      'category': 'SHIPMENT REFERENCE',
                    },
                  );
                } else if (val == 'execution') {
                  Get.to(
                    () => TripExecutionDetailScreen(
                      tripId: trip.id,
                      tripNumber: trip.tripNumber,
                    ),
                  );
                } else if (val == 'cancel') {
                  Get.dialog(ExecutionCancelTripDialog(trip: trip));
                } else if (val == 'trip_event') {
                  Get.dialog(
                    TripEventDialog(
                      trip: trip,
                      onEventAdded: () => controller.refreshList(),
                    ),
                  );
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'trip_event',
                  child: Row(
                    children: [
                      Icon(Icons.event_note_rounded, size: 16, color: Color(0xFFD97706)),
                      SizedBox(width: 8),
                      Text('Trip Event', style: TextStyle(fontSize: 13, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'execution',
                  child: Row(
                    children: [
                      Icon(Icons.play_circle_outline_rounded, size: 16, color: Color(0xFF0F172A)),
                      SizedBox(width: 8),
                      Text('Execution', style: TextStyle(fontSize: 13, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF0F172A)),
                      SizedBox(width: 8),
                      Text('View Details', style: TextStyle(fontSize: 13, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
                if (!isCancelled && !isEnded)
                  const PopupMenuItem(
                    value: 'cancel',
                    child: Row(
                      children: [
                        Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Cancel Trip', style: TextStyle(fontSize: 13, color: Colors.red)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badges row: Status & Ownership
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonCardBadge.status(isCancelled ? 'CANCELLED' : (isEnded ? 'TRIP ENDED' : statusCode)),
              if (trip.ownershipType != null && trip.ownershipType!.isNotEmpty)
                CommonCardBadge.type(trip.ownershipType!),
            ],
          ),
          const SizedBox(height: 10),

          // Route: Source -> Via -> Destination
          CommonCardRouteRow(
            origin: trip.source,
            destination: trip.destination,
            via: trip.via,
          ),

          const SizedBox(height: 10),

          // 3 Stats columns
          CommonCardStatsRow(
            items: [
              CommonCardStatItem(
                label: 'ROUTE KM',
                value: trip.routeKm > 0 ? '${trip.routeKm} km' : '—',
                alignment: CrossAxisAlignment.start,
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

          // Driver & Vehicle Type row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.person_outline_rounded, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        driverText,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    vehicleTypeText,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Customer & Load Status row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CUSTOMER',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      customerText,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'LOAD STATUS',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      loadStatusText,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
