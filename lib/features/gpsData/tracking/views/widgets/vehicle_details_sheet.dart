import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/live_tracking_model.dart';
import '../../controllers/tracking_controller.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'journey_details_sheet.dart';
import 'playback_sheet.dart';

void showVehicleDetailsSheet(BuildContext context, Vehicle vehicle) {
  final statusColor = Get.find<TrackingController>().getVehicleColor(vehicle);
  final controller = Get.find<TrackingController>();
  final isDark = Theme.of(context).brightness == Brightness.dark;

  // 1. Set open state to true
  controller.isDetailsSheetOpen.value = true;

  Get.bottomSheet(
    Container(
      padding: const EdgeInsets.all(20),
      decoration:  BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.vehicleNo,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87,),
                    ),
                    Text(
                      vehicle.vehicleType,
                      style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 13),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Compact Ignition Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: (vehicle.ignition ? Colors.green : Colors.red).withValues(alpha: isDark ? 0.18 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (vehicle.ignition ? Colors.green : Colors.red).withValues(alpha: isDark ? 0.35 : 0.25),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.power_settings_new,
                            size: 13,
                            color: vehicle.ignition ? (isDark ? Colors.green.shade300 : Colors.green.shade800) : (isDark ? Colors.red.shade300 : Colors.red.shade800),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            vehicle.ignition ? 'ON' : 'OFF',
                            style: TextStyle(
                              color: vehicle.ignition ? (isDark ? Colors.green.shade300 : Colors.green.shade800) : (isDark ? Colors.red.shade300 : Colors.red.shade800),
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // GPS Status Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        vehicle.gpsStatus,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.blueGrey),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      onSelected: (value) {
                        switch (value) {
                          case 'view_map':
                            Get.back();
                            Get.find<TrackingController>().focusOnVehicle(vehicle);
                            break;
                          case 'playback':
                            Get.back(); // 1. Dismiss details sheet
                            Future.delayed(const Duration(milliseconds: 250), () {
                              showPlaybackSheet(vehicle); // 2. Show Playback Controls
                            });
                            break;
                          case 'details':
                            Get.back();
                            Future.delayed(const Duration(milliseconds: 250), () {
                              showJourneyDetailsSheet(vehicle);
                            });
                            break;
                          case 'share':
                            Get.snackbar(
                              'Share Location',
                              'Sharing live location for ${vehicle.vehicleNo}...',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                            break;
                        }
                      },
                      itemBuilder: (BuildContext context) => [
                         PopupMenuItem<String>(
                          value: 'view_map',
                          child: Row(
                            children: [
                              Icon(Icons.map_outlined, size: 18, color: isDark ? Colors.grey.shade400 : Colors.blueGrey),
                              SizedBox(width: 8),
                              Text('View on Map', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'playback',
                          child: Row(
                            children: [
                              Icon(Icons.play_arrow_outlined, size: 18, color: isDark ? Colors.grey.shade400 : Colors.blueGrey),
                              SizedBox(width: 8),
                              Text('Playback / History', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'details',
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, size: 18, color: isDark ? Colors.grey.shade400 : Colors.blueGrey),
                              SizedBox(width: 8),
                              Text('Journey Details', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'share',
                          child: Row(
                            children: [
                              Icon(Icons.share_outlined, size: 18, color: isDark ? Colors.grey.shade400 : Colors.blueGrey),
                              SizedBox(width: 8),
                              Text('Share Location', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            const SizedBox(height: 16),

            // Three Premium Actions Row (Responsive Layout Builder)
            LayoutBuilder(
              builder: (context, constraints) {
                final bool isNarrow = constraints.maxWidth < 350;

                if (isNarrow) {
                  return Column(
                    children: [
                      // Row 1: View on Map + Playback side-by-side (50% split width)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Get.back();
                                Get.find<TrackingController>().focusOnVehicle(vehicle);
                              },
                              icon: Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'View on Map',
                                  style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: BorderSide(color: AppColors.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Get.back();
                                Future.delayed(const Duration(milliseconds: 250), () {
                                  showPlaybackSheet(vehicle);
                                });
                              },
                              icon: const Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Playback',
                                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Row 2: Journey Details takes full width
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Get.back();
                            Future.delayed(const Duration(milliseconds: 250), () {
                              showJourneyDetailsSheet(vehicle);
                            });
                          },
                          icon: Icon(Icons.alt_route_rounded, size: 16, color: AppColors.primary),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Journey Details',
                              style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // Large displays: Keep all three buttons side-by-side in a single row
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Get.back();
                          Get.find<TrackingController>().focusOnVehicle(vehicle);
                        },
                        icon: Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'View on Map',
                            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Get.back();
                          Future.delayed(const Duration(milliseconds: 250), () {
                            showJourneyDetailsSheet(vehicle);
                          });
                        },
                        icon: Icon(Icons.alt_route_rounded, size: 16, color: AppColors.primary),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Journey Details',
                            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.back();
                          Future.delayed(const Duration(milliseconds: 250), () {
                            showPlaybackSheet(vehicle);
                          });
                        },
                        icon: const Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Playback',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),

            // 1. VEHICLE INFO
            _buildSectionHeader(context, 'VEHICLE INFO'),
            _buildDetailRow(
              context,
              label1: 'Type:',
              value1: vehicle.vehicleType,
              label2: 'Segment:',
              value2: '—',
              val1Color: Colors.teal.shade700,
            ),
            _buildDetailRow(
              context,
              label1: 'Fleet:',
              value1: vehicle.fleet.isEmpty ? 'General' : vehicle.fleet,
              label2: 'Owner:',
              value2: '—',
              val1Color: Colors.cyan.shade800,
            ),
            _buildDetailRow(
              context,
              label1: 'Date:',
              value1: vehicle.statusDate,
              label2: 'Status:',
              value2: vehicle.status,
              val1Color: Colors.orange.shade800,
            ),

            // 2. GPS INFO
            _buildSectionHeader(context, 'GPS INFO'),
            _buildDetailRow(
              context,
              label1: 'Provider:',
              value1: '—',
              label2: 'GPS Status:',
              value2: vehicle.gpsStatus,
              val2Color: vehicle.gpsStatus.toLowerCase().contains('no')
                  ? Colors.orange.shade800
                  : Colors.green.shade700,
            ),
            _buildFullWidthDetailItem(
              context,
              'GPS Time:',
              vehicle.statusDate,
              Colors.green.shade700,
            ),
            _buildDetailRow(
              context,
              label1: 'Received:',
              value1: '08 May 26 04:38 pm',
              label2: 'Loc Time:',
              value2: vehicle.statusDate,
              val2Color: Colors.pink.shade700,
            ),
            _buildFullWidthDetailItem(
              context,
              'Address:',
              vehicle.address,
              Colors.blue.shade800,
            ),

            // 3. TRIP INFO
            _buildSectionHeader(context, 'TRIP INFO'),
            _buildDetailRow(
              context,
              label1: 'Driver:',
              value1: vehicle.driver,
              label2: 'Mobile:',
              value2: vehicle.driverMobile.isEmpty ? '—' : vehicle.driverMobile,
              val2Color: Colors.blue.shade800,
            ),
            _buildDetailRow(
              context,
              label1: 'Trip:',
              value1: '—',
              label2: 'Speed:',
              value2: '${vehicle.speed.toStringAsFixed(0)} km/h',
              val2Color: Colors.blue.shade800,
            ),
            _buildDetailRow(
              context,
              label1: 'Dist:',
              value1: '0 km',
              label2: 'Run:',
              value2: '0h',
              val1Color: Colors.green.shade700,
              val2Color: Colors.orange.shade800,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  ).then((_) {
    // 2. Set open state to false when sheet is dismissed/closed
    controller.isDetailsSheetOpen.value = false;
  });
}

Widget _buildSectionHeader(BuildContext context, String title) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12.0),
    child: Row(
      children: [
        Container(
          width: 3.5,
          height: 16,
          decoration: BoxDecoration(
            color: isDark ? Colors.blueGrey.shade300 : Colors.blueGrey.shade400,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.blueGrey.shade300 : Colors.blueGrey.shade800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Divider(
            color: isDark ? Colors.grey.shade800 : Colors.blueGrey.shade100,
            thickness: 1,
          ),
        ),
      ],
    ),
  );
}

Widget _buildDetailRow(
    BuildContext context, {
      required String label1,
      required String value1,
      required String label2,
      required String value2,
      Color? val1Color,
      Color? val2Color,
    }) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      children: [
        Expanded(
          child: _buildDetailField(context, label1, value1, val1Color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildDetailField(context, label2, value2, val2Color),
        ),
      ],
    ),
  );
}

Widget _buildDetailField(BuildContext context, String label, String value, Color? valueColor) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          value.isEmpty ? '—' : value,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: valueColor ?? (isDark ? Colors.white : Colors.grey.shade900),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

Widget _buildFullWidthDetailItem(BuildContext context, String label, String value, Color? valueColor) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: valueColor ?? (isDark ? Colors.white : Colors.grey.shade900),
              height: 1.3,
            ),
          ),
        ),
      ],
    ),
  );
}