import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/empty_trip_controller.dart';
import '../models/empty_trip_model.dart';

void showEmptyTripDetailSheet(BuildContext context) {
  Get.to(() => const EmptyTripDetailsPage());
}

class EmptyTripDetailsPage extends StatelessWidget {
  const EmptyTripDetailsPage({super.key});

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
    final controller = Get.find<EmptyTripController>();

    return Obx(() {
      if (controller.isDetailsLoading.value) {
        return const CommonCustomDetailsPage(
          appBarTitle: 'Empty Trip Details',
          body: SizedBox(
            height: 300,
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      final EmptyTripModel? trip = controller.selectedTrip.value;
      if (trip == null) {
        return const CommonCustomDetailsPage(
          appBarTitle: 'Empty Trip Details',
          body: SizedBox(
            height: 200,
            child: Center(child: Text("Failed to load details")),
          ),
        );
      }

      final tripNo = trip.tripNumber ?? '—';
      final status = trip.statusCode;
      final vehicleNo = trip.vehicleNumber;
      final ownership = trip.ownershipType ?? '—';

      final displayTitle = tripNo != '—' ? tripNo : (vehicleNo != '—' ? vehicleNo : 'Empty Trip Details');

      return CommonCustomDetailsPage(
        appBarTitle: 'Empty Trip Details',
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Reference Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FLEET OPERATIONS • EMPTY TRIP',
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
                        if (vehicleNo != '—' && displayTitle != vehicleNo) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Vehicle: $vehicleNo',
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
                      if (ownership != '—') ...[
                        CommonCardBadge.type(ownership),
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

          // 2. Route Information Card
          _buildSectionCard(
            title: 'ROUTE INFORMATION',
            theme: theme,
            children: [
              _buildDetailRow('Source', trip.source ?? '—', Icons.location_on_outlined, theme),
              _buildDetailRow('Destination', trip.destination ?? '—', Icons.flag_outlined, theme),
              _buildDetailRow('Route Name', trip.routeName ?? '—', Icons.route_outlined, theme),
              _buildDetailRow('Route KM', trip.routeKm != null ? "${trip.routeKm!.toStringAsFixed(0)} KM" : '—', Icons.straighten, theme),
              _buildDetailRow('Load Status', trip.loadStatus ?? '—', Icons.inventory_2_outlined, theme, isLast: true),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Schedule Card
          _buildSectionCard(
            title: 'SCHEDULE',
            theme: theme,
            children: [
              _buildDetailRow('Start Date', _formatDate(trip.startDate), Icons.calendar_today_outlined, theme),
              _buildDetailRow('End Date', _formatDate(trip.endDate), Icons.event_available_outlined, theme, isLast: true),
            ],
          ),
          const SizedBox(height: 16),

          // 4. Vehicle & Driver Details Card
          _buildSectionCard(
            title: 'VEHICLE & DRIVER DETAILS',
            theme: theme,
            children: [
              _buildDetailRow('Trip Sheet Number', trip.tripSheetNumber, Icons.description_outlined, theme),
              _buildDetailRow('Vehicle Number', trip.vehicleNumber, Icons.directions_car_outlined, theme),
              _buildDetailRow('Driver Name', trip.driverName, Icons.person_outline, theme),
              _buildDetailRow('Driver Contact', trip.driverContact ?? '—', Icons.phone_outlined, theme),
              _buildDetailRow('Ownership Type', trip.ownershipType ?? '—', Icons.business_center_outlined, theme, isLast: true),
            ],
          ),
          const SizedBox(height: 16),

          // 5. Audit Details Card
          _buildSectionCard(
            title: 'AUDIT DETAILS',
            theme: theme,
            children: [
              _buildDetailRow('Company', trip.companyName, Icons.business, theme),
              _buildDetailRow('Reported By', trip.createdBy ?? '—', Icons.person_add_alt_1_outlined, theme),
              _buildDetailRow('Reported At', _formatDate(trip.createdAt), Icons.access_time, theme),
              _buildDetailRow('Role', trip.createdByRole ?? '—', Icons.admin_panel_settings_outlined, theme, isLast: true),
            ],
          ),
          const SizedBox(height: 24),
        ],
      );
    });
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
