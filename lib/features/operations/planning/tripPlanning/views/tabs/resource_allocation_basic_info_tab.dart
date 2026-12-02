import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../models/tripPlanningModels.dart';

class ResourceAllocationBasicInfoTab extends StatelessWidget {
  final TripPlanningRecord trip;

  const ResourceAllocationBasicInfoTab({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = Colors.green;
    final statusBgColor = statusColor.withValues(alpha: 0.1);

    String formattedStartDate = '—';
    if (trip.tripPlanStartDate != null && trip.tripPlanStartDate!.isNotEmpty) {
      try {
        final date = DateTime.parse(trip.tripPlanStartDate!);
        formattedStartDate = DateFormat('dd MMM yyyy, hh:mm a').format(date);
      } catch (_) {
        formattedStartDate = trip.tripPlanStartDate!;
      }
    }

    String capacityText = 'Unassigned';
    if (trip.vehicleType != null) {
      final capacityKg = trip.vehicleType!.capacity ?? 0.0;
      final capTon = capacityKg / 1000.0;
      String s = capTon.toStringAsFixed(3);
      while (s.contains('.') && (s.endsWith('0') || s.endsWith('.'))) {
        s = s.substring(0, s.length - 1);
      }
      capacityText =
          '${trip.vehicleType!.vehicleType ?? "Unassigned"} (Cap: $s Ton)';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            leftLabel: 'SOURCE',
            leftValue: trip.source,
            rightLabel: 'DESTINATION',
            rightValue: trip.destination,
          ),
          _buildInfoRow(
            leftLabel: 'VIA',
            leftValue: trip.via ?? '—',
            rightLabel: 'TRIP PLANNED START DATE',
            rightValue: formattedStartDate,
          ),
          _buildFullWidthInfoRow(
            label: 'ROUTE',
            value: trip.routeName ?? 'Unassigned',
          ),
          _buildFullWidthInfoRow(
            label: 'VEHICLE TYPE',
            value: capacityText,
          ),
          _buildInfoRow(
            leftLabel: 'VOLUME WITHOUT PACKING',
            leftValue: '${_formatDouble(trip.totalVolume)} CFT',
            rightLabel: 'DISTANCE',
            rightValue: '${_formatDouble(trip.routeKm)} Km',
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WEIGHT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatDouble(trip.totalWeight)} Ton',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Get.isDarkMode
                            ? Colors.white
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'STATUS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF64748B),
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        trip.status?.codeValue ?? 'Created',
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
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

  Widget _buildInfoRow({
    required String leftLabel,
    required String leftValue,
    required String rightLabel,
    required String rightValue,
  }) {
    const labelColor = Color(0xFF64748B);
    final valueColor = Get.isDarkMode ? Colors.white : const Color(0xFF0F172A);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leftLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  leftValue,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rightLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: labelColor,
                  ),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 4),
                Text(
                  rightValue,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullWidthInfoRow({
    required String label,
    required String value,
  }) {
    const labelColor = Color(0xFF64748B);
    final valueColor = Get.isDarkMode ? Colors.white : const Color(0xFF0F172A);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDouble(double val) {
    final s = val.toString();
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
