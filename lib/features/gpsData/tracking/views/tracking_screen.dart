import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/drawer/drawer_main/flutter_zoom_drawer.dart';
import '../controllers/tracking_controller.dart';
import 'widgets/tracking_map_widget.dart';
import 'widgets/tracking_filters_panel.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject or retrieve the reactive state controller
    final controller = Get.isRegistered<TrackingController>()
        ? Get.find<TrackingController>()
        : Get.put(TrackingController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      drawerEnableOpenDragGesture: false,
      appBar: AppBar(
        title: Text(
          'live_tracking'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        elevation: 2,
        centerTitle: false,
        leading: Builder(
          builder: (ctx) => Navigator.canPop(ctx)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(ctx).pop(),
                )
              : IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => ZoomDrawer.of(ctx)?.toggle(),
                ),
        ),
        actions: [
          Obx(
            () => controller.isSilentLoading.value
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    onPressed: () => controller.fetchLiveTracking(showFullLoader: false),
                  ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => controller.fetchLiveTracking(showFullLoader: true),
                    child: const Text('Retry Connection'),
                  ),
                ],
              ),
            ),
          );
        }

        return Stack(
          children: [
            // 1. Interactive Map Widget
            const TrackingMapWidget(),

            // 2. Expandable Top Panel (Filters & Fleet List)
            const TrackingFiltersPanel(),

            // 3. Repositioned Interactive Zoom Panel (Respects expanded/collapsed states)
            Obx(() {
              final isPlayback = controller.isPlaybackActive.value;
              final isPlaybackExpanded = controller.isPlaybackExpanded.value;
              final isDetailsOpen = controller.isDetailsSheetOpen.value;

              double bottomPosition = 90.0;
              if (isPlayback) {
                bottomPosition = isPlaybackExpanded ? 386.0 : 226.0;
              } else if (isDetailsOpen) {
                bottomPosition = 346.0;
              }

              return Positioned(
                right: 16,
                bottom: bottomPosition,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoom_in',
                      onPressed: () {
                        final currentZoom = controller.mapController.camera.zoom;
                        controller.mapController.move(
                          controller.mapController.camera.center,
                          (currentZoom + 1).clamp(3.0, 18.0),
                        );
                      },
                      backgroundColor: isDark
                          ? const Color(0xFF1E293B)
                          : Colors.white.withValues(alpha: 0.9),
                      foregroundColor: AppColors.primary,
                      child: const Icon(Icons.add, size: 20),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'zoom_out',
                      onPressed: () {
                        final currentZoom = controller.mapController.camera.zoom;
                        controller.mapController.move(
                          controller.mapController.camera.center,
                          (currentZoom - 1).clamp(3.0, 18.0),
                        );
                      },
                      backgroundColor: isDark
                          ? const Color(0xFF1E293B)
                          : Colors.white.withValues(alpha: 0.9),
                      foregroundColor: AppColors.primary,
                      child: const Icon(Icons.remove, size: 20),
                    ),
                  ],
                ),
              );
            }),

            // 4. Dynamic Map/Satellite switcher (Respects expanded/collapsed states)
            Obx(() {
              final isPlayback = controller.isPlaybackActive.value;
              final isPlaybackExpanded = controller.isPlaybackExpanded.value;
              final isDetailsOpen = controller.isDetailsSheetOpen.value;
              final isSatellite = controller.isSatelliteMode.value;

              double bottomPosition = 90.0;
              if (isPlayback) {
                bottomPosition = isPlaybackExpanded ? 386.0 : 226.0;
              } else if (isDetailsOpen) {
                bottomPosition = 346.0;
              }

              return Positioned(
                left: 16,
                bottom: bottomPosition,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => controller.isSatelliteMode.value = false,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: !isSatellite ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Map',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: !isSatellite
                                  ? Colors.white
                                  : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.isSatelliteMode.value = true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSatellite ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Satellite',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSatellite
                                  ? Colors.white
                                  : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}
