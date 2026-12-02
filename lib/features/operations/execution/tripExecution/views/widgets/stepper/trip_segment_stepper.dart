import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/trip_execution_detail_controller.dart';
import '../../../models/trip_execution_detail_model.dart';
import '../trip_execution_event_dialog.dart';

class TripSegmentStepper extends StatelessWidget {
  final TripExecutionDetailController controller;
  final List<TripRouteSegmentItem> segments;
  final void Function(TripRouteSegmentItem segment) onSkipPressed;

  const TripSegmentStepper({
    super.key,
    required this.controller,
    required this.segments,
    required this.onSkipPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTripProgressBar(segments),
        const SizedBox(height: 12),
        _buildLocationSelector(segments, Theme.of(context)),
      ],
    );
  }

  // ─── Trip Progress Bar ────────────────────────────────────────────────────
  Widget _buildTripProgressBar(List<TripRouteSegmentItem> segments) {
    final totalCount = segments.length;
    final completedCount = segments
        .asMap()
        .entries
        .where((entry) => controller.isSegmentCompleted(entry.key))
        .length;
    final double progress = totalCount > 0 ? (completedCount / totalCount).clamp(0.0, 1.0) : 0.0;
    final int percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left: Icon + Label
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E5BBA).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  size: 14,
                  color: Color(0xFF2E5BBA),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'TRIP PROGRESS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),

          // Center: In-between Progress Bar
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(begin: 0.0, end: progress),
                builder: (context, val, _) {
                  return LinearProgressIndicator(
                    value: val,
                    minHeight: 7,
                    backgroundColor:
                        Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      percent == 100 ? const Color(0xFF10B981) : const Color(0xFF2E5BBA),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Right: Badge (Count + %)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: percent == 100
                  ? const Color(0xFFECFDF5)
                  : (percent > 0 ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: percent == 100
                    ? const Color(0xFFA7F3D0)
                    : (percent > 0 ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0)),
              ),
            ),
            child: Text(
              '$completedCount/$totalCount ($percent%)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: percent == 100
                    ? const Color(0xFF059669)
                    : (percent > 0 ? const Color(0xFF2563EB) : const Color(0xFF64748B)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Location Selector Dropdown & Actions ────────────────────────────────
  Widget _buildLocationSelector(List<TripRouteSegmentItem> segments, ThemeData theme) {
    return Obx(() {
      final selectedIdx = controller.selectedSegmentIndex.value;
      final currentSegment = controller.currentSegment;
      final canArrive = controller.canSegmentArrive(selectedIdx);
      final canDepart = controller.canSegmentDepart(selectedIdx);
      final isLastStop = controller.isLastSegment(selectedIdx);
      final isCompleted = controller.isSegmentCompleted(selectedIdx);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dropdown & Arrive Action Row
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode ? const Color(0xFF0F172A) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: selectedIdx >= 0 && selectedIdx < segments.length ? selectedIdx : 0,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                      selectedItemBuilder: (ctx) {
                        return segments.map((seg) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              seg.displaySequenceAndLocation,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: segments.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final seg = entry.value;
                        final isSelectable = controller.isSegmentSelectable(idx);

                        return DropdownMenuItem<int>(
                          value: idx,
                          enabled: isSelectable,
                          child: Text(
                            seg.displaySequenceAndLocation,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelectable ? FontWeight.w600 : FontWeight.normal,
                              color: isSelectable ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null && controller.isSegmentSelectable(val)) {
                          controller.selectSegment(val);
                        }
                      },
                    ),
                  ),
                ),
              ),
              if (currentSegment != null &&
                  !currentSegment.hasArrived &&
                  !controller.isSegmentSkipped(currentSegment)) ...[
                const SizedBox(width: 6),
                SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          canArrive ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: canArrive
                        ? () => Get.dialog(
                              TripExecutionEventDialog(
                                segment: currentSegment,
                                eventType: 'ARRIVE',
                                controller: controller,
                              ),
                            )
                        : null,
                    icon: Icon(
                      canArrive ? Icons.location_on_rounded : Icons.lock_outline_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Arrive',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (controller.canSegmentSkip(selectedIdx)) ...[
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 42,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor:
                            canArrive ? const Color(0xFFFEF2F2) : const Color(0xFFF1F5F9),
                        foregroundColor:
                            canArrive ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
                        side: BorderSide(
                          color: canArrive ? const Color(0xFFEF4444) : const Color(0xFFCBD5E1),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: canArrive ? () => onSkipPressed(currentSegment) : null,
                      icon: Icon(
                        Icons.fast_forward_rounded,
                        size: 15,
                        color: canArrive ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
                      ),
                      label: Text(
                        'Skip',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: canArrive ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ),
                ],
              ] else if (currentSegment != null && controller.isSegmentSkipped(currentSegment)) ...[
                const SizedBox(width: 6),
                Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.skip_next_rounded, size: 16, color: Color(0xFF64748B)),
                      SizedBox(width: 4),
                      Text(
                        'Skipped',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (currentSegment != null && currentSegment.hasArrived && canDepart) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Get.dialog(
                      TripExecutionEventDialog(
                        segment: currentSegment,
                        eventType: 'DEPARTURE',
                        controller: controller,
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                    label: const Text(
                      'Departure',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Timestamps row if recorded
          if (currentSegment != null &&
              (currentSegment.hasArrived || currentSegment.hasDeparted)) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (currentSegment.hasArrived)
                  Expanded(
                    child: _buildTimeChip(
                      label: 'Arrived At',
                      time: currentSegment.formattedArrivedAt ?? '—',
                      icon: Icons.login_rounded,
                      color: const Color(0xFF0284C7),
                    ),
                  ),
                if (controller.isSegmentLoadingSkipped(currentSegment) && !currentSegment.hasDeparted) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTimeChip(
                      label: 'Loading Skipped',
                      time: currentSegment.formattedLastEventAt ?? '—',
                      icon: Icons.fast_forward_rounded,
                      color: const Color(0xFFD97706),
                    ),
                  ),
                ],
                if (currentSegment.hasArrived && currentSegment.hasDeparted)
                  const SizedBox(width: 8),
                if (currentSegment.hasDeparted)
                  Expanded(
                    child: _buildTimeChip(
                      label: 'Departed At',
                      time: currentSegment.formattedDepartedAt ?? '—',
                      icon: Icons.logout_rounded,
                      color: const Color(0xFF059669),
                    ),
                  ),
              ],
            ),
          ],

          // If skipped banner
          if (currentSegment != null && controller.isSegmentSkipped(currentSegment)) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.skip_next_rounded, size: 18, color: Color(0xFF64748B)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This location has been skipped. Actions for this location are disabled.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // If locked note
          if (currentSegment != null &&
              !controller.isSegmentSkipped(currentSegment) &&
              !currentSegment.hasArrived &&
              !controller.isPreviousDeparted(selectedIdx) &&
              selectedIdx > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFD97706)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Please depart from Stop $selectedIdx before arriving here.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Stop Completed (when departed or destination arrived)
          if (currentSegment != null &&
              !controller.isSegmentSkipped(currentSegment) &&
              isCompleted) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF059669)),
                  const SizedBox(width: 6),
                  Text(
                    isLastStop ? 'Destination Reached (Stop Completed)' : 'Stop Completed',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildTimeChip({
    required String label,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            time,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
