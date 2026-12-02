import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import '../models/job_sheet_models.dart';
import '../controllers/job_sheet_controller.dart';
import 'widgets/job_sheet_details_widgets.dart';
import 'widgets/job_sheet_details_tabs.dart';

class JobSheetDetailsScreen extends StatefulWidget {
  final JobSheetRecord? jobSheet;
  final String? appBarTitle;
  final String? category;

  const JobSheetDetailsScreen({
    super.key,
    this.jobSheet,
    this.appBarTitle,
    this.category,
  });

  @override
  State<JobSheetDetailsScreen> createState() => _JobSheetDetailsScreenState();
}

class _JobSheetDetailsScreenState extends State<JobSheetDetailsScreen> {
  JobSheetRecord? _record;
  String _effectiveTitle = 'Job Sheet Details';
  String _effectiveCategory = 'FLEET MAINTENANCE';
  bool _isLoadingDetails = false;
  Map<String, dynamic>? _fullDetails;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    final dynamic args = Get.arguments;
    if (args is JobSheetRecord) {
      _record = args;
    } else if (args is Map) {
      if (args['jobSheet'] is JobSheetRecord) {
        _record = args['jobSheet'];
      }
      if (args['appBarTitle'] != null) {
        _effectiveTitle = args['appBarTitle'].toString();
      } else if (args['title'] != null) {
        _effectiveTitle = args['title'].toString();
      }
      if (args['category'] != null) {
        _effectiveCategory = args['category'].toString();
      }
    } else {
      _record = widget.jobSheet;
      if (widget.appBarTitle != null) _effectiveTitle = widget.appBarTitle!;
      if (widget.category != null) _effectiveCategory = widget.category!;
    }

