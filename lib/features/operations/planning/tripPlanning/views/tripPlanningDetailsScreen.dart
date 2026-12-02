import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/tripPlanningModels.dart';
import 'widgets/trip_planning_details_widgets.dart';
import 'package:transportation/features/operations/execution/tripExecution/models/trip_execution_detail_model.dart';
import 'package:transportation/features/operations/execution/tripExecution/repositories/trip_execution_detail_repository.dart';
import 'package:transportation/features/operations/execution/tripExecution/views/widgets/trip_map_view_dialog.dart';
import 'package:transportation/features/operations/execution/tripExecution/controllers/trip_execution_controller.dart';
import 'package:transportation/features/operations/execution/tripExecution/views/widgets/trip_execution_action_dialogs.dart';

class TripPlanningDetailsScreen extends StatelessWidget {
  final TripPlanningRecord? trip;
  final String? appBarTitle;
  final String? category;

  const TripPlanningDetailsScreen({
    super.key,
    this.trip,
    this.appBarTitle,
    this.category,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'released':
      case 'ended':
        return const Color(0xFF137333); // Green
      case 'started':
      case 'allocated':
      case 'in transit':
        return const Color(0xFF1565C0); // Blue
      case 'submitted':
      case 'quotation received':
      case 'created':
        return const Color(0xFFB06000); // Orange
      case 'cancelled':
        return const Color(0xFFC5221F); // Red
      default:
        return Colors.grey;
    }
  }

