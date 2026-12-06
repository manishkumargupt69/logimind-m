import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import '../models/orm_models.dart';
import '../repositories/orm_repository.dart';
import 'orm_remark_chat_screen.dart';
import 'widgets/orm_details_widgets.dart';

class OrmDetailsScreen extends StatefulWidget {
  final OrmRecord? ormRecord;
  final String? appBarTitle;
  final String? category;

  const OrmDetailsScreen({
    super.key,
    this.ormRecord,
    this.appBarTitle,
    this.category,
  });

  @override
  State<OrmDetailsScreen> createState() => _OrmDetailsScreenState();
}

class _OrmDetailsScreenState extends State<OrmDetailsScreen> {
  final List<FormPartItem> _requestedParts = [];
  bool _isLoadingParts = false;
  String? _loadedOrmId;

  OrmRecord? _resolveRecord() {
    OrmRecord? effectiveRecord = widget.ormRecord;
    final dynamic args = Get.arguments;
    if (args is OrmRecord) {
      effectiveRecord = args;
    } else if (args is Map && args['ormRecord'] is OrmRecord) {
      effectiveRecord = args['ormRecord'];
    }
    return effectiveRecord;
  }

  @override
  void initState() {
    super.initState();
    final record = _resolveRecord();
    if (record != null && record.id.isNotEmpty) {
      _loadRequestedParts(record.id);
    }
  }

