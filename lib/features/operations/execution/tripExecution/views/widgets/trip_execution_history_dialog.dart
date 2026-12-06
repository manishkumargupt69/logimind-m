import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import '../../models/trip_execution_detail_model.dart';

class TripEventHistoryItem {
  final int sequence;
  final String location;
  final String eventType;
  final String cnNumber;
  final DateTime? eventDateTime;
  final String recordedBy;
  final String remarks;

  TripEventHistoryItem({
    required this.sequence,
    required this.location,
    required this.eventType,
    required this.cnNumber,
    this.eventDateTime,
    required this.recordedBy,
    required this.remarks,
  });

  String get formattedDateTime {
    if (eventDateTime == null) return '-';
    final dt = eventDateTime!;
    return DateFormat('dd-MMM-yyyy hh:mm a').format(dt.isUtc ? dt.toLocal() : dt);
  }
}

class TripExecutionHistoryDialog extends StatefulWidget {
  final List<TripRouteSegmentItem> routeSegments;
  final List<dynamic>? tripEvents;

  const TripExecutionHistoryDialog({
    super.key,
    this.routeSegments = const [],
    this.tripEvents,
  });

  @override
  State<TripExecutionHistoryDialog> createState() => _TripExecutionHistoryDialogState();
}

class _TripExecutionHistoryDialogState extends State<TripExecutionHistoryDialog> {
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();
  // By default show Cards view on mobile
  bool _isTableView = false;

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  List<TripEventHistoryItem> _extractEventHistory() {
    final List<TripEventHistoryItem> items = [];

    for (final seg in widget.routeSegments) {
      // Collect CN numbers associated with this segment (load & unload)
      final List<String> segmentCns = [];
      for (final cn in seg.loadCns) {
        final num = (cn is Map ? cn['cnNumber'] : null)?.toString();
        if (num != null && num.isNotEmpty && !segmentCns.contains(num)) {
          segmentCns.add(num);
        }
      }
      for (final cn in seg.unloadCns) {
        final num = (cn is Map ? cn['cnNumber'] : null)?.toString();
        if (num != null && num.isNotEmpty && !segmentCns.contains(num)) {
          segmentCns.add(num);
        }
      }
      final defaultCnString = segmentCns.isNotEmpty ? segmentCns.join(', ') : '-';

      if (seg.operationEvents.isNotEmpty) {
        for (final ev in seg.operationEvents) {
          final cn = (ev.cnNumber != null && ev.cnNumber!.isNotEmpty)
              ? ev.cnNumber!
              : defaultCnString;
          final recordedBy = ev.createdBy.isNotEmpty ? ev.createdBy : '-';
          final remarks = ev.remarks.isNotEmpty ? ev.remarks : '-';

          items.add(TripEventHistoryItem(
            sequence: seg.sequence > 0 ? seg.sequence : 1,
            location: seg.location.isNotEmpty ? seg.location : 'Segment',
            eventType: ev.eventType.isNotEmpty ? ev.eventType : 'EVENT',
            cnNumber: cn,
            eventDateTime: ev.eventDateTime,
            recordedBy: recordedBy,
            remarks: remarks,
          ));
        }
      } else {
        // Fallback if operationEvents is not populated, but arrived/departed timestamps exist
        if (seg.vehicleArrivedAt != null) {
          items.add(TripEventHistoryItem(
            sequence: seg.sequence > 0 ? seg.sequence : 1,
            location: seg.location.isNotEmpty ? seg.location : 'Segment',
            eventType: 'ARRIVE',
            cnNumber: defaultCnString,
            eventDateTime: seg.vehicleArrivedAt,
            recordedBy: '-',
            remarks: '-',
          ));
        }
        if (seg.vehicleDepartedAt != null) {
          items.add(TripEventHistoryItem(
            sequence: seg.sequence > 0 ? seg.sequence : 1,
            location: seg.location.isNotEmpty ? seg.location : 'Segment',
            eventType: 'DEPARTURE',
            cnNumber: defaultCnString,
            eventDateTime: seg.vehicleDepartedAt,
            recordedBy: '-',
            remarks: seg.rawJson['remarks']?.toString() ?? '-',
          ));
        }
      }
    }

    // Fallback to top-level tripEvents if items is empty
    if (items.isEmpty && widget.tripEvents != null && widget.tripEvents!.isNotEmpty) {
      int seq = 1;
      for (final rawTe in widget.tripEvents!) {
        final Map? te = rawTe is Map ? rawTe : (rawTe is dynamic && rawTe.raw is Map ? rawTe.raw as Map : null);
        if (te != null) {
          final eventType = te['eventCode']?.toString() ??
              (te['eventName'] is Map ? (te['eventName']['codeValue'] ?? te['eventName']['nameCode'])?.toString() : te['eventName']?.toString()) ??
              (te['event'] is Map ? te['event']['nameCode']?.toString() : null) ??
              'EVENT';
          final eventDateStr = te['eventDate']?.toString() ?? te['createdAt']?.toString();
          DateTime? dt;
          if (eventDateStr != null && eventDateStr.isNotEmpty) {
            try {
              dt = DateTime.parse(eventDateStr);
            } catch (_) {}
          }
          final remark = te['remark']?.toString() ?? '-';
          String loc = '-';
          if (remark.toLowerCase().startsWith('arrived at ')) {
            loc = remark.substring(11).trim();
          }
          items.add(TripEventHistoryItem(
            sequence: seq++,
            location: loc,
            eventType: eventType,
            cnNumber: '-',
            eventDateTime: dt,
            recordedBy: '-',
            remarks: remark,
          ));
        }
      }
    }

    // Sort chronologically ascending (matching Web Event History table)
    items.sort((a, b) {
      if (a.eventDateTime != null && b.eventDateTime != null) {
        return a.eventDateTime!.compareTo(b.eventDateTime!);
      }
      return a.sequence.compareTo(b.sequence);
    });

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    final events = _extractEventHistory();
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return CommonFormDialog(
      title: 'Event History',
      badgeText: '${events.length} records',
      maxHeight: screenH * 0.88,
      maxWidth: screenW.clamp(320.0, 780.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Get.back(),
      headerTrailing: Container(
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildViewToggleButton(
              icon: Icons.view_agenda_rounded,
              label: 'Cards',
              isSelected: !_isTableView,
              onTap: () => setState(() => _isTableView = false),
            ),
            _buildViewToggleButton(
              icon: Icons.table_chart_rounded,
              label: 'Table',
              isSelected: _isTableView,
              onTap: () => setState(() => _isTableView = true),
            ),
          ],
        ),
      ),
      scrollable: false,
      contentPadding: EdgeInsets.zero,
      showFooter: true,
      customFooter: _buildFooter(context, events, isDark),
      content: events.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Center(
                child: Text(
                  'No event history recorded yet.',
                  style: TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            )
          : _isTableView
              ? _buildTableView(events, isDark)
              : _buildCardView(events, isDark),
    );
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected ? const Color(0xFF385386) : Colors.white70,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF385386) : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Table View (Matching Web TMS 1:1) ────────────────────────────────────
  Widget _buildTableView(List<TripEventHistoryItem> events, bool isDark) {
    const headerBgColor = Color(0xFF2F439B); // Dark Royal Blue matching Web

    return Scrollbar(
      controller: _horizontalScrollController,
      thumbVisibility: true,
      trackVisibility: true,
      child: SingleChildScrollView(
        controller: _horizontalScrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: SizedBox(
          width: 860,
          child: Scrollbar(
            controller: _verticalScrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _verticalScrollController,
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Table Header Row
                  Container(
                    color: headerBgColor,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: const [
                        SizedBox(
                          width: 45,
                          child: Text(
                            'Seq',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: Text(
                            'Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: Text(
                            'Event Type',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: Text(
                            'CN Number',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 140,
                          child: Text(
                            'Event Date & Time',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: Text(
                            'Recorded By',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Remarks',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Data Rows
                  ...events.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    final isEven = idx % 2 == 0;
                    final rowBg = isDark
                        ? (isEven ? const Color(0xFF1E293B) : const Color(0xFF0F172A))
                        : (isEven ? Colors.white : const Color(0xFFF8FAFC));

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: rowBg,
                        border: Border(
                          bottom: BorderSide(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Seq
                          SizedBox(
                            width: 45,
                            child: Text(
                              '${item.sequence}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white70 : const Color(0xFF334155),
                              ),
                            ),
                          ),
                          // Location
                          SizedBox(
                            width: 220,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Text(
                                item.location,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          // Event Type Badge
                          SizedBox(
                            width: 100,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _buildEventTypeBadge(item.eventType),
                            ),
                          ),
                          // CN Number
                          SizedBox(
                            width: 170,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                item.cnNumber,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: item.cnNumber != '-'
                                      ? const Color(0xFF2563EB)
                                      : (isDark ? Colors.white38 : const Color(0xFF94A3B8)),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          // Event Date & Time
                          SizedBox(
                            width: 140,
                            child: Text(
                              item.formattedDateTime,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? Colors.white70 : const Color(0xFF334155),
                              ),
                            ),
                          ),
                          // Recorded By
                          SizedBox(
                            width: 100,
                            child: Text(
                              item.recordedBy,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? Colors.white70 : const Color(0xFF334155),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Remarks
                          Expanded(
                            child: Text(
                              item.remarks,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontStyle: item.remarks != '-' ? FontStyle.italic : FontStyle.normal,
                                color: isDark ? Colors.white70 : const Color(0xFF475569),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Card View (Optimized for Mobile Portrait) ───────────────────────────
  Widget _buildCardView(List<TripEventHistoryItem> events, bool isDark) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shrinkWrap: true,
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, index) {
        final item = events[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.5) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Seq & Location with Event Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Seq ${item.sequence}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.location,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildEventTypeBadge(item.eventType),
                ],
              ),

              const SizedBox(height: 10),
              Divider(
                height: 1,
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
              const SizedBox(height: 10),

              // Details Grid
              Row(
                children: [
                  Expanded(
                    child: _buildCardDetailRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'Date & Time',
                      value: item.formattedDateTime,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildCardDetailRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Recorded By',
                      value: item.recordedBy,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildCardDetailRow(
                      icon: Icons.description_outlined,
                      label: 'CN Number',
                      value: item.cnNumber,
                      isHighlight: item.cnNumber != '-',
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildCardDetailRow(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Remarks',
                      value: item.remarks,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCardDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isHighlight = false,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: isDark ? Colors.white38 : const Color(0xFF94A3B8)),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
                  color: isHighlight
                      ? const Color(0xFF2563EB)
                      : (isDark ? Colors.white70 : const Color(0xFF334155)),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEventTypeBadge(String eventType) {
    final typeUpper = eventType.trim().toUpperCase();

    Color bgColor;
    Color textColor;

    switch (typeUpper) {
      case 'ARRIVE':
        bgColor = const Color(0xFFE0F2FE); // Light Cyan
        textColor = const Color(0xFF0284C7); // Dark Cyan / Blue
        break;
      case 'DEPARTURE':
      case 'DEPARTED':
        bgColor = const Color(0xFFDCFCE7); // Light Green
        textColor = const Color(0xFF15803D); // Forest Green
        break;
      case 'LOAD':
        bgColor = const Color(0xFFF3E8FF); // Light Purple
        textColor = const Color(0xFF7E22CE);
        break;
      case 'UNLOAD':
        bgColor = const Color(0xFFFFEDD5); // Light Orange
        textColor = const Color(0xFFC2410C);
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF475569);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        typeUpper,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: textColor,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, List<TripEventHistoryItem> events, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF334155) : Colors.grey.shade200,
          ),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing ${events.length} event${events.length == 1 ? '' : 's'}',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : const Color(0xFF64748B),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF334155),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 15),
            label: const Text(
              'Close',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