  String _fmtDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd-MMM-yy hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  String _fmtDateShort(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd-MMM-yy').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dynamic args = Get.arguments;

    TripPlanningRecord? effectiveTrip = this.trip;
    String effectiveTitle = appBarTitle ?? 'Trip Details';
    String effectiveCategory = category ?? 'SHIPMENT REFERENCE';

    if (args is TripPlanningRecord) {
      effectiveTrip = args;
    } else if (args is Map) {
      if (args['trip'] is TripPlanningRecord) {
        effectiveTrip = args['trip'];
      }
      if (args['appBarTitle'] != null) {
        effectiveTitle = args['appBarTitle'].toString();
      } else if (args['title'] != null) {
        effectiveTitle = args['title'].toString();
      }
      if (args['category'] != null) {
        effectiveCategory = args['category'].toString();
      }
    }

    if (effectiveTrip == null) {
      return Scaffold(
        appBar: AppBar(title: Text(effectiveTitle)),
        body: const Center(child: Text('No trip details available.')),
      );
    }

    final TripPlanningRecord trip = effectiveTrip;
    final statusText = trip.status?.codeValue ?? 'Created';
    final statusColor = _statusColor(statusText);

    final vehicleNo = (trip.vehicleNumber != null &&
            trip.vehicleNumber!.trim().isNotEmpty &&
            trip.vehicleNumber != 'null')
        ? trip.vehicleNumber!.trim()
        : (trip.vehicle?.vehicleNumber != null &&
                trip.vehicle!.vehicleNumber!.trim().isNotEmpty &&
                trip.vehicle!.vehicleNumber != 'null')
            ? trip.vehicle!.vehicleNumber!.trim()
            : null;

    final vehicleType = (trip.vehicleType?.vehicleType != null &&
            trip.vehicleType!.vehicleType!.trim().isNotEmpty &&
            trip.vehicleType!.vehicleType != 'null')
        ? trip.vehicleType!.vehicleType!.trim()
        : (vehicleNo != null ? 'Vehicle' : 'No Vehicle');

    final driverText = (trip.driverName != null &&
            trip.driverName!.trim().isNotEmpty &&
            trip.driverName != 'null')
        ? trip.driverName!.trim()
        : (trip.driver?.nameCode != null &&
                trip.driver!.nameCode!.trim().isNotEmpty &&
                trip.driver!.nameCode != 'null')
            ? trip.driver!.nameCode!.trim()
            : null;

    final driverContact = (trip.driverContact != null &&
            trip.driverContact!.trim().isNotEmpty &&
            trip.driverContact != 'null')
        ? trip.driverContact!.trim()
        : null;

    final ownership = (trip.ownershipType != null &&
            trip.ownershipType!.trim().isNotEmpty &&
            trip.ownershipType != 'null')
        ? trip.ownershipType!.trim()
        : null;

    final createdBy = (trip.createdBy != null &&
            trip.createdBy!.trim().isNotEmpty &&
            trip.createdBy != 'null')
        ? trip.createdBy!.trim()
        : '—';

    return CommonCustomDetailsPage(
      appBarTitle: effectiveTitle,
      children: [
        // Reference Header for Trip Planning
        TripReferenceHeader(
          category: effectiveCategory,
          referenceNumber: trip.tripNumber,
          badges: [
            TripDetailBadge.status(
              text: statusText,
              color: statusColor,
            ),
            TripDetailBadge.tag(
              text: 'ID: ${trip.tripSheet?.tripSheetNumber ?? "—"}',
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Summary Info Cards Grid
        TripMetricGrid(
          cards: [
            TripMetricCard(
              icon: Icons.alt_route_rounded,
              label: 'Distance',
              value: '${trip.routeKm} KM',
              subtitle: 'Planned Route Length',
            ),
            TripMetricCard(
              icon: Icons.local_shipping_outlined,
              label: 'Vehicle',
              value: vehicleType,
              subtitle: vehicleNo != null ? 'Plate: $vehicleNo' : 'No Vehicle Assigned',
            ),
            TripMetricCard(
              icon: Icons.business_outlined,
              label: 'Ownership',
              value: ownership != null
                  ? (ownership == 'Own' ? 'In-House Fleet' : 'Market Fleet')
                  : '—',


              subtitle: ownership != null ? 'Ownership Type: $ownership' : 'Ownership: Unspecified',
            ),
            TripMetricCard(
              icon: Icons.access_time_rounded,
              label: 'Schedule',
              value: _fmtDateShort(trip.startDate),
              subtitle: 'Departure Time',
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Route Milestones Card
        TripSectionCard(
          title: 'Route Milestones',
          actionText: 'View Map',
          actionIcon: Icons.map_outlined,
          onActionTap: () => _openMapView(context, trip),
          child: _buildMilestoneTimeline(context, trip),
        ),
        const SizedBox(height: 20),

        // Driver Card
        TripProfileCard(
          title: driverText != null ? 'DRIVER ASSIGNED' : 'DRIVER',
          name: driverText ?? 'Unassigned',
          subtitle:
              driverText != null ? (driverContact != null ? 'Contact: $driverContact' : 'Driver Assigned') : 'No driver assigned to this trip',
          avatarText: driverText ?? '—',
          onPhoneTap: (driverText != null && driverContact != null) ? () {} : null,
          onChatTap: driverText != null ? () {} : null,
        ),
        const SizedBox(height: 12),

        // Manager Card
        TripSectionCard(
          title: 'CREATOR / MANAGER',
          contentPadding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.blueGrey.shade100,
                    child: Text(
                      createdBy != '—' ? createdBy.substring(0, 1).toUpperCase() : 'M',
                      style: TextStyle(
                        color: Colors.blueGrey.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          createdBy,
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Created: ${_fmtDateShort(trip.createdAt)}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Hub Scan Sessions',
                    style: TextStyle(
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openTablePopup(
                      context,
                      'Hub Scan Sessions',
                      _buildHubScanSessionsTable(trip.hubScanSessions),
                      badgeText: '${trip.hubScanSessions.length} Sessions',
                    ),
                    child: Text(
                      'View Details',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Action Options Grid
        const Text(
          'ACTION & DETAILS',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TripActionGrid(
          tiles: [
            TripActionTile(
              title: 'Scan CN',
              icon: Icons.qr_code_scanner,
              color: Colors.indigo,
              onTap: () => _openTablePopup(
                context,
                'CN Trackings',
                _buildCnTrackingsTable(trip.bookingJobs),
                badgeText: '${trip.bookingJobs.length} Jobs',
              ),
            ),
            TripActionTile(
              title: 'Documents',
              icon: Icons.folder_open_outlined,
              color: Colors.teal,
              onTap: () => _openTablePopup(
                context,
                'Handlers & Equipments',
                _buildHandlersTable(trip.tripHandlers),
                badgeText: '${trip.tripHandlers.length} Handlers',
              ),
            ),
            TripActionTile(
              title: 'Hub Loading',
              icon: Icons.unarchive_outlined,
              color: Colors.orange,
              onTap: () => _openTablePopup(
                context,
                'Hub Loading',
                _buildHubLoadingTable(trip.hubLoadings),
                badgeText: '${trip.hubLoadings.length} Loadings',
              ),
            ),
            TripActionTile(
              title: 'Receiving',
              icon: Icons.archive_outlined,
              color: Colors.green,
              onTap: () => _openTablePopup(
                context,
                'Hub Receiving',
                _buildHubReceivingTable(trip.hubReceivings),
                badgeText: '${trip.hubReceivings.length} Receivings',
              ),
            ),
            TripActionTile(
              title: 'Tracking',
              icon: Icons.history_toggle_off_outlined,
              color: Colors.cyan,
              onTap: () => _openTablePopup(
                context,
                'Trip Events',
                _buildEventsTable(trip.tripEvents),
                badgeText: '${trip.tripEvents.length} Events',
              ),
            ),
            TripActionTile(
              title: 'Cancel Trip',
              icon: Icons.cancel_outlined,
              color: Colors.red,
              onTap: () {
                if (!Get.isRegistered<TripExecutionController>()) {
                  Get.put(TripExecutionController());
                }
                Get.dialog(ExecutionCancelTripDialog(trip: trip));
              },
            ),
          ],
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  // Dynamic Timeline Generator
  Widget _buildMilestoneTimeline(BuildContext context, TripPlanningRecord trip) {
    final theme = Theme.of(context);
    final List<Widget> timelineItems = [];

    // Fallback: If no sub-jobs planned, build standard Source -> Transit -> Destination timeline
    if (trip.bookingJobs.isEmpty) {
      timelineItems.add(_buildMilestoneStopNode(
        title: trip.source,
        subtitle: 'Origin Hub',
        time: _fmtDate(trip.startDate),
        isCompleted: true,
        isLast: false,
        theme: theme,
      ));
      timelineItems.add(_buildMilestoneTransitNode(
        title: 'Transit: ${trip.source} to ${trip.destination}',
        subtitle: 'Leg Behavior: Linehaul',
        status: 'In Progress',
        isLast: false,
      ));
      timelineItems.add(_buildMilestoneStopNode(
        title: trip.destination,
        subtitle: 'Destination Terminal',
        time: 'ETA: ${_fmtDate(trip.routeEta ?? trip.endDate)}',
        isCompleted: false,
        isLast: true,
        theme: theme,
      ));
    } else {
      // Loop through planned jobs to build the milestone sequence
      for (int index = 0; index < trip.bookingJobs.length; index++) {
        final job = trip.bookingJobs[index];
        final isLast = index == trip.bookingJobs.length - 1;

        timelineItems.add(_buildMilestoneStopNode(
          title: job.jobName ?? 'Stop Hub',
          subtitle: '${job.from ?? ""} to ${job.to ?? ""}',
          time: 'Seq: ${job.sequence}',
          isCompleted: job.status?.toLowerCase() == 'closed',
          isLast: isLast && job.legBehavior == null,
          theme: theme,
        ));

        if (job.legBehavior != null) {
          timelineItems.add(_buildMilestoneTransitNode(
            title: 'Transit Segment',
            subtitle: 'Leg Behavior: ${job.legBehavior}',
            status: job.status ?? 'Pending',
            isLast: isLast,
          ));
        }
      }
    }

    return Column(
      children: timelineItems,
    );
  }

  void _openMapView(BuildContext context, TripPlanningRecord trip) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    List<TripRouteSegmentItem> segments = [];
    Map<String, dynamic>? vehicleMap;

    if (trip.id.isNotEmpty) {
      try {
        final repo = TripExecutionDetailRepository();
        final detail = await repo.fetchTripDetails(trip.id);
        if (detail != null) {
          segments = detail.routeSegments;
          vehicleMap = detail.vehicle;
        }
      } catch (e) {
        debugPrint('Error fetching trip details for map: $e');
      } finally {
        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      }
    } else {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    if (segments.isEmpty && trip.bookingJobs.isNotEmpty) {
      for (int i = 0; i < trip.bookingJobs.length; i++) {
        final job = trip.bookingJobs[i];
        segments.add(
          TripRouteSegmentItem(
            rawJson: {
              'lat': job.sourceLatitude ?? job.consignorLatitude,
              'lng': job.sourceLongitude ?? job.consignorLongitude,
              'destinationLat': job.destinationLatitude ?? job.consigneeLatitude,
              'destinationLng': job.destinationLongitude ?? job.consigneeLongitude,
            },
            id: job.id,
            tripId: trip.id,
            sequence: job.sequence > 0 ? job.sequence : (i + 1),
            location: (job.jobLocation != null && job.jobLocation!.isNotEmpty)
                ? job.jobLocation!
                : ((job.from != null && job.from!.isNotEmpty)
                    ? job.from!
                    : (job.jobName ?? 'Stop ${i + 1}')),
            pickupWeight: job.totalWeight,
            deliveryWeight: 0.0,
            balanceWeight: 0.0,
            distance: job.distance > 0 ? job.distance : job.totalDistance,
            duration: 0,
            loadCns: [],
            unloadCns: [],
            operationEvents: [],
          ),
        );
      }
    }

    if (vehicleMap == null && trip.vehicleNumber != null) {
      vehicleMap = {'vehicleNumber': trip.vehicleNumber};
    }

    if (context.mounted) {
      showDialog(
        context: context,
        useSafeArea: false,
        barrierDismissible: true,
        builder: (ctx) => TripMapViewDialog(
          tripNumber: trip.tripNumber,
          segments: segments,
          vehicle: vehicleMap,
        ),
      );
    }
  }

  // Milestone Stop Node (Hub stop point)
  Widget _buildMilestoneStopNode({
    required String title,
    required String subtitle,
    required String time,
    required bool isCompleted,
    required bool isLast,
    required ThemeData theme,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Line & Circle Indicator
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? theme.primaryColor : Colors.white,
                  border: Border.all(
                    color: isCompleted ? theme.primaryColor : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.location_on,
                    size: 13,
                    color: isCompleted ? Colors.white : Colors.grey.shade400,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.grey.shade200,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // Content Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Milestone Transit Node (Connecting line segment)
  Widget _buildMilestoneTransitNode({
    required String title,
    required String subtitle,
    required String status,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Line & Icon indicator
          Column(
            children: [
              Expanded(
                child: Container(
                  width: 2,
                  color: Colors.grey.shade200,
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.grey.shade300, width: 1.5),
                ),
                child: const Center(
                  child: Icon(
                    Icons.local_shipping,
                    size: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: isLast ? Colors.transparent : Colors.grey.shade200,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),

          // Content Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    status,
                    style: TextStyle(
                      color: Colors.blueGrey.shade600,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openTablePopup(
    BuildContext context,
    String title,
    Widget tableWidget, {
    String? badgeText,
  }) {
    showCommonFormDialog(
      context: context,
      title: title,
      badgeText: badgeText,
      maxWidth: 600,
      showFooter: true,
      showCloseButton: true,
      closeButtonText: 'Close',
      contentPadding: const EdgeInsets.all(12),
      content: SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: tableWidget,
        ),
      ),
    );
  }

  Widget _buildEmptyPlaceholder() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox, size: 48, color: Colors.grey.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          const Text(
            'No Rows To Show',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // --- TABLES GENERATION FOR POPUPS ---

  Widget _buildCnTrackingsTable(List<TripBookingJob> list) {
    if (list.isEmpty) return _buildEmptyPlaceholder();
    return DataTable(
      columns: const [
        DataColumn(label: Text('Job Name')),
        DataColumn(label: Text('Seq')),
        DataColumn(label: Text('From')),
        DataColumn(label: Text('To')),
        DataColumn(label: Text('Pkgs')),
        DataColumn(label: Text('Weight')),
        DataColumn(label: Text('Volume')),
        DataColumn(label: Text('Status')),
      ],
      rows: list.map((job) {
        return DataRow(cells: [
          DataCell(Text(job.jobName ?? '-')),
          DataCell(Text(job.sequence.toString())),
          DataCell(Text(job.from ?? '-')),
          DataCell(Text(job.to ?? '-')),
          DataCell(Text(job.totalPackages.toString())),
          DataCell(Text('${job.totalWeight.toStringAsFixed(3)} Ton')),
          DataCell(Text('${job.totalVolume} m³')),
          DataCell(Text(job.status ?? '-')),
        ]);
      }).toList(),
    );
  }

  Widget _buildHubLoadingTable(List<dynamic> list) {
    if (list.isEmpty) return _buildEmptyPlaceholder();
    return DataTable(
      columns: const [
        DataColumn(label: Text('Hub Loading ID')),
        DataColumn(label: Text('Loading Date')),
        DataColumn(label: Text('Total Weight')),
        DataColumn(label: Text('Total Volume')),
      ],
      rows: list.map((item) {
        return DataRow(cells: [
          DataCell(Text(item['id']?.toString() ?? '-')),
          DataCell(Text(item['loadingDate']?.toString() ?? '-')),
          DataCell(Text('${(double.tryParse(item['totalWeight']?.toString() ?? '') ?? 0.0).toStringAsFixed(3)} Ton')),
          DataCell(Text('${item['totalVolume'] ?? 0} m³')),
        ]);
      }).toList(),
    );
  }

  Widget _buildHubReceivingTable(List<dynamic> list) {
    if (list.isEmpty) return _buildEmptyPlaceholder();
    return DataTable(
      columns: const [
        DataColumn(label: Text('Hub Receiving ID')),
        DataColumn(label: Text('Receiving Date')),
        DataColumn(label: Text('Total Weight')),
        DataColumn(label: Text('Total Volume')),
      ],
      rows: list.map((item) {
        return DataRow(cells: [
          DataCell(Text(item['id']?.toString() ?? '-')),
          DataCell(Text(item['receivingDate']?.toString() ?? '-')),
          DataCell(Text('${(double.tryParse(item['totalWeight']?.toString() ?? '') ?? 0.0).toStringAsFixed(3)} Ton')),
          DataCell(Text('${item['totalVolume'] ?? 0} m³')),
        ]);
      }).toList(),
    );
  }

  Widget _buildHubScanSessionsTable(List<dynamic> list) {
    if (list.isEmpty) return _buildEmptyPlaceholder();
    return DataTable(
      columns: const [
        DataColumn(label: Text('Session ID')),
        DataColumn(label: Text('Scan Date')),
        DataColumn(label: Text('Scanned Packages')),
        DataColumn(label: Text('Status')),
      ],
      rows: list.map((item) {
        return DataRow(cells: [
          DataCell(Text(item['id']?.toString() ?? '-')),
          DataCell(Text(item['scanDate']?.toString() ?? '-')),
          DataCell(Text(item['scannedPackages']?.toString() ?? '0')),
          DataCell(Text(item['status']?.toString() ?? '-')),
        ]);
      }).toList(),
    );
  }

  Widget _buildHandlersTable(List<TripPlanningHandler> list) {
    final details = list.expand((h) => h.details).toList();
    if (details.isEmpty) return _buildEmptyPlaceholder();
    return DataTable(
      columns: const [
        DataColumn(label: Text('Role')),
        DataColumn(label: Text('Employee Name')),
        DataColumn(label: Text('Contact')),
        DataColumn(label: Text('Code')),
      ],
      rows: details.map((d) {
        return DataRow(cells: [
          DataCell(Text(d.role?.roleName ?? '-')),
          DataCell(Text(d.handlerInfo?.employeeName ?? '-')),
          DataCell(Text(d.handlerInfo?.employeeContact ?? '-')),
          DataCell(Text(d.handlerInfo?.empCode ?? '-')),
        ]);
      }).toList(),
    );
  }

  Widget _buildEventsTable(List<TripEvent> list) {
    if (list.isEmpty) return _buildEmptyPlaceholder();
    return DataTable(
      columns: const [
        DataColumn(label: Text('Event Name')),
        DataColumn(label: Text('Event Date')),
      ],
      rows: list.map((e) {
        return DataRow(cells: [
          DataCell(Text(e.eventName ?? '-')),
          DataCell(Text(e.eventDate ?? '-')),
        ]);
      }).toList(),
    );
  }
}