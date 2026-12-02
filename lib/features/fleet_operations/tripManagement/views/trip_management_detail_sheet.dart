import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/trip_management_model.dart';

void showTripManagementDetailSheet(
    BuildContext context, TripManagementModel trip) {
  Get.to(() => TripManagementDetailScreen(trip: trip));
}

class TripManagementDetailScreen extends StatelessWidget {
  final TripManagementModel trip;

  const TripManagementDetailScreen({super.key, required this.trip});

  String _formatDate(String? d) {
    if (d == null || d.isEmpty || d == '—' || d == 'N/A' || d == 'null') {
      return '—';
    }
    try {
      final parsed = DateTime.parse(d).toLocal();
      return DateFormat('dd/MM/yyyy HH:mm').format(parsed);
    } catch (_) {
      return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final tripNo = trip.tripNumber;
    final status = trip.effectiveStatus;
    final vehicleNo = trip.effectiveVehicleNumber;
    final branch = trip.effectiveBranch;
    final driver = trip.effectiveDriverName;
    final customer = trip.effectiveCustomerName;
    final company = trip.company?.name ?? '—';
    final createdBy = trip.createdBy ?? '—';
    final createdAt = _formatDate(trip.createdAt);
    final role = trip.createdByRole ?? '—';
    final loadStatus = trip.loadStatus ?? 'EMPTY';
    final routeName = trip.routeName ?? '${trip.source} → ${trip.destination}';
    final routeKm = trip.routeKm > 0 ? '${trip.routeKm} km' : '—';
    final routeEta = trip.routeEta ?? '—';
    final plannedStart = _formatDate(trip.tripPlanStartDate);
    final actualStart = _formatDate(trip.startDate);
    final endDate = _formatDate(trip.endDate);
    final tripSheetNo = trip.tripSheet?.tripSheetNumber ?? '—';

    final displayTitle = vehicleNo != 'No Vehicle' ? vehicleNo : tripNo;

    return CommonCustomDetailsPage(
      appBarTitle: 'Trip Details',
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Reference Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FLEET OPERATIONS • TRIP MANAGEMENT',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitle,
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (displayTitle != tripNo) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Trip #: $tripNo',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonCardBadge.type(loadStatus),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(status),
                  ],
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Route & Journey Details Card
        _buildSectionCard(
          title: 'ROUTE & JOURNEY DETAILS',
          theme: theme,
          children: [
            _buildDetailRow('Route', routeName, Icons.alt_route_rounded, theme),
            _buildDetailRow('Origin', trip.source, Icons.trip_origin_rounded, theme),
            if (trip.via != null && trip.via!.isNotEmpty)
              _buildDetailRow('Via Points', trip.via!, Icons.change_circle_outlined, theme),
            _buildDetailRow('Destination', trip.destination, Icons.location_on_outlined, theme),
            _buildDetailRow('Distance', routeKm, Icons.straighten_outlined, theme),
            _buildDetailRow('ETA', routeEta, Icons.timer_outlined, theme),
            _buildDetailRow('Mode', trip.mode ?? 'Road', Icons.directions_transit_outlined, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Schedule & Timing Card
        _buildSectionCard(
          title: 'SCHEDULE & TIMINGS',
          theme: theme,
          children: [
            _buildDetailRow('Planned Start', plannedStart, Icons.calendar_today_outlined, theme),
            _buildDetailRow('Actual Start', actualStart, Icons.play_circle_outline, theme),
            _buildDetailRow('End Date', endDate, Icons.stop_circle_outlined, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Vehicle & Driver Details Card
        _buildSectionCard(
          title: 'VEHICLE & DRIVER DETAILS',
          theme: theme,
          children: [
            _buildDetailRow('Vehicle Number', vehicleNo, Icons.directions_car_outlined, theme),
            _buildDetailRow('Vehicle Type', trip.vehicleType?.vehicleType ?? '—', Icons.local_shipping_outlined, theme),
            _buildDetailRow('Capacity', trip.vehicleType?.capacity != null ? '${trip.vehicleType!.capacity}' : '—', Icons.tune_outlined, theme),
            _buildDetailRow('Ownership', trip.ownershipType ?? 'Own', Icons.business_outlined, theme),
            _buildDetailRow('Driver Name', driver, Icons.person_outline, theme),
            if (trip.driverContact != null && trip.driverContact!.isNotEmpty)
              _buildDetailRow('Driver Contact', trip.driverContact!, Icons.phone_outlined, theme),
            if (trip.driver?.licenseNumber != null)
              _buildDetailRow('License No', trip.driver!.licenseNumber!, Icons.badge_outlined, theme),
            _buildDetailRow('Trip Sheet #', tripSheetNo, Icons.description_outlined, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 5. Cargo & Load Summary Card
        _buildSectionCard(
          title: 'CARGO & LOAD SUMMARY',
          theme: theme,
          children: [
            _buildDetailRow('Load Status', loadStatus, Icons.inventory_2_outlined, theme),
            _buildDetailRow('Total Weight', '${trip.totalWeight} T', Icons.scale_outlined, theme),
            _buildDetailRow('Total Volume', '${trip.totalVolume} CBM', Icons.aspect_ratio_outlined, theme),
            _buildDetailRow('Customer', customer, Icons.business_center_outlined, theme),
            _buildDetailRow('Branch Location', branch, Icons.apartment_outlined, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 6. Booking Jobs & Consignments (if any)
        if (trip.bookingJobs.isNotEmpty) ...[
          _buildSectionCard(
            title: 'ASSIGNED BOOKING JOBS (${trip.bookingJobs.length})',
            theme: theme,
            children: [
              for (int i = 0; i < trip.bookingJobs.length; i++) ...[
                _buildJobItem(trip.bookingJobs[i], theme, isLast: i == trip.bookingJobs.length - 1),
              ],
            ],
          ),
          const SizedBox(height: 16),
        ],

        // 7. Activity & Tracking Timeline (if any)
        if (trip.tripTracks.isNotEmpty) ...[
          _buildSectionCard(
            title: 'TRACKING TIMELINE (${trip.tripTracks.length})',
            theme: theme,
            children: [
              for (int i = 0; i < trip.tripTracks.length; i++) ...[
                _buildTrackItem(trip.tripTracks[i], theme, isLast: i == trip.tripTracks.length - 1),
              ],
            ],
          ),
          const SizedBox(height: 16),
        ],

        // 8. Audit Details Card
        _buildSectionCard(
          title: 'AUDIT & CREATION DETAILS',
          theme: theme,
          children: [
            _buildDetailRow('Created By', createdBy, Icons.person_add_alt_1_outlined, theme),
            _buildDetailRow('Created At', createdAt, Icons.access_time, theme),
            _buildDetailRow('Role', role, Icons.admin_panel_settings_outlined, theme),
            _buildDetailRow('Entry Source', trip.entrySource ?? 'WEB', Icons.devices_outlined, theme),
            _buildDetailRow('Company', company, Icons.corporate_fare_outlined, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required ThemeData theme,
    required List<Widget> children,
  }) {
    return CommonCard(
      header: CommonCardHeader(
        title: title,
        titleFontSize: 12.5,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon,
    ThemeData theme, {
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: theme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobItem(TripBookingJob job, ThemeData theme, {bool isLast = false}) {
    final gcNo = job.gcNumber ?? job.cnNumber ?? 'Job ${job.id.substring(0, 8)}';
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF0F172A)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                gcNo,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: theme.primaryColor,
                ),
              ),
              if (job.status != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    job.status!,
                    style: TextStyle(
                      color: Colors.blue.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (job.jobName != null || job.legBehavior != null)
            Text(
              '${job.jobName ?? ""} ${job.legBehavior != null ? "• ${job.legBehavior}" : ""}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (job.totalPackages != null)
                Text(
                  'Packages: ${job.totalPackages}  ',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              if (job.totalWeight != null)
                Text(
                  'Weight: ${job.totalWeight} T  ',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              if (job.distance != null)
                Text(
                  'Dist: ${job.distance} km',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
            ],
          ),
          if (job.consigneeName != null) ...[
            const SizedBox(height: 2),
            Text(
              'To: ${job.consigneeName}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackItem(TripTrackRecord track, ThemeData theme, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 3),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: theme.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      track.statusCodeValue ?? track.recordValue ?? 'Update',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatDate(track.createdAt),
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
                if (track.remarks != null && track.remarks!.isNotEmpty)
                  Text(
                    track.remarks!,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                  ),
                if (track.currentLocation != null && track.currentLocation!.isNotEmpty)
                  Text(
                    'Location: ${track.currentLocation}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
