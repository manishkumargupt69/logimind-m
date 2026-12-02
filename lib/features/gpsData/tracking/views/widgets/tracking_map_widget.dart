import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import '../../controllers/tracking_controller.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'vehicle_details_sheet.dart';
import 'map_vehicle_popup.dart';
import 'dart:math' as math;


class TrackingMapWidget extends StatelessWidget {
  const TrackingMapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TrackingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FlutterMap(
      mapController: controller.mapController,
      options: MapOptions(
        initialCenter: const LatLng(20.5937, 78.9629), // Center India coordinates
        initialZoom: 5.0,
        maxZoom: 18.0,
        minZoom: 3.0,
        onTap: (tapPosition, point) {
          if (!controller.isPlaybackActive.value) {
            controller.selectedVehicle.value = null;
          }
        },
      ),
      children: [
        Obx(() {
          final isSatellite = controller.isSatelliteMode.value;
          return TileLayer(
            urlTemplate: isSatellite
                ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                : (isDark
                ? 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}'
                : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
            subdomains: const [],
            maxNativeZoom: isDark && !isSatellite ? 16 : 18,
            userAgentPackageName: 'com.logimind.transportation',
          );
        }),

        // Reactively clustered vehicle marker pins
        Obx(() {
          final validVehicles = controller.filteredVehicles
              .where((v) => v.isLocationValid)
              .where((v) => controller.selectedVehicle.value?.id != v.id)
              .toList();

          final markers = validVehicles.map((vehicle) {
            final statusColor = controller.getVehicleColor(vehicle);
            return Marker(
              point: LatLng(vehicle.lat, vehicle.lng),
              width: 90,
              height: 70,
              child: GestureDetector(
                onTap: () {
                  controller.focusOnVehicle(vehicle);
                  showVehicleDetailsSheet(context, vehicle);
                },
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 2, offset: Offset(0, 1))
                        ],
                        border: Border.all(color: statusColor, width: 1.5),
                      ),
                      child: Text(
                        vehicle.vehicleNo,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 3,
                          )
                        ],
                        border: Border.all(color: statusColor, width: 2.5),
                      ),
                      child: Icon(
                        Icons.local_shipping,
                        size: 16,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList();

          return MarkerClusterLayerWidget(
            key: ValueKey('${controller.selectedStatus.value}_${validVehicles.length}'),
            options: MarkerClusterLayerOptions(
              maxClusterRadius: 45,
              size: const Size(40, 40),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(50),
              disableClusteringAtZoom: 15,
              markers: markers,
              builder: (context, clusterMarkers) {
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.9),
                    border: Border.all(color: isDark ? const Color(0xFF1E293B) : Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 2))
                    ],
                  ),
                  child: Center(
                    child: Text(
                      clusterMarkers.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }),
        // Conditionally overlay the selected vehicle's individual marker and details popup balloon
        Obx(() {
          final selected = controller.selectedVehicle.value;
          final isPlayback = controller.isPlaybackActive.value;
          if (selected == null || !selected.isLocationValid || isPlayback) {
            return const SizedBox.shrink();
          }

          final statusColor = controller.getVehicleColor(selected);

          return MarkerLayer(
            markers: [
              // 1. Individual vehicle marker (rendered on top, never clustered!)
              Marker(
                point: LatLng(selected.lat, selected.lng),
                width: 90,
                height: 70,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 2, offset: Offset(0, 1))
                        ],
                        border: Border.all(color: statusColor, width: 1.5),
                      ),
                      child: Text(
                        selected.vehicleNo,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 3,
                          )
                        ],
                        border: Border.all(color: statusColor, width: 2.5),
                      ),
                      child: Icon(
                        Icons.local_shipping,
                        size: 16,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Balloon popup card anchored above the marker
              Marker(
                point: LatLng(selected.lat, selected.lng),
                width: 290,
                height: 250,
                alignment: Alignment.topCenter,
                child: MapVehiclePopup(vehicle: selected),
              ),
            ],
          );
        }),

