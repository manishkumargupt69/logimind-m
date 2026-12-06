import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/operations/planning/tripPlanning/views/widgets/trip_planning_details_widgets.dart';
import '../controllers/trip_execution_detail_controller.dart';
import '../controllers/trip_execution_controller.dart';
import '../models/trip_execution_detail_model.dart';
import 'widgets/trip_execution_cn_dialog.dart';
import 'widgets/trip_execution_history_dialog.dart';
import 'widgets/trip_deps_incident_dialog.dart';
import 'widgets/trip_deps_history_dialog.dart';
import 'widgets/trip_transhipment_dialog.dart';
import 'widgets/trip_upload_pod_dialog.dart';
import 'widgets/trip_skip_reschedule_dialog.dart';
import 'widgets/trip_skip_loading_dialog.dart';
import 'widgets/trip_map_view_dialog.dart';
import 'widgets/trip_event_dialog.dart';
import 'widgets/stepper/trip_segment_stepper.dart';
import 'widgets/tabs/trip_consignments_tab.dart';
import 'widgets/tabs/trip_ghu_tab.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';

class TripExecutionDetailScreen extends StatefulWidget {
  final String tripId;
  final String? tripNumber;

  const TripExecutionDetailScreen({
    super.key,
    required this.tripId,
    this.tripNumber,
  });

  @override
  State<TripExecutionDetailScreen> createState() => _TripExecutionDetailScreenState();
}

