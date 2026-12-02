import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import '../controllers/support_controller.dart';

class TicketHistoryDialog {
  static void show(BuildContext context, String ticketId, SupportController controller) {
    controller.fetchTicketHistory(ticketId);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
            maxWidth: 600,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: context.theme.primaryColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.history, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Ticket History',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => Get.back(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Flexible(
                child: Obx(() {
                  if (controller.isHistoryLoading.value) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final history = controller.ticketHistoryList;
                  if (history.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          'No history available for this ticket.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: history.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = history[index];
                      return _HistoryItemCard(item: item);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _HistoryItemCard({required this.item});

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '—';
    try {
      final dt = DateTime.parse(dateStr.toString());
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt.isUtc ? dt.toLocal() : dt);
    } catch (_) {
      return dateStr.toString();
    }
  }

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'inprogress':
        return const Color(0xFFEFF6FF);
      case 'assigned':
        return const Color(0xFFFFF7ED);
      case 'draft':
        return const Color(0xFFF1F5F9);
      case 'block':
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'inprogress':
        return const Color(0xFF1D4ED8);
      case 'assigned':
        return const Color(0xFFC2410C);
      case 'draft':
        return const Color(0xFF475569);
      case 'block':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF475569);
    }
  }

  @override
  Widget build(BuildContext context) {
    final changedAt = _formatDate(item['changedAt']);
    final changedByUser = item['changedByUser'];
    final changedBy = (changedByUser is Map && changedByUser['nameCode'] != null)
        ? changedByUser['nameCode'].toString()
        : (item['changedByName']?.toString() ?? '—');
    final status = item['status']?.toString() ?? '—';
    final assignedTo = item['assignedTo']?.toString() ?? item['assigned']?.toString() ?? '—';
    final remarks = item['remarks']?.toString();
    final changes = item['changes'];
    final hasChanges = changes != null && changes is Map && changes.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Changed At & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    changedAt,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              if (status != '—')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _getStatusBg(status),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _getStatusColor(status),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 14, color: Color(0xFFF1F5F9)),

          // Info Rows
          _row('Changed By', changedBy),
          const SizedBox(height: 4),
          _row('Assigned To', assignedTo),
          if (remarks != null && remarks.isNotEmpty && remarks != 'null') ...[
            const SizedBox(height: 4),
            _row('Remarks', remarks),
          ],

          // Footer with View Changes button
          if (hasChanges) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () => ChangeDetailsDialog.show(context, Map<String, dynamic>.from(changes)),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility_outlined, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'View Changes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const Text(': ', style: TextStyle(color: Color(0xFF94A3B8))),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}

class ChangeDetailsDialog {
  static void show(BuildContext context, Map<String, dynamic> changes) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
            maxWidth: 500,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: context.theme.primaryColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Change Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    InkWell(
                      onTap: () => Get.back(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ),

              // Table Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(1.2),
                        1: FlexColumnWidth(1.4),
                        2: FlexColumnWidth(1.4),
                      },
                      border: TableBorder.all(color: const Color(0xFFE2E8F0)),
                      children: [
                        // Header Row
                        TableRow(
                          decoration: BoxDecoration(
                            color: context.theme.primaryColor.withOpacity(0.9),
                          ),
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              child: Text(
                                'Field',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              child: Text(
                                'From',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              child: Text(
                                'To',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Data Rows
                        ...changes.entries.map((entry) {
                          final fieldName = _formatFieldName(entry.key);
                          String fromVal = '—';
                          String toVal = '—';

                          if (entry.value is Map) {
                            final valMap = entry.value as Map;
                            final f = valMap['from'];
                            final t = valMap['to'];
                            if (f != null && f.toString().isNotEmpty) {
                              fromVal = _cleanVal(f.toString());
                            }
                            if (t != null && t.toString().isNotEmpty) {
                              toVal = _cleanVal(t.toString());
                            }
                          } else if (entry.value != null) {
                            toVal = _cleanVal(entry.value.toString());
                          }

                          return TableRow(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                                child: Text(
                                  fieldName,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                                child: _pill(fromVal, isFrom: true),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                                child: _pill(toVal, isFrom: false),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatFieldName(String key) {
    final clean = key.replaceAll(RegExp(r'Id$'), '');
    return clean.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(0)}',
    ).trim().split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  static String _cleanVal(String val) {
    return val
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  static Widget _pill(String text, {required bool isFrom}) {
    if (text == '—') {
      return const Text('—', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12));
    }

    final bg = isFrom ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7);
    final fg = isFrom ? const Color(0xFF991B1B) : const Color(0xFF166534);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