    if (_record != null && _record!.id.isNotEmpty) {
      _fetchDetails();
    }
  }

  Future<void> _fetchDetails() async {
    if (_record == null || _record!.id.isEmpty) return;
    setState(() => _isLoadingDetails = true);
    try {
      final controller = Get.isRegistered<JobSheetController>()
          ? Get.find<JobSheetController>()
          : Get.put(JobSheetController());
      final data = await controller.fetchJobSheetDetails(_record!.id);
      if (mounted) {
        setState(() {
          _fullDetails = data;
          _isLoadingDetails = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading full job sheet details: $e');
      if (mounted) setState(() => _isLoadingDetails = false);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'completed':
      case 'approved':
      case 'own':
        return const Color(0xFF047857);
      case 'draft':
        return const Color(0xFF6B21A8);
      case 'submitted':
        return const Color(0xFFB45309);
      case 'closed':
      case 'operationally_closed':
      case 'operationally closed':
      case 'cancelled':
        return const Color(0xFFDC2626);
      case 'under review':
      case 'under_review':
      case 'pending':
        return const Color(0xFF1D4ED8);
      default:
        return Colors.blueGrey;
    }
  }

  String _fmtDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final normalized = raw.contains(' ') && !raw.contains('T') ? raw.replaceFirst(' ', 'T') : raw;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        return DateFormat('dd-MMM-yy hh:mm a').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_record == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_effectiveTitle)),
        body: const Center(child: Text('No Job Sheet details available.')),
      );
    }

    final JobSheetRecord record = _record!;
    final statusText = record.status?['codeValue']?.toString().toUpperCase() ??
        (record.workshopType ?? 'OWN').toUpperCase();
    final statusColor = _statusColor(statusText);

    final complaints = (_fullDetails?['driverComplaints'] as List? ?? []);
    final ormList = (_fullDetails?['ormDetails'] as List? ?? []);
    final pmList = (_fullDetails?['preventiveMaintenances'] as List? ?? []);
    final mechanics = (_fullDetails?['mechanics'] as List? ?? []);
    final materials = (_fullDetails?['materialRequirements'] as List? ?? []);
    final attachments = (_fullDetails?['attachments'] as List? ?? []);

    return CommonCustomDetailsPage(
      appBarTitle: _effectiveTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: DefaultTabController(
        length: 6,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JobSheetReferenceHeader(
                      category: _effectiveCategory,
                      referenceNumber: record.jobSheetNumber,
                      badges: [
                        JobSheetDetailBadge.status(
                          text: statusText,
                          color: statusColor,
                        ),
                        JobSheetDetailBadge.tag(
                          text: record.workshopType ?? 'OWN',
                        ),
                        if (record.tripSheetNumber != null && record.tripSheetNumber!.isNotEmpty)
                          JobSheetDetailBadge.tag(
                            text: 'TS: ${record.tripSheetNumber}',
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    JobSheetMetricGrid(
                      cards: [
                        JobSheetMetricCard(
                          icon: Icons.directions_car_outlined,
                          label: 'Vehicle',
                          value: record.vehicleNumber ?? '—',
                          subtitle: (record.vehicleModelName != null && record.vehicleModelName!.trim().isNotEmpty)
                              ? record.vehicleModelName
                              : null,
                        ),
                        JobSheetMetricCard(
                          icon: Icons.build_outlined,
                          label: 'Workshop',
                          value: record.workshopType ?? 'OWN',
                          subtitle: record.workshopType == 'OWN' ? 'In-House' : record.vendorName,
                        ),
                        JobSheetMetricCard(
                          icon: Icons.location_on_outlined,
                          label: 'Location',
                          value: record.locationName ?? '—',
                          subtitle: null,
                        ),
                        JobSheetMetricCard(
                          icon: Icons.speed_outlined,
                          label: 'Odometer',
                          value: record.kmReading != null ? '${record.kmReading} KM' : '—',
                          subtitle: (record.kmRun != null && record.kmRun != record.kmReading)
                              ? 'Run: ${record.kmRun} KM'
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                tabBar: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: theme.primaryColor,
                  unselectedLabelColor: const Color(0xFF64748B),
                  indicatorColor: theme.primaryColor,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  tabs: [
                    const Tab(text: 'Overview'),
                    Tab(text: complaints.isNotEmpty ? 'Complaints (${complaints.length})' : 'Complaints'),
                    Tab(text: ormList.isNotEmpty ? 'ORM (${ormList.length})' : 'ORM'),
                    Tab(
                      text: (pmList.length + mechanics.length) > 0
                          ? 'Work List (${pmList.length + mechanics.length})'
                          : 'Work List',
                    ),
                    Tab(text: materials.isNotEmpty ? 'Materials (${materials.length})' : 'Materials'),
                    Tab(text: attachments.isNotEmpty ? 'Documents (${attachments.length})' : 'Documents'),
                  ],
                ),
              ),
            ),
          ],
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TabBarView(
              children: [
                _buildOverviewTab(record),
                JobSheetComplaintsTabView(complaints: complaints, isLoading: _isLoadingDetails),
                JobSheetOrmTabView(ormList: ormList, isLoading: _isLoadingDetails),
                JobSheetWorkListTabView(pmList: pmList, mechanics: mechanics, isLoading: _isLoadingDetails),
                JobSheetMaterialsTabView(materials: materials, isLoading: _isLoadingDetails),
                JobSheetDocumentsTabView(documents: attachments, isLoading: _isLoadingDetails),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(JobSheetRecord record) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        JobSheetSectionCard(
          title: 'Vehicle & Workshop Info',
          child: Column(
            children: [
              JobSheetDetailRow(
                label: 'Vehicle Number',
                value: record.vehicleNumber ?? '—',
                icon: Icons.directions_car_outlined,
                isHighlighted: true,
              ),
              JobSheetDetailRow(
                label: 'Vehicle Model',
                value: record.vehicleModelName ?? '—',
                icon: Icons.commute_outlined,
              ),
              JobSheetDetailRow(
                label: 'Workshop Type',
                value: record.workshopType ?? '—',
                icon: Icons.category_outlined,
              ),
              JobSheetDetailRow(
                label: 'Location Name',
                value: record.locationName ?? '—',
                icon: Icons.location_on_outlined,
              ),
              JobSheetDetailRow(
                label: 'Vendor Name',
                value: record.vendorName ?? '—',
                icon: Icons.store_outlined,
              ),
              if (record.totalTyres != null)
                JobSheetDetailRow(
                  label: 'Total Tyres',
                  value: '${record.totalTyres}',
                  icon: Icons.tire_repair_outlined,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        JobSheetSectionCard(
          title: 'Dates & Schedule',
          child: Column(
            children: [
              JobSheetDetailRow(
                label: 'Vehicle In Date',
                value: _fmtDateTime(record.vehicleInDate),
                icon: Icons.login_outlined,
              ),
              JobSheetDetailRow(
                label: 'Expected Completion',
                value: _fmtDateTime(record.expectedCompletionDate),
                icon: Icons.event_available_outlined,
              ),
              JobSheetDetailRow(
                label: 'Actual Completion',
                value: _fmtDateTime(record.actualCompletionDate),
                icon: Icons.check_circle_outline,
              ),
              JobSheetDetailRow(
                label: 'Vehicle Out Date',
                value: _fmtDateTime(record.vehicleOutDate),
                icon: Icons.logout_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        JobSheetProfileCard(
          title: 'DRIVER ASSIGNED',
          name: record.driverName ?? 'Unassigned Driver',
          subtitle: record.driverMobile != null && record.driverMobile!.isNotEmpty
              ? 'Contact: ${record.driverMobile}'
              : 'No contact information specified',
          avatarText: record.driverName,
          onPhoneTap: () {},
          onChatTap: () {},
        ),
        const SizedBox(height: 14),
        JobSheetSectionCard(
          title: 'Supervisors & Assignment',
          child: Column(
            children: [
              JobSheetDetailRow(
                label: 'Primary Supervisor',
                value: record.supervisorName ?? '—',
                icon: Icons.person_outline,
              ),
              JobSheetDetailRow(
                label: 'Body Supervisor',
                value: record.bodySupervisorName ?? '—',
                icon: Icons.person_outline,
              ),
              JobSheetDetailRow(
                label: 'Tyre Supervisor',
                value: record.tyreSupervisor?['nameCode']?.toString() ?? '—',
                icon: Icons.person_outline,
              ),
              JobSheetDetailRow(
                label: 'Created By',
                value: '${record.createdBy ?? "—"} (${record.createdByRole ?? "—"})',
                icon: Icons.badge_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        JobSheetSectionCard(
          title: 'Odometer Readings',
          child: Column(
            children: [
              JobSheetDetailRow(
                label: 'Current KM Reading',
                value: record.kmReading != null ? '${record.kmReading} KM' : '—',
                icon: Icons.speed_outlined,
                isHighlighted: true,
              ),
              JobSheetDetailRow(
                label: 'Previous KM Reading',
                value: record.prevKmReading != null ? '${record.prevKmReading} KM' : '—',
                icon: Icons.history_toggle_off_outlined,
              ),
              JobSheetDetailRow(
                label: 'Additional KM Run',
                value: record.addKmRun != null ? '${record.addKmRun} KM' : '—',
                icon: Icons.add_circle_outline,
              ),
              JobSheetDetailRow(
                label: 'Total KM Run',
                value: record.kmRun != null ? '${record.kmRun} KM' : '—',
                icon: Icons.timeline_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        JobSheetSectionCard(
          title: 'Remarks & Logs',
          child: Column(
            children: [
              if (record.tripSheetNumber != null && record.tripSheetNumber!.isNotEmpty)
                JobSheetDetailRow(
                  label: 'Trip Sheet No',
                  value: record.tripSheetNumber!,
                  icon: Icons.receipt_long_outlined,
                ),
              if (record.lastJobSheetNo != null && record.lastJobSheetNo!.isNotEmpty)
                JobSheetDetailRow(
                  label: 'Last Job Sheet No',
                  value: record.lastJobSheetNo!,
                  icon: Icons.history_outlined,
                ),
              JobSheetDetailRow(
                label: 'Remarks',
                value: record.remarks != null && record.remarks!.trim().isNotEmpty
                    ? record.remarks!
                    : 'No remarks recorded',
                icon: Icons.comment_outlined,
              ),
              JobSheetDetailRow(
                label: 'Created Date',
                value: _fmtDateTime(record.createdAt),
                icon: Icons.schedule_outlined,
              ),
              JobSheetDetailRow(
                label: 'Updated By',
                value: record.updateBy ?? '—',
                icon: Icons.edit_note_outlined,
              ),
              JobSheetDetailRow(
                label: 'Updated Date',
                value: _fmtDateTime(record.updateAt),
                icon: Icons.update_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate({required this.tabBar});

  @override
  double get minExtent => tabBar.preferredSize.height + 6;
  @override
  double get maxExtent => tabBar.preferredSize.height + 6;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFFFAFAFA),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return oldDelegate.tabBar != tabBar;
  }
}