        // 1. Interactive Dotted Polyline historical route path
        Obx(() {
          if (!controller.isPlaybackActive.value || controller.playbackPathPoints.isEmpty) {
            return const SizedBox.shrink();
          }
          return PolylineLayer(
            polylines: [
              Polyline(
                points: controller.playbackPathPoints,
                color: isDark ? Colors.blue.shade400 : Colors.blue.shade700,
                strokeWidth: 4.5,
                borderColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                borderStrokeWidth: 1.5,
                isDotted: true,
              ),
            ],
          );
        }),

        // 1. Interactive Dotted Polyline historical route path
        Obx(() {
          if (!controller.isPlaybackActive.value || controller.playbackPathPoints.isEmpty) {
            return const SizedBox.shrink();
          }
          return PolylineLayer(
            polylines: [
              Polyline(
                points: controller.playbackPathPoints,
                color: isDark ? Colors.blue.shade400 : Colors.blue.shade700,
                strokeWidth: 4.5,
                borderColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                borderStrokeWidth: 1.5,
                isDotted: true,
              ),
            ],
          );
        }),

        // 1.5 Directional Arrows along the playback path polyline (matching desktop UI arrows)
        Obx(() {
          if (!controller.isPlaybackActive.value || controller.playbackPathPoints.length < 2) {
            return const SizedBox.shrink();
          }

          final List<Marker> arrowMarkers = [];
          for (int i = 0; i < controller.playbackPathPoints.length - 1; i++) {
            final p1 = controller.playbackPathPoints[i];
            final p2 = controller.playbackPathPoints[i + 1];

            // Place an arrow marker at the midpoint between each segment
            final double midLat = (p1.latitude + p2.latitude) / 2;
            final double midLng = (p1.longitude + p2.longitude) / 2;

            // Calculate bearing angle in radians for precise arrowhead rotation!
            final double angle = math.atan2(p2.longitude - p1.longitude, p2.latitude - p1.latitude);

            arrowMarkers.add(
              Marker(
                point: LatLng(midLat, midLng),
                width: 20,
                height: 20,
                alignment: Alignment.center,
                child: Transform.rotate(
                  angle: angle,
                  child: Icon(
                    Icons.navigation_rounded,
                    size: 13,
                    color: isDark ? Colors.blue.shade300 : Colors.blue.shade800,
                  ),
                ),
              ),
            );
          }

          return MarkerLayer(markers: arrowMarkers);
        }),

        // 2. Custom Animated Live Tracking Pin overlay (Dynamic color changes based on speed)
        Obx(() {
          final isPlayback = controller.isPlaybackActive.value;
          final position = controller.playbackVehiclePosition.value;
          final selected = controller.selectedVehicle.value;

          if (!isPlayback || position == null) {
            return const SizedBox.shrink();
          }

          // DYNAMIC COLOR SWAP LOGIC
          final int speed = controller.playbackCurrentSpeed.value;
          Color stateColor = isDark ? Colors.blue.shade400 : Colors.blue.shade800; // Running (Blue)
          if (speed == 0) {
            stateColor = isDark ? Colors.red.shade400 : Colors.red.shade800; // Stopped (Red)
          } else if (speed < 65) {
            stateColor = isDark ? Colors.orange.shade400 : Colors.orange.shade800; // Idle (Orange)
          }

          return MarkerLayer(
            markers: [
              Marker(
                point: position,
                width: 100,
                height: 80,
                child: Column(
                  children: [
                    // Dynamic Speed bubble pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: stateColor, // Dynamic color applied here!
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 1.5))
                        ],
                      ),
                      child: Text(
                        '${selected?.vehicleNo ?? "Vehicle"} ($speed km/h)',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    // High-contrast dynamic vehicle circle
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: stateColor.withValues(alpha: 0.35),
                            blurRadius: 10,
                            spreadRadius: 4,
                          )
                        ],
                        border: Border.all(color: stateColor, width: 3.5),
                      ),
                      child: Icon(
                        Icons.local_shipping,
                        size: 18,
                        color: stateColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}