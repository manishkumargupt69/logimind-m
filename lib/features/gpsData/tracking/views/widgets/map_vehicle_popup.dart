import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/live_tracking_model.dart';
import '../../controllers/tracking_controller.dart';

class MapVehiclePopup extends StatelessWidget {
  final Vehicle vehicle;

  const MapVehiclePopup({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TrackingController>();
    final statusColor = controller.getVehicleColor(vehicle);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. The Main Balloon Body Card
        Container(
          width: 280,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 12,
                spreadRadius: 2,
                offset: const Offset(0, 3),
              ),
            ],
            border: Border.all(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Vehicle No, Status Badge, Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      vehicle.vehicleNo,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Status Text
                      Text(
                        vehicle.status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Close button
                      GestureDetector(
                        onTap: () {
                          controller.selectedVehicle.value = null;
                        },
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.grey.shade500,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(height: 1, thickness: 0.8, color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
              const SizedBox(height: 8),

              // Details Rows matching the desktop look
              _buildInfoRow(
                context,
                icon: Icons.location_on_rounded,
                iconColor: Colors.pink.shade400,
                text: vehicle.address,
              ),
              _buildInfoRow(
                context,
                icon: Icons.person_rounded,
                iconColor: Colors.deepPurple.shade300,
                text: vehicle.driver,
              ),
              _buildInfoRow(
                context,
                icon: Icons.local_shipping_rounded,
                iconColor: Colors.teal.shade400,
                text: '${vehicle.speed.toStringAsFixed(0)} km/h | IGN: ${vehicle.ignition ? 'ON' : 'OFF'}',
                customValueColor: vehicle.ignition
                    ? (isDark ? Colors.green.shade300 : Colors.green.shade700)
                    : (isDark ? Colors.red.shade300 : Colors.red.shade700),
              ),
              _buildInfoRow(
                context,
                icon: Icons.sensors_rounded,
                iconColor: Colors.blue.shade400,
                text: vehicle.gpsStatus,
              ),
              _buildInfoRow(
                context,
                icon: Icons.pin_drop_rounded,
                iconColor: Colors.redAccent.shade400,
                text: '${vehicle.lat.toStringAsFixed(5)}, ${vehicle.lng.toStringAsFixed(5)}',
              ),
              _buildInfoRow(
                context,
                icon: Icons.access_time_filled_rounded,
                iconColor: Colors.amber.shade700,
                text: vehicle.statusDate,
              ),
            ],
          ),
        ),

        // 2. The Rotated Triangle Pointer pointing down to the vehicle pin
        Transform.translate(
          offset: const Offset(0, -6),
          child: Transform.rotate(
            angle: 3.14159 / 4, // 45 degrees
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                border: Border(
                  bottom: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, width: 0.8),
                  right: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, width: 0.8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 3. Bottom spacer to push the card perfectly above the vehicle map icon
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildInfoRow(
      BuildContext context, {
        required IconData icon,
        required Color iconColor,
        required String text,
        Color? customValueColor,
      }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text.isEmpty ? '—' : text,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: customValueColor ?? (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}