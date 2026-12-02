import 'package:flutter/material.dart';
import '../../../models/bid_summary_model.dart';
import '../../../models/tripPlanningModels.dart';
import 'bid_response_helpers.dart';

class BidTripSummaryCard extends StatelessWidget {
  final TripPlanningRecord? localTrip;
  final BidSummaryTrip? summaryTrip;

  const BidTripSummaryCard({
    super.key,
    this.localTrip,
    this.summaryTrip,
  }) : assert(localTrip != null || summaryTrip != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final String origin = summaryTrip?.source ?? localTrip?.source ?? '—';
    final String destination = summaryTrip?.destination ?? localTrip?.destination ?? '—';
    final String routeName = summaryTrip?.routeName ??
        localTrip?.routeName ??
        '$origin → $destination';
    final String statusVal = summaryTrip?.status ??
        localTrip?.status?.codeValue ??
        'Created';

    final String vehicleInfo = summaryTrip != null
        ? (summaryTrip!.vehicleType != null
            ? '${summaryTrip!.vehicleType}${summaryTrip!.vehicleCapacity != null ? ' (${summaryTrip!.vehicleCapacity} ${summaryTrip!.vehicleCapacityUom ?? 'Ton'})' : ''}'
            : '—')
        : (localTrip!.vehicleType?.vehicleType ?? '—');

    final String? rawDate = summaryTrip?.startDate ??
        localTrip?.startDate ??
        localTrip?.tripPlanStartDate;
    final String formattedDate = formatBidDate(rawDate);

    final String weightStr = summaryTrip != null
        ? (summaryTrip!.totalWeight != null
            ? '${summaryTrip!.totalWeight} Ton'
            : '0 Ton')
        : (localTrip!.totalWeight > 0
            ? '${localTrip!.totalWeight} Ton'
            : '0 Ton');

    final String volumeStr = summaryTrip != null
        ? (summaryTrip!.totalVolume != null
            ? '${summaryTrip!.totalVolume} CFT'
            : '0 CFT')
        : (localTrip!.totalVolume > 0
            ? '${localTrip!.totalVolume} CFT'
            : '0 CFT');

    final String distanceStr = summaryTrip != null
        ? (summaryTrip!.routeKm != null ? '${summaryTrip!.routeKm} Km' : '-')
        : (localTrip!.routeKm > 0 ? '${localTrip!.routeKm} Km' : '-');

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Route Display Card (Origin -> Destination)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                // Origin
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF16A34A),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ORIGIN',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF64748B),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              origin,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Connecting Arrow
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: theme.primaryColor,
                  ),
                ),

                // Destination
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDC2626),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DESTINATION',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF64748B),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              destination,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Route Name (Full width / single line)
          Row(
            children: [
              Icon(Icons.alt_route_rounded,
                  size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  routeName,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Vehicle Type & Planned Start Date
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.local_shipping_outlined,
                        size: 14, color: theme.primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        vehicleInfo,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 13, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 4: Weight, Volume, Distance & Status (Unified Single Box)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.scale_rounded,
                    label: 'WEIGHT',
                    value: weightStr,
                  ),
                ),
                Container(
                    height: 22, width: 1, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.view_in_ar_rounded,
                    label: 'VOLUME',
                    value: volumeStr,
                  ),
                ),
                Container(
                    height: 22, width: 1, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.straighten_rounded,
                    label: 'DISTANCE',
                    value: distanceStr,
                  ),
                ),
                Container(
                    height: 22, width: 1, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.flag_outlined,
                    label: 'STATUS',
                    value: statusVal,
                    customWidget: buildBidStatusBadge(statusVal),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
