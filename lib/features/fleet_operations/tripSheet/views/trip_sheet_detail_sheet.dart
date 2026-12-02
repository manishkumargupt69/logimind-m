import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/trip_sheet_model.dart';

void showTripSheetDetailSheet(BuildContext context, TripSheetModel trip) {
  Get.to(() => TripSheetDetailsScreen(trip: trip));
}

class TripSheetDetailsScreen extends StatelessWidget {
  final TripSheetModel trip;

  const TripSheetDetailsScreen({super.key, required this.trip});

  String _formatDate(String? d) {
    if (d == null || d.isEmpty || d == '—' || d == 'N/A' || d == 'null') return '—';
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

    final tripNo = trip.tripSheetNumber ?? '—';
    final status = trip.statusCodeValue ?? '—';
    final vehicleNo = trip.vehicleNumber ?? '—';
    final branch = trip.branchNameCode ?? '—';
    final driver = trip.driverNameCode ?? '—';
    final company = trip.companyName ?? '—';
    final createdBy = trip.createdBy ?? '—';
    final createdAt = _formatDate(trip.createdAt);
    final role = trip.createdByRole ?? '—';
    final fromDate = _formatDate(trip.fromDate);
    final toDate = _formatDate(trip.toDate);

    final displayTitle = vehicleNo != '—' ? vehicleNo : tripNo;

    return CommonCustomDetailsPage(
      appBarTitle: 'Trip Sheet Details',
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Reference Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FLEET OPERATIONS • TRIP SHEET',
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
                      if (vehicleNo != '—' && tripNo != '—') ...[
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
                    if (branch != '—') ...[
                      CommonCardBadge.type(branch),
                      const SizedBox(width: 6),
                    ],
                    if (status != '—') CommonCardBadge.status(status),
                  ],
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Schedule Card
        _buildSectionCard(
          title: 'SCHEDULE',
          theme: theme,
          children: [
            _buildDetailRow('From Date', fromDate, Icons.calendar_today_outlined, theme),
            _buildDetailRow('To Date', toDate, Icons.event_available_outlined, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 3. General Information Card
        _buildSectionCard(
          title: 'GENERAL INFORMATION',
          theme: theme,
          children: [
            _buildDetailRow('Trip Sheet Number', tripNo, Icons.description_outlined, theme),
            _buildDetailRow('Branch Location', branch, Icons.business, theme),
            _buildDetailRow('Company', company, Icons.business_center, theme),
            _buildDetailRow('Status', status, Icons.check_circle_outline, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Vehicle & Driver Details Card
        _buildSectionCard(
          title: 'VEHICLE & DRIVER DETAILS',
          theme: theme,
          children: [
            _buildDetailRow('Vehicle Number', vehicleNo, Icons.directions_car_outlined, theme),
            _buildDetailRow('Driver Name', driver, Icons.person_outline, theme, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 5. Audit Details Card
        _buildSectionCard(
          title: 'AUDIT DETAILS',
          theme: theme,
          children: [
            _buildDetailRow('Reported By', createdBy, Icons.person_add_alt_1_outlined, theme),
            _buildDetailRow('Reported At', createdAt, Icons.access_time, theme),
            _buildDetailRow('Role', role, Icons.admin_panel_settings_outlined, theme, isLast: true),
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
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: theme.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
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
