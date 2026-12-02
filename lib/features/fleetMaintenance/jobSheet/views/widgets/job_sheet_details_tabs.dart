import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'job_sheet_details_widgets.dart';

String _fmtDate(String? raw) {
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

void _showImagePreview(BuildContext context, String path, String title) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.9),
    builder: (context) {
      final isNetwork = path.startsWith('http');
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: isNetwork
                      ? Image.network(
                          path,
                          fit: BoxFit.contain,
                          errorBuilder: (c, o, s) => const Icon(
                            Icons.broken_image,
                            color: Colors.white,
                            size: 64,
                          ),
                        )
                      : Image.file(
                          File(path),
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class JobSheetComplaintsTabView extends StatelessWidget {
  final List<dynamic> complaints;
  final bool isLoading;

  const JobSheetComplaintsTabView({
    super.key,
    required this.complaints,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (complaints.isEmpty) {
      return _buildEmptyState('No driver complaints recorded.', Icons.check_circle_outline);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: complaints.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final c = complaints[index] is Map ? complaints[index] as Map<String, dynamic> : <String, dynamic>{};
        final workGroupName = c['workGroup']?['itemWorkSubGroup']?['codeValue']?.toString() ??
            c['workGroup']?['nameCode']?.toString() ??
            'General';
        final workItemName = c['workItem']?['nameCode']?.toString() ??
            c['workItem']?['name']?.toString() ??
            'Complaint #${index + 1}';
        final complaintText = c['complaint']?.toString() ?? c['description']?.toString() ?? '—';
        final remarksText = c['remarks']?.toString() ?? '';
        final attachments = c['attachments'] as List? ?? [];
        final status = c['workStatus']?.toString() ?? c['status']?.toString();

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: const TextStyle(
                          color: Color(0xFF6B21A8),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        workItemName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (status != null && status.isNotEmpty)
                      JobSheetDetailBadge.status(
                        text: status,
                        color: const Color(0xFF047857),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Work Group: ',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
                        ),
                        Text(
                          workGroupName,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF1E293B), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      complaintText,
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.3),
                    ),
                    if (remarksText.isNotEmpty && remarksText != '—') ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Action Remarks: ',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                            ),
                            Expanded(
                              child: Text(
                                remarksText,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF1E293B)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (attachments.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: attachments.map((att) {
                          final path = att['signedUrl']?.toString() ??
                              att['attachmentUrl']?.toString() ??
                              att['path']?.toString() ??
                              '';
                          final docName = att['documentNumber']?.toString() ?? 'Attachment';
                          final isImage = path.contains('.png') ||
                              path.contains('.jpg') ||
                              path.contains('.jpeg') ||
                              path.contains('.webp');
                          if (path.isEmpty) return const SizedBox.shrink();

                          return GestureDetector(
                            onTap: isImage ? () => _showImagePreview(context, path, docName) : null,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: isImage
                                  ? Image.network(
                                      path,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 24, color: Colors.grey),
                                    )
                                  : const Center(
                                      child: Icon(Icons.description, size: 28, color: Color(0xFF6366F1)),
                                    ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. ON-ROAD MAINTENANCE (ORM) TAB
// ─────────────────────────────────────────────────────────────────────────────
class JobSheetOrmTabView extends StatelessWidget {
  final List<dynamic> ormList;
  final bool isLoading;

  const JobSheetOrmTabView({
    super.key,
    required this.ormList,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (ormList.isEmpty) {
      return _buildEmptyState('No On-Road Maintenance recorded.', Icons.build_circle_outlined);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: ormList.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final orm = ormList[index] is Map ? ormList[index] as Map<String, dynamic> : <String, dynamic>{};
        final ormNumber = orm['ormNumber']?.toString() ?? orm['ormId']?.toString() ?? 'ORM #${index + 1}';
        final ormDate = _fmtDate(orm['ormDate']?.toString() ?? orm['createdAt']?.toString());
        final approxAmount = orm['approxAmount'] ?? orm['totalAmount'] ?? '0';
        final approvedAmount = orm['approvedAmount'] ?? '—';
        final status = orm['status']?.toString() ?? 'VERIFIED';
        final remarks = orm['remarks']?.toString() ?? '—';
        final nature = orm['nature']?.toString() ?? orm['ormType']?.toString() ?? 'Emergency Repair';

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ormNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    JobSheetDetailBadge.status(
                      text: status,
                      color: const Color(0xFF047857),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildRow('Nature / Type', nature),
                    const SizedBox(height: 6),
                    _buildRow('Date', ormDate),
                    const SizedBox(height: 6),
                    _buildRow('Approx Amount', '₹$approxAmount'),
                    const SizedBox(height: 6),
                    _buildRow('Approved Amount', approvedAmount != '—' ? '₹$approvedAmount' : '—'),
                    if (remarks.isNotEmpty && remarks != '—') ...[
                      const SizedBox(height: 6),
                      _buildRow('Remarks', remarks),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B), fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. WORK LIST & PM SCHEDULE TAB
// ─────────────────────────────────────────────────────────────────────────────
class JobSheetWorkListTabView extends StatelessWidget {
  final List<dynamic> pmList;
  final List<dynamic> mechanics;
  final bool isLoading;

  const JobSheetWorkListTabView({
    super.key,
    required this.pmList,
    required this.mechanics,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (pmList.isEmpty && mechanics.isEmpty) {
      return _buildEmptyState('No work list items or schedule.', Icons.format_list_bulleted);
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        if (pmList.isNotEmpty) ...[
          const Text(
            'PREVENTIVE MAINTENANCE TASKS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 0.5),
          ),
          const SizedBox(height: 8),
          ...pmList.asMap().entries.map((entry) {
            final idx = entry.key;
            final pm = entry.value is Map ? entry.value as Map<String, dynamic> : <String, dynamic>{};
            final workItemName = pm['workItem']?['nameCode']?.toString() ??
                pm['workItem']?['name']?.toString() ??
                'PM Task #${idx + 1}';
            final workGroupName = pm['workGroup']?['itemWorkSubGroup']?['codeValue']?.toString() ??
                pm['workGroup']?['nameCode']?.toString() ??
                'Standard';
            final status = pm['workStatus']?.toString() ?? pm['status']?.toString() ?? 'PENDING';
            final isMandatory = pm['isMandatory'] == true || pm['mandatory'] == true;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isMandatory ? const Color(0xFFFEE2E2) : const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isMandatory ? Icons.priority_high : Icons.build_outlined,
                      size: 16,
                      color: isMandatory ? const Color(0xFFDC2626) : const Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workItemName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Group: $workGroupName',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  JobSheetDetailBadge.status(
                    text: status,
                    color: status.toUpperCase() == 'COMPLETED' ? const Color(0xFF047857) : const Color(0xFFD97706),
                  ),
                ],
              ),
            );
          }),
        ],

        if (mechanics.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'ASSIGNED MECHANICS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 0.5),
          ),
          const SizedBox(height: 8),
          ...mechanics.map((m) {
            final mechMap = m is Map ? m as Map<String, dynamic> : <String, dynamic>{};
            final mechName = mechMap['mechanic']?['nameCode']?.toString() ??
                mechMap['mechanic']?['name']?.toString() ??
                mechMap['name']?.toString() ??
                'Mechanic';
            final taskName = mechMap['workItem']?['nameCode']?.toString() ??
                mechMap['workItem']?['name']?.toString() ??
                'Assigned Task';
            final status = mechMap['status']?['codeValue']?.toString() ?? mechMap['status']?.toString() ?? 'ASSIGNED';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xFFDBEAFE),
                    child: Icon(Icons.person, size: 18, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mechName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          taskName,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  JobSheetDetailBadge.status(
                    text: status,
                    color: const Color(0xFF2563EB),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. MATERIAL REQUIREMENTS TAB
// ─────────────────────────────────────────────────────────────────────────────
class JobSheetMaterialsTabView extends StatelessWidget {
  final List<dynamic> materials;
  final bool isLoading;

  const JobSheetMaterialsTabView({
    super.key,
    required this.materials,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (materials.isEmpty) {
      return _buildEmptyState('No material requirements recorded.', Icons.inventory_2_outlined);
    }

    double totalCost = 0.0;
    for (var m in materials) {
      if (m is Map) {
        final price = double.tryParse(m['totalPrice']?.toString() ?? '0') ??
            ((double.tryParse(m['unitPrice']?.toString() ?? '0') ?? 0) *
                (double.tryParse(m['consumedQty']?.toString() ?? m['issuedQty']?.toString() ?? '0') ?? 0));
        totalCost += price;
      }
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        if (totalCost > 0)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.monetization_on_outlined, size: 18, color: Color(0xFF047857)),
                    SizedBox(width: 8),
                    Text(
                      'Total Material Cost',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF047857)),
                    ),
                  ],
                ),
                Text(
                  '₹${totalCost.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF047857)),
                ),
              ],
            ),
          ),

        ...materials.asMap().entries.map((entry) {
          final idx = entry.key;
          final m = entry.value is Map ? entry.value as Map<String, dynamic> : <String, dynamic>{};
          final itemName = m['item']?['nameCode']?.toString() ??
              m['item']?['itemName']?.toString() ??
              m['partName']?.toString() ??
              'Part #${idx + 1}';
          final itemGroup = m['itemGroup']?['nameCode']?.toString() ?? m['groupName']?.toString() ?? 'General';
          final reqQty = m['requestedQty'] ?? 0;
          final issuedQty = m['issuedQty'] ?? 0;
          final consumedQty = m['consumedQty'] ?? 0;
          final returnedQty = m['returnedQty'] ?? 0;
          final uom = m['uom']?.toString() ?? 'Pcs';
          final unitPrice = m['unitPrice']?.toString();

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Group: $itemGroup',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    if (unitPrice != null && unitPrice.isNotEmpty && unitPrice != '0')
                      Text(
                        '₹$unitPrice / $uom',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildQtyPill('Requested', '$reqQty $uom', const Color(0xFF475569)),
                      _buildQtyPill('Issued', '$issuedQty $uom', const Color(0xFF2563EB)),
                      _buildQtyPill('Returned', '$returnedQty $uom', const Color(0xFFDC2626)),
                      _buildQtyPill('Consumed', '$consumedQty $uom', const Color(0xFF047857)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQtyPill(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.3),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. DOCUMENTS TAB
// ─────────────────────────────────────────────────────────────────────────────
class JobSheetDocumentsTabView extends StatelessWidget {
  final List<dynamic> documents;
  final bool isLoading;

  const JobSheetDocumentsTabView({
    super.key,
    required this.documents,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (documents.isEmpty) {
      return _buildEmptyState('No documents attached.', Icons.folder_open_outlined);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: documents.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final doc = documents[index] is Map ? documents[index] as Map<String, dynamic> : <String, dynamic>{};
        final docType = doc['documentType']?.toString() ?? doc['category']?.toString() ?? 'DOCUMENT';
        final docNumber = doc['documentNumber']?.toString() ?? doc['fileName']?.toString() ?? 'Document #${index + 1}';
        final url = doc['signedUrl']?.toString() ?? doc['attachmentUrl']?.toString() ?? doc['path']?.toString() ?? '';
        final isImage = url.contains('.png') || url.contains('.jpg') || url.contains('.jpeg') || url.contains('.webp');

        return InkWell(
          onTap: url.isNotEmpty ? () => _showImagePreview(context, url, docNumber) : null,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isImage ? Icons.image_outlined : Icons.description_outlined,
                    size: 20,
                    color: const Color(0xFF4F46E5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        docNumber,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        docType.toUpperCase(),
                        style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                if (url.isNotEmpty)
                  const Icon(Icons.open_in_new, size: 16, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _buildEmptyState(String message, IconData icon) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 36, color: const Color(0xFFCBD5E1)),
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