class _TripExecutionDetailScreenState extends State<TripExecutionDetailScreen> {
  late final TripExecutionDetailController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      TripExecutionDetailController(
        tripId: widget.tripId,
        initialTripNumber: widget.tripNumber,
      ),
      tag: widget.tripId,
    );
  }

  @override
  void dispose() {
    Get.delete<TripExecutionDetailController>(tag: widget.tripId);
    super.dispose();
  }

  Widget _buildTranshipmentButton(TripRouteSegmentItem segment) {
    return InkWell(
      onTap: () => _showTranshipmentDialog(segment),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF59E0B)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.swap_vert_rounded,
              size: 13,
              color: Color(0xFFD97706),
            ),
            SizedBox(width: 4),
            Text(
              'Transhipment',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB45309),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapViewButton(List<TripRouteSegmentItem> segments) {
    return InkWell(
      onTap: () => _openTripMapViewDialog(segments),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF59E0B)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.map_outlined,
              size: 13,
              color: Color(0xFFD97706),
            ),
            SizedBox(width: 4),
            Text(
              'Map View',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB45309),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openTripMapViewDialog(List<TripRouteSegmentItem> segments) async {
    final tripNumberText = controller.tripNumber.value.isNotEmpty
        ? controller.tripNumber.value
        : widget.tripNumber;
    final result = await showDialog<bool>(
      context: context,
      useSafeArea: false,
      barrierDismissible: true,
      builder: (ctx) => TripMapViewDialog(
        tripNumber: tripNumberText,
        segments: segments,
        vehicle: controller.tripDetail.value?.vehicle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Obx(() {
      final tripNumberText = controller.tripNumber.value.isNotEmpty
          ? controller.tripNumber.value
          : widget.tripNumber ?? 'Trip Execution';
      final detail = controller.tripDetail.value;
      final currentSeg = controller.currentSegment;
      final segments = controller.routeSegments;

      return CommonCustomDetailsPage(
        appBarTitle: tripNumberText,
        appBarActions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: controller.isLoading.value ? null : () => controller.fetchTripDetails(),
          ),
        ],
        children: [
          if (controller.isLoading.value && detail == null) ...[
            const SizedBox(height: 80),
            const Center(child: CircularProgressIndicator()),
          ] else if (detail == null) ...[
            const SizedBox(height: 60),
            Center(
              child: Column(
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Failed to load trip details'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => controller.fetchTripDetails(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ] else ...[
            // ─── Reference Header ───────────────────────────────────────
            TripReferenceHeader(
              category: 'TRIP EXECUTION DETAIL',
              referenceNumber: tripNumberText,
              badges: [
                if (currentSeg != null && _canShowTranshipment(currentSeg))
                  _buildTranshipmentButton(currentSeg),
                _buildMapViewButton(segments),
              ],
            ),
            const SizedBox(height: 14),

            // ─── Trip Progress & Location Selector ─────────────────────
            if (segments.isNotEmpty) ...[
              TripSegmentStepper(
                controller: controller,
                segments: segments,
                onSkipPressed: _openSkipDialog,
              ),
              const SizedBox(height: 14),
            ],

            // ─── Consignments (CNs) Cards ────────────────────────────
            if (currentSeg != null) ...[
              _buildConsignmentsSection(currentSeg, theme),
            ] else ...[
              CommonCard(
                bodyPadding: const EdgeInsets.all(24),
                child: const Center(
                  child: Text(
                    'No route segments found for this trip.',
                    style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ],
      );
    });
  }

  // ─── Consignments / GHUs Section ─────────────────────────────────────────
  Widget _buildConsignmentsSection(TripRouteSegmentItem segment, ThemeData theme) {
    return Obx(() {
      final isGhuWise = controller.isGhuWise.value && segment.hasArrived;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: (isGhuWise ? const Color(0xFFD97706) : theme.primaryColor).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        isGhuWise ? Icons.document_scanner_outlined : Icons.receipt_long_rounded,
                        size: 16,
                        color: isGhuWise ? const Color(0xFFD97706) : theme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isGhuWise
                            ? 'Scan View (${segment.ghuItems.length} GHUs)'
                            : 'Consignments (${segment.consignments.length})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // + Event Pill Button
                    InkWell(
                      onTap: _showTripAddEventDialog,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: const Text(
                          '+ Event',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D4ED8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // History Pill Button
                    InkWell(
                      onTap: _showDispatchedHistoryDialog,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 13,
                              color: Color(0xFFD97706),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'History',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (controller.canSkipLoading(segment)) ...[
                      InkWell(
                        onTap: () => _openSkipLoadingDialog(segment),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFFDBA74)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.fast_forward_rounded,
                                size: 13,
                                color: Color(0xFFEA580C),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Skip',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFEA580C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],

                  // Scan / CN List Toggle Pill Button (Matches browser UI: [Scan] / [CN List])
                  InkWell(
                    onTap: () => controller.toggleViewMode(segment),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isGhuWise ? const Color(0xFFEFF6FF) : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isGhuWise ? const Color(0xFFBFDBFE) : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isGhuWise ? Icons.receipt_long_rounded : Icons.qr_code_scanner_rounded,
                            size: 13,
                            color: isGhuWise ? const Color(0xFF1D4ED8) : const Color(0xFFB45309),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isGhuWise ? 'CN List' : 'Scan',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isGhuWise ? const Color(0xFF1D4ED8) : const Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

          // Content body based on toggle mode
          if (!isGhuWise)
            TripConsignmentsTab(
              controller: controller,
              segment: segment,
              onOpenCnDialog: _openCnDialog,
              onOpenDepsDialog: _openDepsDialog,
              onOpenDepsHistoryDialog: _openDepsHistoryDialog,
              onOpenUploadPodDialog: _openUploadPodDialog,
            )
          else
            TripGhuTab(
              controller: controller,
              segment: segment,
              onOpenScannedExecutionDialog: _openScannedExecutionDialog,
              onOpenDepsDialog: _openDepsDialog,
            ),
        ],
      );
    });
  }

  void _openScannedExecutionDialog(
    TripRouteSegmentItem segment,
    List<TripGhuExecutionItem> scannedGhus,
    String opPrefix,
  ) {
    if (controller.isSegmentFinished(segment)) {
      SnackbarHelper.showWarning(
        'This location is already completed or skipped. Actions are disabled.',
        title: 'Action Disabled',
      );
      return;
    }
    if (!segment.hasArrived) {
      SnackbarHelper.showWarning(
        'Please mark vehicle arrival before performing ${opPrefix.toLowerCase()}.',
        title: 'Arrival Required',
      );
      return;
    }
    if (scannedGhus.isEmpty) {
      SnackbarHelper.showWarning(
        'No GHUs scanned yet. Please scan at least one GHU item.',
        title: 'Scan Required',
      );
      return;
    }
    Get.dialog(
      TripExecutionCnDialog(
        segment: segment,
        scannedGhus: scannedGhus,
        eventType: opPrefix.toUpperCase(),
        controller: controller,
      ),
    );
  }

  void _openDepsHistoryDialog(TripConsignmentItem cn) {
    Get.dialog(
      TripDepsHistoryDialog(
        cnId: cn.effectiveCnId,
        cnNumber: cn.cnNumber,
        controller: controller,
      ),
      barrierDismissible: true,
    );
  }

  void _openSkipLoadingDialog(TripRouteSegmentItem segment) {
    Get.dialog(
      TripSkipLoadingDialog(
        segment: segment,
        controller: controller,
      ),
      barrierDismissible: true,
    );
  }

  void _openCnDialog(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    if (controller.isSegmentFinished(segment)) {
      SnackbarHelper.showWarning(
        'This location is already completed or skipped. Actions are disabled.',
        title: 'Action Disabled',
      );
      return;
    }
    if (!segment.hasArrived) {
      SnackbarHelper.showWarning(
        'Please mark vehicle arrival before performing ${cn.type.toLowerCase()}.',
        title: 'Arrival Required',
      );
      return;
    }
    Get.dialog(
      TripExecutionCnDialog(
        segment: segment,
        consignment: cn,
        controller: controller,
      ),
    );
  }

  void _openDepsDialog(TripConsignmentItem cn, {String? packageNumber}) {
    final cleanPkgNumber = (packageNumber != null &&
            packageNumber.trim().isNotEmpty &&
            packageNumber != '-' &&
            packageNumber != '—')
        ? packageNumber.trim()
        : cn.effectiveGhuNumber;

    Get.dialog(
      TripDepsIncidentDialog(
        cnId: cn.effectiveCnId,
        docNumber: cn.cnNumber,
        packageNumber: cleanPkgNumber,
        damagePurpose: cn.isLoad ? 'loading' : 'receipt',
        controller: controller,
      ),
      barrierDismissible: false,
    );
  }

  void _openUploadPodDialog(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    Get.dialog(
      TripUploadPodDialog(
        segment: segment,
        consignment: cn,
        controller: controller,
      ),
      barrierDismissible: false,
    );
  }

  void _openSkipDialog(TripRouteSegmentItem segment) {
    Get.dialog(
      TripSkipRescheduleDialog(
        tripId: widget.tripId,
        segment: segment,
        controller: controller,
      ),
      barrierDismissible: false,
    );
  }

  bool _canShowTranshipment(TripRouteSegmentItem segment) {
    if (controller.isSegmentFinished(segment)) {
      return false;
    }
    final isLastPoint = controller.routeSegments.isNotEmpty &&
        (controller.routeSegments.last.id == segment.id ||
            controller.routeSegments.last.sequence == segment.sequence);
    if (isLastPoint && segment.hasArrived) {
      return false;
    }
    return true;
  }

  // ─── Event History Dialog ─────────────────────────────────────────────────
  void _showTripAddEventDialog() {
    Get.dialog(
      TripEventDialog(
        controller: controller,
      ),
      barrierDismissible: false,
    );
  }

  void _showDispatchedHistoryDialog() {
    Get.dialog(
      TripExecutionHistoryDialog(
        routeSegments: controller.routeSegments,
        tripEvents: controller.tripDetail.value?.tripEvents,
      ),
      barrierDismissible: true,
    );
  }

  // ─── Transhipment Dialog ───────────────────────────────────────────────────
  Future<void> _showTranshipmentDialog(TripRouteSegmentItem segment) async {
    if (controller.isSegmentFinished(segment)) {
      SnackbarHelper.showWarning(
        'Transhipment cannot be initiated on a completed or skipped stop.',
        title: 'Action Disabled',
      );
      return;
    }
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => TripTranshipmentDialog(
        tripId: controller.tripId,
        tripNumber: controller.tripNumber.value.isNotEmpty
            ? controller.tripNumber.value
            : (widget.tripNumber ?? ''),
        onSuccess: () {
          if (Get.isRegistered<TripExecutionController>()) {
            Get.find<TripExecutionController>().refreshList();
          }
          if (mounted) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            } else {
              Get.back();
            }
          }
        },
        segment: segment,
        controller: controller,
      ),
    );
  }
}
