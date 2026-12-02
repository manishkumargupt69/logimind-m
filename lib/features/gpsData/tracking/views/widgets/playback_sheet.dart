import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import '../../models/live_tracking_model.dart';
import '../../controllers/tracking_controller.dart';
import 'tracking_date_picker_helper.dart';

void showPlaybackSheet(Vehicle vehicle) {
  final controller = Get.find<TrackingController>();
  final isDark = Get.isDarkMode;

  void loadPlayback() {
    controller.fetchPlaybackData(
      vehicleId: vehicle.id,
      vehicleNo: vehicle.vehicleNo,
      fromDate: controller.formatDateTimeForApi(controller.playbackFromDate.value),
      toDate: controller.formatDateTimeForApi(controller.playbackToDate.value),
    );
  }

  // Focus on vehicle and trigger initial playback fetch
  controller.focusOnVehicle(vehicle);
  loadPlayback();

  Get.bottomSheet(
    Obx(() => Container(
      height: 350,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Header: Vehicle Title + Dynamic Status Badge + Close
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.play_circle_fill_rounded, color: isDark ? Colors.blue.shade300 : AppColors.primary, size: 20),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          vehicle.vehicleNo,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Status Badge (Stopped / Running) matching browser
                      Obx(() {
                        final isRunning = controller.playbackCurrentSpeed.value > 0;
                        final statusText = isRunning ? 'Running' : 'Stopped';
                        final statusColor = isRunning ? Colors.green.shade700 : Colors.red.shade700;
                        final statusBg = isRunning
                            ? (isDark ? Colors.green.withValues(alpha: 0.2) : Colors.green.shade50)
                            : (isDark ? Colors.red.withValues(alpha: 0.2) : Colors.red.shade50);

                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isRunning ? Colors.green.shade300 : Colors.red.shade300,
                              width: 0.7,
                            ),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.grey, size: 22),
                  onPressed: () {
                    controller.exitPlaybackMode();
                    Get.back();
                  },
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.8, color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),

          // Loading indicator while fetching
          if (controller.isPlaybackFetching.value)
            LinearProgressIndicator(
              minHeight: 2.5,
              backgroundColor: isDark ? Colors.grey.shade800 : Colors.blue.shade50,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ALWAYS-VISIBLE DATE RANGE FILTER: FROM [Date ðŸ“…]  TO [Date ðŸ“…]  [ðŸ”]
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateFilterBox(
                          label: 'FROM',
                          dateTimeObs: controller.playbackFromDate,
                          isDark: isDark,
                          onTap: () async {
                            final picked = await pickTrackingDateTime(
                              Get.context!,
                              controller.playbackFromDate.value,
                              DateTime.now().subtract(const Duration(days: 90)),
                              controller.playbackToDate.value,
                              isDark,
                            );
                            if (picked != null) {
                              controller.playbackFromDate.value = picked;
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildDateFilterBox(
                          label: 'TO',
                          dateTimeObs: controller.playbackToDate,
                          isDark: isDark,
                          onTap: () async {
                            final picked = await pickTrackingDateTime(
                              Get.context!,
                              controller.playbackToDate.value,
                              controller.playbackFromDate.value,
                              DateTime.now(),
                              isDark,
                            );
                            if (picked != null) {
                              controller.playbackToDate.value = picked;
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Search button hitting /tracking/playback API
                      Obx(() => Container(
                        height: 33,
                        width: 35,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.blue.shade700 : AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Search Playback',
                          icon: controller.isPlaybackFetching.value
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.search_rounded, color: Colors.white, size: 18),
                          onPressed: controller.isPlaybackFetching.value ? null : loadPlayback,
                        ),
                      )),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Error Notice if API failed
                  if (controller.playbackErrorMessage.value.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade300, width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: Colors.red.shade700, size: 15),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              controller.playbackErrorMessage.value,
                              style: TextStyle(fontSize: 10.5, color: Colors.red.shade700, fontWeight: FontWeight.w500),
                            ),
                          ),
                          TextButton(
                            onPressed: loadPlayback,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(40, 22),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Retry', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),

                  // SPEED & FORMATTED TIMESTAMP PILL (Centered)
                  Center(
                    child: Obx(() {
                      final speed = controller.playbackCurrentSpeed.value;
                      final formattedTime = _formatTelemetryTime(controller.playbackCurrentTime.value);

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.speed_rounded, size: 12.5, color: isDark ? Colors.blue.shade300 : AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              '$speed km/h',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: Text('â€¢', style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                            ),
                            Icon(Icons.access_time_rounded, size: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                            const SizedBox(width: 3.5),
                            Text(
                              formattedTime,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 4),

                  // DISTANCE COVERED / LEFT (TOTAL) (Centered)
                  Center(
                    child: Obx(() {
                      final summary = controller.playbackData.value?.summary;
                      final totalDist = summary?.totalDistanceKm ?? 0.0;
                      final totalDistStr = '${totalDist.toStringAsFixed(2)} total';

                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded, size: 11.5, color: Colors.green.shade600),
                            const SizedBox(width: 3),
                            Text(
                              '${controller.playbackKmDone.value} km covered',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.green.shade300 : Colors.green.shade700,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text('/', style: TextStyle(fontSize: 9.5, color: Colors.grey.shade400)),
                            ),
                            Icon(Icons.flag_rounded, size: 11.5, color: Colors.red.shade600),
                            const SizedBox(width: 3),
                            Text(
                              '${controller.playbackKmLeft.value} km left',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.red.shade300 : Colors.red.shade700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '($totalDistStr)',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),

                  // HISTORICAL STATS CARD (RUNNING | TOTAL DIST | STOPPED)
                  Obx(() {
                    final summary = controller.playbackData.value?.summary;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat('RUNNING', summary?.runningTime ?? '0h 0m', Colors.blue.shade700, isDark),
                          Container(width: 1, height: 20, color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                          _buildStat('TOTAL DIST', '${summary?.totalDistanceKm.toStringAsFixed(1) ?? '0.0'} KM', Colors.teal.shade700, isDark),
                          Container(width: 1, height: 20, color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                          _buildStat('STOPPED', summary?.stoppedTime ?? '0h 0m', Colors.red.shade700, isDark),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),

                  // CORE ACTIONS BAR (Reset, Stop, Play/Pause, Speed pills 1x, 2x, 5x, 10x)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Reset Button
                      OutlinedButton.icon(
                        onPressed: controller.isPlaybackLoaded.value
                            ? () {
                                controller.stopPlayback();
                                if (controller.playbackPathPoints.isNotEmpty) {
                                  controller.mapController.move(controller.playbackPathPoints.first, controller.mapController.camera.zoom);
                                }
                              }
                            : null,
                        icon: Icon(
                          Icons.replay_rounded,
                          size: 13,
                          color: isDark ? Colors.blue.shade300 : AppColors.primary,
                        ),
                        label: Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.blue.shade300 : AppColors.primary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          backgroundColor: isDark ? Colors.blue.withValues(alpha: 0.15) : Colors.blue.shade50,
                          side: BorderSide(
                            color: isDark ? Colors.blue.shade800 : Colors.blue.shade200,
                            width: 1.1,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),

                      // Stop Button
                      IconButton(
                        icon: const Icon(Icons.stop_circle_rounded, size: 30),
                        color: controller.isPlaybackLoaded.value
                            ? (isDark ? Colors.blueGrey.shade300 : Colors.blueGrey.shade800)
                            : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                        onPressed: controller.isPlaybackLoaded.value ? () => controller.stopPlayback() : null,
                      ),

                      // Play/Pause Circular Button
                      GestureDetector(
                        onTap: controller.isPlaybackLoaded.value
                            ? () => controller.isPlaybackPlaying.value ? controller.pausePlayback() : controller.startPlayback()
                            : null,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: controller.isPlaybackLoaded.value
                                ? (isDark ? Colors.blue.shade300 : AppColors.primary)
                                : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            controller.isPlaybackPlaying.value ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),

                      // Speed Pill Segment Controls (1x, 2x, 5x, 10x)
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [1, 2, 5, 10].map((s) {
                            final bool isActive = controller.playbackSpeedMultiplier.value == s;
                            return GestureDetector(
                              onTap: controller.isPlaybackLoaded.value ? () => controller.setPlaybackSpeed(s) : null,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isActive && controller.isPlaybackLoaded.value
                                      ? (isDark ? Colors.blue.shade300 : AppColors.primary)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${s}x',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: isActive && controller.isPlaybackLoaded.value
                                        ? Colors.white
                                        : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // TIMELINE SEEK BAR SLIDER (Start Time | Slider | Percent)
                  Obx(() {
                    final startTimeStr = controller.playbackRoutePoints.isNotEmpty
                        ? controller.playbackRoutePoints.first.time
                        : (controller.playbackData.value?.summary.startTime ?? '');

                    return Row(
                      children: [
                        Text(
                          startTimeStr.isNotEmpty ? startTimeStr.split(' ').last : '00:00',
                          style: TextStyle(
                            fontSize: 9,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 3.0,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
                              activeTrackColor: isDark ? Colors.blue.shade300 : AppColors.primary,
                              inactiveTrackColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                              thumbColor: isDark ? Colors.blue.shade300 : AppColors.primary,
                            ),
                            child: Slider(
                              value: controller.playbackProgress.value,
                              onChanged: controller.isPlaybackLoaded.value ? (val) => controller.seekPlayback(val) : null,
                            ),
                          ),
                        ),
                        Text(
                          '${(controller.playbackProgress.value * 100).round()}%',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: isDark ? Colors.blue.shade300 : AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    ),),
    isDismissible: false,
    enableDrag: false,
    barrierColor: Colors.transparent,
  );
}

String _formatTelemetryTime(String raw) {
  if (raw.isEmpty) return '--';
  try {
    final dt = DateTime.parse(raw);
    return DateFormat('dd-MMM-yyyy hh:mm:ss a').format(dt);
  } catch (_) {
    return raw;
  }
}

Widget _buildStat(String label, String value, Color color, bool isDark) {
  final safeColor = isDark
      ? (color == Colors.blue.shade700 ? Colors.blue.shade300
      : color == Colors.teal.shade700 ? Colors.teal.shade300
      : color == Colors.red.shade700 ? Colors.red.shade300
      : color)
      : color;

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: safeColor,
        ),
      ),
    ],
  );
}

Widget _buildDateFilterBox({
  required String label,
  required Rx<DateTime> dateTimeObs,
  required bool isDark,
  required VoidCallback onTap,
}) {
  final format = DateFormat('dd-MMM-yyyy hh:mm a');

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6.5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300, width: 0.8),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          Expanded(
            child: Obx(() => Text(
              format.format(dateTimeObs.value),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              overflow: TextOverflow.ellipsis,
            )),
          ),
          Icon(Icons.calendar_month_rounded, size: 12, color: isDark ? Colors.blue.shade300 : AppColors.primary),
        ],
      ),
    ),
  );
}
