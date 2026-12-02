import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/tripPlanningFormController.dart';

class RouteMapSheet extends StatefulWidget {
  const RouteMapSheet({super.key});

  @override
  State<RouteMapSheet> createState() => _RouteMapSheetState();
}

class _RouteMapSheetState extends State<RouteMapSheet> {
  late final MapController _mapController;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    // Auto-fit bounds of the route after the map is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = Get.find<TripPlanningFormController>();
      final points = controller.routeStopsList
          .map((stop) => LatLng(stop.latitude, stop.longitude))
          .toList();
      if (points.isNotEmpty) {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 100),
          ),
        );
      }
      if (controller.polylinePoints.isEmpty && controller.routeStopsList.length >= 2) {
        await controller.fetchRoutePolylineIfEmpty();
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TripPlanningFormController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: Get.height, // 100% full screen height
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
      ),
      child: SafeArea(
        child: Obx(() {
          // Reactively calculate points inside Obx so map updates on reorder
          final points = controller.routeStopsList
              .map((stop) => LatLng(stop.latitude, stop.longitude))
              .toList();

          return Stack(
            children: [
              // 1. Full Screen Map Viewport
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: points.isNotEmpty ? points.first : const LatLng(20.5937, 78.9629),
                  initialZoom: 6.0,
                  maxZoom: 18.0,
                  minZoom: 3.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: isDark
                        ? 'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}'
                        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.logimind.transportation',
                  ),

                  // Route polyline path
                  if (points.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: controller.polylinePoints.isNotEmpty
                              ? controller.polylinePoints
                              : points,
                          color: theme.primaryColor,
                          strokeWidth: 4.5,
                          borderColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                          borderStrokeWidth: 1.5,
                        ),
                      ],
                    ),

                  // Stop markers (Sequence numbered)
                  if (points.isNotEmpty)
                    MarkerLayer(
                      markers: List.generate(controller.routeStopsList.length, (index) {
                        final stop = controller.routeStopsList[index];
                        final isFirst = index == 0;
                        final isLast = index == controller.routeStopsList.length - 1;

                        return Marker(
                          point: LatLng(stop.latitude, stop.longitude),
                          width: 40,
                          height: 40,
                          child: Column(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isFirst
                                      ? const Color(0xFF2E7D32) // Source S (Green)
                                      : isLast
                                          ? const Color(0xFFC62828) // Destination D (Red)
                                          : theme.primaryColor, // Intermediate (Primary color)
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    )
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    isFirst
                                        ? 'S'
                                        : isLast
                                            ? 'D'
                                            : '${index}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                ],
              ),

              // 1.5. Floating Map Viewport Controls (Re-center GPS, Zoom In, Zoom Out)
              Positioned(
                right: 16,
                top: 110,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Re-center/GPS target button
                    GestureDetector(
                      onTap: () {
                        if (points.isNotEmpty) {
                          _mapController.fitCamera(
                            CameraFit.bounds(
                              bounds: LatLngBounds.fromPoints(points),
                              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 100),
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            )
                          ],
                          border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
                        ),
                        child: Icon(Icons.gps_fixed, color: theme.primaryColor),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        final double nextZoom = (_mapController.camera.zoom + 1.0).clamp(3.0, 18.0);
                        _mapController.move(_mapController.camera.center, nextZoom);
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            )
                          ],
                          border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
                        ),
                        child: Icon(Icons.add, color: colorScheme.onSurface),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        final double nextZoom = (_mapController.camera.zoom - 1.0).clamp(3.0, 18.0);
                        _mapController.move(_mapController.camera.center, nextZoom);
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            )
                          ],
                          border: Border.all(color: colorScheme.outline.withOpacity(0.15)),
                        ),
                        child: Icon(Icons.remove, color: colorScheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Floating Top Header panel (Metrics summary & Close)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      )
                    ],
                    border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Route Map',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.directions, size: 14, color: theme.primaryColor),
                                const SizedBox(width: 4),
                                Text(
                                  '${controller.totalRouteDistance.value.toStringAsFixed(2)} Km',
                                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 12),
                                Icon(Icons.access_time, size: 14, color: theme.primaryColor),
                                const SizedBox(width: 4),
                                Text(
                                  controller.totalRouteDuration.value,
                                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close),
                        style: IconButton.styleFrom(
                          backgroundColor: colorScheme.surfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Sliding Stops Timeline Card
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: _isExpanded ? Get.height * 0.5 : 80, // 80px when collapsed, 50% height when expanded
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      // Pull indicator bar
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colorScheme.onSurface.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Stop list header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Route stops sequence',
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${controller.routeStopsList.length} Stops',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Toggle Expand/Collapse button
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _isExpanded = !_isExpanded;
                                    });
                                  },
                                  icon: Icon(
                                    _isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                                    color: theme.primaryColor,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_isExpanded) const Divider(height: 16),

                      // Stops timeline sequence list (With Reorderable Drag-and-Drop)
                      if (_isExpanded)
                        Expanded(
                          child: ReorderableListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: controller.routeStopsList.length,
                            onReorder: controller.reorderStops,
                            buildDefaultDragHandles: false,
                            proxyDecorator: (child, index, animation) {
                              return AnimatedBuilder(
                                animation: animation,
                                builder: (context, _) {
                                  final double animValue = Curves.easeInOut.transform(animation.value);
                                  final double elevation = 0.0 + (8.0 - 0.0) * animValue;
                                  return Material(
                                    elevation: elevation,
                                    borderRadius: BorderRadius.circular(16),
                                    color: Colors.transparent,
                                    shadowColor: Colors.black.withOpacity(0.15),
                                    child: child,
                                  );
                                },
                              );
                            },
                            itemBuilder: (context, index) {
                              final stop = controller.routeStopsList[index];
                              final isFirst = index == 0;
                              final isLast = index == controller.routeStopsList.length - 1;

                              final ValueKey itemKey = ValueKey('sheet_${index}_${stop.locationName}_${stop.latitude}_${stop.longitude}');

                              return IntrinsicHeight(
                                key: itemKey,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isFirst
                                                ? const Color(0xFF2E7D32) // Source S (Green)
                                                : isLast
                                                    ? const Color(0xFFC62828) // Destination D (Red)
                                                    : theme.primaryColor, // Intermediate (Primary color)
                                          ),
                                          child: Center(
                                            child: Text(
                                              isFirst
                                                  ? 'S'
                                                  : isLast
                                                      ? 'D'
                                                      : '${index}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (!isLast)
                                          Expanded(
                                            child: Container(
                                              width: 2,
                                              color: Colors.grey.shade300,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.only(bottom: 16),
                                        padding: const EdgeInsets.only(left: 4, top: 2, bottom: 8),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    stop.locationName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14,
                                                      color: Colors.black87,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  if (!isLast && stop.eta != '- (0)') ...[
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      'Travel: ${stop.eta.replaceAll(' (', ' (').replaceAll(')', ')')}',
                                                      style: TextStyle(
                                                        color: Colors.blue.shade800,
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),

                                            // Drag Handle (Shown only for intermediate stops)
                                            if (!isFirst && !isLast)
                                              ReorderableDragStartListener(
                                                index: index,
                                                child: Icon(
                                                  Icons.drag_indicator,
                                                  color: colorScheme.onSurface.withOpacity(0.35),
                                                  size: 20,
                                                ),
                                              )
                                            else
                                              const SizedBox(width: 20), // Placeholder spacer
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}