  Future<void> _loadRequestedParts(String ormId) async {
    if (_loadedOrmId == ormId) return;
    _loadedOrmId = ormId;

    setState(() {
      _isLoadingParts = true;
    });

    try {
      final repo = Get.isRegistered<OrmRepository>()
          ? Get.find<OrmRepository>()
          : Get.put(OrmRepository());
      final data = await repo.fetchOrmDetails(ormId);
      if (!mounted) return;

      final List<FormPartItem> parsedParts = [];
      if (data != null && data['parts'] is List) {
        for (final rawPart in (data['parts'] as List)) {
          if (rawPart is Map) {
            parsedParts.add(
              FormPartItem.fromJson(Map<String, dynamic>.from(rawPart)),
            );
          }
        }
      }

      setState(() {
        _requestedParts
          ..clear()
          ..addAll(parsedParts);
        _isLoadingParts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingParts = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'approved':
      case 'verified':
      case 'complete':
      case 'completed':
        return const Color(0xFF047857); // Green
      case 'draft':
      case 'pending':
        return const Color(0xFF6B21A8); // Purple
      case 'submitted':
      case 'active':
        return const Color(0xFFB45309); // Amber
      case 'rejected':
      case 'cancelled':
      case 'closed':
        return const Color(0xFFDC2626); // Red
      case 'under review':
      case 'under_review':
        return const Color(0xFF1D4ED8); // Blue
      default:
        return Colors.blueGrey;
    }
  }

  String _fmtDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final normalized =
          raw.contains(' ') && !raw.contains('T') ? raw.replaceFirst(' ', 'T') : raw;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        return DateFormat('dd-MMM-yyyy').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  String _fmtDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final normalized =
          raw.contains(' ') && !raw.contains('T') ? raw.replaceFirst(' ', 'T') : raw;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        return DateFormat('dd-MMM-yy hh:mm a').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  void _openChat(OrmRecord record, String vehicleNo) {
    Get.to(
      () => OrmRemarkChatScreen(
        ormId: record.id,
        ormNumber: record.ormNumber,
        vehicleNumber: vehicleNo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dynamic args = Get.arguments;

    OrmRecord? effectiveRecord = widget.ormRecord;
    String effectiveTitle = widget.appBarTitle ?? 'group.ormDetails'.tr;
    String effectiveCategory =
        widget.category ?? 'label.onRoadMaintenance'.tr.toUpperCase();

    if (args is OrmRecord) {
      effectiveRecord = args;
    } else if (args is Map) {
      if (args['ormRecord'] is OrmRecord) {
        effectiveRecord = args['ormRecord'];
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

    if (effectiveRecord == null) {
      return Scaffold(
        appBar: AppBar(title: Text(effectiveTitle)),
        body: Center(child: Text('orm.noDetailsAvailable'.tr)),
      );
    }

    final OrmRecord record = effectiveRecord;
    if (record.id.isNotEmpty && _loadedOrmId != record.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadRequestedParts(record.id);
      });
    }

    final statusText = record.status?.codeValue?.toUpperCase() ?? 'SUBMITTED';
    final statusColor = _statusColor(statusText);
    final vehicleNo = (record.vehicle?.vehicleNumber != null &&
            record.vehicle!.vehicleNumber.isNotEmpty)
        ? record.vehicle!.vehicleNumber
        : '—';
    final currencyFmt = NumberFormat('#,##,##0.00');

    return CommonCustomDetailsPage(
      appBarTitle: effectiveTitle,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openChat(record, vehicleNo),
        backgroundColor: const Color(0xFFF59E0B),
        elevation: 4,
        tooltip: 'orm.chatRemarks'.tr,
        child: const Icon(
          Icons.chat_bubble_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      children: [
        // 1. Reference Header
        OrmReferenceHeader(
          category: effectiveCategory,
          referenceNumber: record.ormNumber,
          badges: [
            OrmDetailBadge.status(
              text: statusText,
              color: statusColor,
            ),
            if (record.ormType?.codeValue != null &&
                record.ormType!.codeValue!.isNotEmpty)
              OrmDetailBadge.tag(
                text: record.ormType!.codeValue!,
              ),
            if (record.ormNature?.codeValue != null &&
                record.ormNature!.codeValue!.isNotEmpty)
              OrmDetailBadge.tag(
                text: record.ormNature!.codeValue!,
              ),
            if (record.tripsheetNo != null && record.tripsheetNo!.isNotEmpty)
              OrmDetailBadge.tag(
                text: 'TS: ${record.tripsheetNo}',
              ),
          ],
        ),
        const SizedBox(height: 10),

        // 2. Summary Metric Cards Grid (2x2)
        OrmMetricGrid(
          cards: [
            OrmMetricCard(
              icon: Icons.directions_car_outlined,
              label: 'label.vehicle'.tr,
              value: vehicleNo,
              subtitle: record.workGroup?.nameCode ??
                  record.workGroup?.itemGroupName ??
                  record.workGroup?.itemWorkSubGroup?.codeValue,
            ),
            OrmMetricCard(
              icon: Icons.build_circle_outlined,
              label: 'label.nature'.tr,
              value: record.ormNature?.codeValue ?? '—',
              subtitle: record.ormType?.codeValue ?? 'General',
            ),
            OrmMetricCard(
              icon: Icons.location_on_outlined,
              label: 'label.ORMPlace'.tr,
              value: record.ormPlace ?? '—',
              subtitle: (record.gpsLocation != null && record.gpsLocation != '-')
                  ? 'GPS: ${record.gpsLocation}'
                  : null,
            ),
            OrmMetricCard(
              icon: Icons.payments_outlined,
              label: 'placeholder.approxAmount'.tr,
              value: '₹${currencyFmt.format(record.approxAmount)}',
              subtitle: record.approvedAmount > 0
                  ? '${'label.approvedAmount'.tr}: ₹${currencyFmt.format(record.approvedAmount)}'
                  : 'orm.approvalPending'.tr,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 3. Route & Work Info Card
        OrmSectionCard(
          title: 'orm.routeAndWorkInfo'.tr,
          child: Column(
            children: [
              OrmDetailRow(
                label: 'label.vehicleNumber'.tr,
                value: vehicleNo,
                icon: Icons.directions_car_outlined,
                isHighlighted: true,
              ),
              OrmDetailRow(
                label: 'label.ORMType'.tr,
                value: record.ormType?.codeValue ?? '—',
                icon: Icons.category_outlined,
              ),
              OrmDetailRow(
                label: 'label.ORMNature'.tr,
                value: record.ormNature?.codeValue ?? '—',
                icon: Icons.build_outlined,
              ),
              OrmDetailRow(
                label: 'label.itemSubGroup'.tr,
                value: record.workGroup?.nameCode ??
                    record.workGroup?.itemGroupName ??
                    record.workGroup?.itemWorkSubGroup?.codeValue ??
                    '—',
                icon: Icons.work_outline,
              ),
              OrmDetailRow(
                label: 'label.ORMPlace'.tr,
                value: record.ormPlace ?? '—',
                icon: Icons.location_on_outlined,
              ),
              OrmDetailRow(
                label: 'label.gpsLocation'.tr,
                value: record.gpsLocation ?? '—',
                icon: Icons.map_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Requested Parts Card (View-Only)
        OrmSectionCard(
          title: 'orm.requestedParts'.tr,
          actionText: !_isLoadingParts && _requestedParts.isNotEmpty
              ? '${_requestedParts.length}'
              : null,
          actionIcon: !_isLoadingParts && _requestedParts.isNotEmpty
              ? Icons.handyman_outlined
              : null,
          child: _isLoadingParts
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    ),
                  ),
                )
              : _requestedParts.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'orm.noPartsRequested'.tr,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: _requestedParts
                          .map((part) => OrmRequestedPartCard(part: part))
                          .toList(),
                    ),
        ),
        const SizedBox(height: 14),

        // 5. Dates & Schedule Card
        OrmSectionCard(
          title: 'orm.datesAndSchedule'.tr,
          child: Column(
            children: [
              OrmDetailRow(
                label: 'label.ORMDate'.tr,
                value: _fmtDate(record.ormDate),
                icon: Icons.calendar_today_outlined,
              ),
              OrmDetailRow(
                label: 'label.createdAt'.tr,
                value: _fmtDateTime(record.createdAt),
                icon: Icons.access_time_outlined,
              ),
              if (record.verifiedDate != null &&
                  record.verifiedDate!.isNotEmpty)
                OrmDetailRow(
                  label: 'orm.verifiedDate'.tr,
                  value: _fmtDateTime(record.verifiedDate),
                  icon: Icons.event_available_outlined,
                ),
              if (record.updateAt != null && record.updateAt!.isNotEmpty)
                OrmDetailRow(
                  label: 'orm.updatedDate'.tr,
                  value: _fmtDateTime(record.updateAt),
                  icon: Icons.update_outlined,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 5. Driver Assigned Card
        OrmProfileCard(
          title: 'orm.driverAssigned'.tr.toUpperCase(),
          name: (record.driverName != null && record.driverName!.isNotEmpty)
              ? record.driverName!
              : 'orm.unassignedDriver'.tr,
          subtitle:
              record.tripsheetNo != null && record.tripsheetNo!.isNotEmpty
                  ? '${'label.tripsheetNo'.tr}: ${record.tripsheetNo}'
                  : 'orm.noTripSheetAssigned'.tr,
          avatarText: record.driverName,
          onChatTap: () => _openChat(record, vehicleNo),
        ),
        const SizedBox(height: 14),

        // 6. Supervisors & Assignment Card
        OrmSectionCard(
          title: 'orm.supervisorsAndAssignment'.tr,
          child: Column(
            children: [
              OrmDetailRow(
                label: 'label.maintenanceSupervisor'.tr,
                value: record.maintenanceSupervisorName ??
                    record.maintenanceSupervisor?.nameCode ??
                    '—',
                icon: Icons.person_outline,
              ),
              OrmDetailRow(
                label: 'label.tripsheetNo'.tr,
                value: record.tripsheetNo ?? '—',
                icon: Icons.description_outlined,
              ),
              OrmDetailRow(
                label: 'orm.createTripAdvance'.tr,
                value: record.createTripAdvanceForOrm
                    ? 'label.yes'.tr
                    : 'label.no'.tr,
                icon: Icons.monetization_on_outlined,
              ),
              OrmDetailRow(
                label: 'label.createdBy'.tr,
                value:
                    '${record.createdBy ?? "—"} (${record.createdByRole ?? "—"})',
                icon: Icons.badge_outlined,
              ),
              if (record.verifiedBy != null && record.verifiedBy!.isNotEmpty)
                OrmDetailRow(
                  label: 'label.verifiedBy'.tr,
                  value: record.verifiedBy!,
                  icon: Icons.verified_user_outlined,
                ),
              if (record.updateBy != null && record.updateBy!.isNotEmpty)
                OrmDetailRow(
                  label: 'label.updatedBy'.tr,
                  value: record.updateBy!,
                  icon: Icons.edit_note_outlined,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 7. Financials, Remarks & Approvals Card
        OrmSectionCard(
          title: 'orm.financialsAndApprovals'.tr,
          child: Column(
            children: [
              OrmDetailRow(
                label: 'placeholder.approxAmount'.tr,
                value: '₹${currencyFmt.format(record.approxAmount)}',
                icon: Icons.payments_outlined,
                isHighlighted: true,
              ),
              OrmDetailRow(
                label: 'label.approvedAmount'.tr,
                value: '₹${currencyFmt.format(record.approvedAmount)}',
                icon: Icons.price_check_outlined,
              ),
              OrmDetailRow(
                label: 'label.driverComments'.tr,
                value: record.driverComments != null &&
                        record.driverComments!.trim().isNotEmpty
                    ? record.driverComments!
                    : 'orm.noCommentsRecorded'.tr,
                icon: Icons.chat_bubble_outline,
              ),
              OrmDetailRow(
                label: 'label.fleetSupervisorRemarks'.tr,
                value: record.fleetSupervisorRemarks != null &&
                        record.fleetSupervisorRemarks!.trim().isNotEmpty
                    ? record.fleetSupervisorRemarks!
                    : 'orm.noRemarksRecorded'.tr,
                icon: Icons.comment_outlined,
              ),
              OrmDetailRow(
                label: 'label.maintenanceSupervisorRemarks'.tr,
                value: record.maintenanceSupervisorRemarks != null &&
                        record.maintenanceSupervisorRemarks!.trim().isNotEmpty
                    ? record.maintenanceSupervisorRemarks!
                    : 'orm.noRemarksRecorded'.tr,
                icon: Icons.comment_outlined,
              ),
              if (record.verificationRemarks != null &&
                  record.verificationRemarks!.trim().isNotEmpty)
                OrmDetailRow(
                  label: 'label.verificationRemarks'.tr,
                  value: record.verificationRemarks!,
                  icon: Icons.rate_review_outlined,
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
