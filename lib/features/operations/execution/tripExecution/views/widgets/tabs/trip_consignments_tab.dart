import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../../controllers/trip_execution_detail_controller.dart';
import '../../../models/trip_execution_detail_model.dart';

class GhuSerialDetail {
  final String ghuName;
  final String serialNumber;
  final double? weight;

  const GhuSerialDetail({
    required this.ghuName,
    required this.serialNumber,
    this.weight,
  });
}

class TripConsignmentsTab extends StatelessWidget {
  final TripExecutionDetailController controller;
  final TripRouteSegmentItem segment;
  final void Function(TripRouteSegmentItem segment, TripConsignmentItem cn) onOpenCnDialog;
  final void Function(TripConsignmentItem cn, {String? packageNumber}) onOpenDepsDialog;
  final void Function(TripConsignmentItem cn) onOpenDepsHistoryDialog;
  final void Function(TripRouteSegmentItem segment, TripConsignmentItem cn) onOpenUploadPodDialog;

  const TripConsignmentsTab({
    super.key,
    required this.controller,
    required this.segment,
    required this.onOpenCnDialog,
    required this.onOpenDepsDialog,
    required this.onOpenDepsHistoryDialog,
    required this.onOpenUploadPodDialog,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final consignments = segment.consignments;

    if (consignments.isEmpty) {
      return CommonCard(
        bodyPadding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 36,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 10),
              const Text(
                'No CNs found for this location.',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: consignments.map((cn) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildConsignmentItemCard(segment, cn, theme),
        );
      }).toList(),
    );
  }

  Widget _buildConsignmentItemCard(
    TripRouteSegmentItem segment,
    TripConsignmentItem cn,
    ThemeData theme,
  ) {
    final isLoad = cn.isLoad;
    final typeColor = isLoad ? const Color(0xFF0284C7) : const Color(0xFF7C3AED);
    final isDone = controller.isConsignmentDone(segment, cn);
    final completedQty = controller.getConsignmentCompletedQty(segment, cn);
    final totalPkgs = cn.ghus.isNotEmpty
        ? cn.ghus.length
        : ((cn.totalPackages is num)
            ? (cn.totalPackages as num).toInt()
            : int.tryParse(cn.totalPackages?.toString() ?? '') ?? 1);
    final isPartial = completedQty > 0 && !isDone;


    final isStepDone = controller.isSegmentFinished(segment);
    final isSkippedLoading = isLoad && controller.isSegmentLoadingSkipped(segment);

    final weightDisplay = cn.weight != null && cn.weight! > 0 ? '${cn.weight} T' : '—';
    final pkgDisplay = cn.totalPackages != null ? '${cn.totalPackages}' : '—';
    final ghuNameDisplay = (cn.ghuName != null && cn.ghuName!.isNotEmpty) ? cn.ghuName! : '—';
    final ghuNumDisplay = (cn.ghuNumber != null && cn.ghuNumber!.isNotEmpty) ? cn.ghuNumber! : '—';

    // Extract GHU details with labelSerials
    final ghuSerials = _extractGhuSerialDetails(cn);

    // Extract volume from API payload
    final rawVol = cn.rawData is Map
        ? (cn.rawData['totalVolume'] ?? cn.rawData['volume'] ?? cn.rawData['vol'])
        : null;
    final volDisplay = (rawVol != null && rawVol.toString().isNotEmpty && rawVol.toString() != '0')
        ? '$rawVol m³'
        : (cn.rawData is Map && cn.rawData['totalVolume'] != null
            ? '${cn.rawData['totalVolume']}'
            : '—');

    return CommonItemCard(
      index: cn.index,
      title: cn.cnNumber,
      tag: CommonCardBadge.dot(
        label: cn.type.toUpperCase(),
        color: typeColor,
      ),
      actions: [
        if (isDone) ...[
          CommonItemCardIconButton(
            icon: Icons.warning_amber_rounded,
            backgroundColor: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            onTap: () => onOpenDepsDialog(cn),
          ),
          if (_canShowUploadPod(segment, cn)) ...[
            CommonItemCardIconButton(
              icon: Icons.upload_file_rounded,
              backgroundColor: const Color(0xFFEFF6FF),
              iconColor: const Color(0xFF2563EB),
              onTap: () => onOpenUploadPodDialog(segment, cn),
            ),
          ],
        ],
      ],
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2x2 Info Grid matching web fields (Packages, Weight, Volume, GHU Serials / Name)
          Row(
            children: [
              Expanded(
                child: _buildItemStatTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total Packages',
                  value: pkgDisplay,
                  color: const Color(0xFF0284C7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildItemStatTile(
                  icon: Icons.scale_outlined,
                  label: 'Weight',
                  value: weightDisplay,
                  color: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildItemStatTile(
                  icon: Icons.view_in_ar_rounded,
                  label: 'Total Volume',
                  value: volDisplay,
                  color: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildItemStatTile(
                  icon: ghuSerials.isNotEmpty ? Icons.tag_rounded : Icons.category_outlined,
                  label: ghuSerials.isNotEmpty ? 'GHU Serials' : 'GHU Name',
                  value: ghuSerials.isNotEmpty
                      ? '${ghuSerials.length} Serial${ghuSerials.length == 1 ? '' : 's'}'
                      : (ghuNameDisplay != '—' ? ghuNameDisplay : ghuNumDisplay),
                  color: const Color(0xFF7C3AED),
                ),
              ),
            ],
          ),

          // GHU Details Table displaying labelSerials associated with this CN
          _buildGhuDetailsTable(cn, ghuSerials),

          // POD Details Card (if POD uploaded / available for this consignment)
          if (_hasUploadedPod(segment, cn)) ...[
            _buildPodDetailsCard(cn, segment),
          ],

          // Action Buttons: DEPS History and Load/Unload on the same line
          const SizedBox(height: 10),
          if (isPartial) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.pending_actions_rounded, size: 16, color: Color(0xFFD97706)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${cn.type} Partially Completed ($completedQty / $totalPkgs)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isDone) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF059669)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${cn.type} Event Completed',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF047857),
                      ),
                    ),
                  ),
                  if (!isStepDone && !cn.isUnload) ...[
                    InkWell(
                      onTap: () => onOpenCnDialog(segment, cn),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          'Re-record',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0284C7),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: _buildDepsButton(cn, isStepDone),
                  ),
                ),
                if (_canShowUploadPod(segment, cn)) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton.icon(
                        onPressed: () => onOpenUploadPodDialog(segment, cn),
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: const Text(
                          'Upload POD',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: _buildDepsButton(cn, isStepDone),
                  ),
                ),
                if ((segment.hasArrived || isStepDone) && !isSkippedLoading) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton.icon(
                        onPressed: isStepDone ? null : () => onOpenCnDialog(segment, cn),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isStepDone ? const Color(0xFFE2E8F0) : typeColor,
                          foregroundColor: isStepDone ? const Color(0xFF94A3B8) : Colors.white,
                          disabledBackgroundColor: const Color(0xFFF1F5F9),
                          disabledForegroundColor: const Color(0xFF94A3B8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        icon: Icon(
                          isLoad ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          size: 16,
                        ),
                        label: Text(
                          isStepDone
                              ? (controller.isSegmentSkipped(segment)
                                  ? 'Skipped'
                                  : '${isLoad ? 'Load' : 'Unload'} (Disabled)')
                              : (isLoad ? 'Load' : 'Unload'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGhuDetailsTable(TripConsignmentItem cn, List<GhuSerialDetail> ghuSerials) {
    if (ghuSerials.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(7),
                topRight: Radius.circular(7),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.category_outlined,
                        size: 13,
                        color: Color(0xFF475569),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'GHU NAME (${ghuSerials.length})',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                            letterSpacing: 0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  flex: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 13,
                        color: Color(0xFF475569),
                      ),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'GHU # (LABEL SERIAL)',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                            letterSpacing: 0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Table Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ghuSerials.length,
            separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
            itemBuilder: (context, idx) {
              final item = ghuSerials[idx];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(
                  children: [
                    // GHU Name column
                    Expanded(
                      flex: 4,
                      child: Row(
                        children: [
                          Container(
                            width: 17,
                            height: 17,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              '${idx + 1}',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.ghuName,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Label Serial Number column
                    Expanded(
                      flex: 6,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.tag_rounded,
                                    size: 11,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      item.serialNumber,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1D4ED8),
                                        letterSpacing: 0.1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (item.weight != null && item.weight! > 0) ...[
                            const SizedBox(width: 4),
                            Text(
                              '(${item.weight}T)',
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDepsButton(TripConsignmentItem cn, bool isStepDone) {
    return OutlinedButton.icon(
      onPressed: () => onOpenDepsHistoryDialog(cn),
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFFFFBEB),
        foregroundColor: const Color(0xFFB45309),
        side: const BorderSide(color: Color(0xFFFDE68A)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        elevation: 0,
      ),
      icon: const Icon(
        Icons.warning_amber_rounded,
        size: 15,
        color: Color(0xFFD97706),
      ),
      label: const Text(
        'DEPS History',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFFB45309),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  bool _canShowUploadPod(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    return cn.isUnload;



    return true;
  }

  bool _hasUploadedPod(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    if (cn.rawData is Map) {
      final raw = cn.rawData as Map;

      // 1. Check podStatusId
      final podStatusId = raw['podStatusId']?.toString().trim();
      if (podStatusId != null && podStatusId.isNotEmpty && podStatusId != 'null') {
        return true;
      }

      // 2. Check podStatus (can be Map, String, or boolean)
      final podStatus = raw['podStatus'];
      if (podStatus != null && podStatus != 'null') {
        if (podStatus is Map) {
          final codeVal = podStatus['codeValue']?.toString().trim();
          final id = podStatus['id']?.toString().trim();
          if ((codeVal != null && codeVal.isNotEmpty && codeVal != 'null') ||
              (id != null && id.isNotEmpty && id != 'null')) {
            return true;
          }
        } else if (podStatus is String &&
            podStatus.trim().isNotEmpty &&
            podStatus.trim() != 'null') {
          return true;
        }
      }

      // 3. Check podStatusValue
      final podStatusVal = raw['podStatusValue']?.toString().trim();
      if (podStatusVal != null && podStatusVal.isNotEmpty && podStatusVal != 'null') {
        return true;
      }

      // 4. Check attachments
      final atts = raw['attachments'];
      if (atts is List && atts.isNotEmpty) {
        final hasPodAtt = atts.any((a) {
          if (a is Map) {
            final dt = a['documentType']?.toString().toUpperCase();
            return dt == 'POD' || dt == 'CN';
          }
          return false;
        });
        if (hasPodAtt) return true;
      }

      // 5. Nested GC object check
      final gc = (raw['goodsConsignment'] is Map)
          ? raw['goodsConsignment'] as Map
          : (raw['gc'] is Map ? raw['gc'] as Map : null);
      if (gc != null) {

        final gcPodId = gc['podStatusId']?.toString().trim();
        if (gcPodId != null && gcPodId.isNotEmpty && gcPodId != 'null') {
          return true;
        }
        final gcPodStatus = gc['podStatus'];
        if (gcPodStatus != null && gcPodStatus != 'null') {
          return true;
        }
        final gcAtts = gc['attachments'];
        if (gcAtts is List && gcAtts.isNotEmpty) {
          return true;
        }
      }
    }

    // 6. Check operationEvents on this segment
    for (final ev in segment.operationEvents) {
      if (ev.cnNumber == cn.cnNumber) {
        if (ev.podDocuments.isNotEmpty) {
          return true;
        }
      }
    }

    return false;
  }

  Map<String, dynamic>? _extractPodInfo(TripConsignmentItem cn, TripRouteSegmentItem segment) {
    String? podStatus;
    String? remarks;
    List attachmentsList = [];

    final raw = cn.rawData;
    if (raw is Map) {
      final gc = (raw['goodsConsignment'] is Map)
          ? raw['goodsConsignment'] as Map
          : (raw['gc'] is Map ? raw['gc'] as Map : null);

      if (gc != null && gc['podStatus'] != null) {
        podStatus = gc['podStatus']?.toString().trim();
      }
      podStatus ??= raw['podStatus']?.toString().trim();

      remarks = gc?['remarks']?.toString() ?? raw['remarks']?.toString();
      if (remarks == 'null') remarks = null;

      if (gc != null && gc['attachments'] is List && (gc['attachments'] as List).isNotEmpty) {
        attachmentsList = gc['attachments'];
      } else if (gc != null && gc['uploadedDocuments'] is List && (gc['uploadedDocuments'] as List).isNotEmpty) {
        attachmentsList = gc['uploadedDocuments'];
      } else if (raw['attachments'] is List && (raw['attachments'] as List).isNotEmpty) {
        attachmentsList = raw['attachments'];
      } else if (raw['uploadedDocuments'] is List && (raw['uploadedDocuments'] as List).isNotEmpty) {
        attachmentsList = raw['uploadedDocuments'];
      }
    }

    if (attachmentsList.isEmpty) {
      for (final ev in segment.operationEvents) {
        if (ev.cnNumber == cn.cnNumber && ev.podDocuments.isNotEmpty) {
          attachmentsList = ev.podDocuments;
          podStatus ??= 'OK';
          break;
        }
      }
    }

    if (podStatus == null && attachmentsList.isEmpty) {
      if (_hasUploadedPod(segment, cn)) {
        podStatus = 'OK';
      } else {
        return null;
      }
    }

    return {
      'status': (podStatus != null && podStatus != 'null' && podStatus.isNotEmpty) ? podStatus : 'OK',
      'remarks': remarks,
      'attachments': attachmentsList,
    };
  }

  void _showAttachmentPreview(String url, String title) {
    if (url.isEmpty) return;
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                  errorBuilder: (_, __, ___) => Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          title.isNotEmpty ? title : 'Image preview unavailable',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPodDetailsCard(TripConsignmentItem cn, TripRouteSegmentItem segment) {
    final podInfo = _extractPodInfo(cn, segment);
    if (podInfo == null) return const SizedBox.shrink();

    final status = podInfo['status'] as String? ?? 'OK';
    final remarks = podInfo['remarks'] as String?;
    final attachments = podInfo['attachments'] as List? ?? [];
    final isOk = status.toUpperCase() == 'OK';

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'POD Details',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Text(
                  'Submitted',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF059669),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                'Status: ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
              Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isOk ? const Color(0xFF047857) : const Color(0xFFDC2626),
                ),
              ),
              if (remarks != null && remarks.trim().isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '•  $remarks',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: attachments.map((att) {
                  if (att is! Map) return const SizedBox.shrink();
                  final url = (att['attachmentUrl'] ?? att['url'] ?? att['signedUrl'] ?? '').toString();
                  final docNum = (att['documentNumber'] ?? '').toString();
                  final docType = (att['documentType'] ?? '').toString().trim();
                  final isImg = url.toLowerCase().contains('.jpg') ||
                      url.toLowerCase().contains('.jpeg') ||
                      url.toLowerCase().contains('.png') ||
                      url.contains('image');

                  return Container(
                    margin: const EdgeInsets.only(right: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: url.isNotEmpty
                              ? () => _showAttachmentPreview(url, docNum.isNotEmpty ? docNum : docType)
                              : null,
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: isImg && url.isNotEmpty
                                  ? Image.network(
                                      url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.image_not_supported_outlined,
                                        size: 24,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.description_outlined,
                                      size: 28,
                                      color: Color(0xFF64748B),
                                    ),
                            ),
                          ),
                        ),
                        if (docNum.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            docNum,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF334155),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (docType.isNotEmpty) ...[
                          Text(
                            docType,
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItemStatTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<GhuSerialDetail> _extractGhuSerialDetails(TripConsignmentItem cn) {
    final List<GhuSerialDetail> list = [];
    final raw = cn.rawData;

    if (raw is Map) {
      final parentName = (raw['ghuNameCode'] ??
              (raw['ghuName'] != null && raw['ghuCode'] != null
                  ? '${raw['ghuName']} (${raw['ghuCode']})'
                  : null) ??
              raw['ghuName'] ??
              cn.ghuName ??
              'GHU')
          .toString();

      final ghuDetails = raw['ghuDetails'] ??
          raw['serialDetails'] ??
          raw['ghuList'] ??
          raw['ghus'] ??
          raw['cnsGhu'] ??
          raw['cnsGhus'] ??
          raw['consignmentGhus'] ??
          raw['units'] ??
          raw['items'];

      if (ghuDetails is List && ghuDetails.isNotEmpty) {
        for (final g in ghuDetails) {
          if (g is Map) {
            final groupName = (g['ghuNameCode'] ??
                    (g['ghuName'] != null && g['ghuCode'] != null
                        ? '${g['ghuName']} (${g['ghuCode']})'
                        : null) ??
                    g['ghuName'] ??
                    parentName)
                .toString();
            final wt = (g['weight'] as num?)?.toDouble() ??
                (g['totalWeight'] as num?)?.toDouble();

            final rawSerials =
                (g['labelSerials'] is List && (g['labelSerials'] as List).isNotEmpty)
                    ? g['labelSerials']
                    : null;

            if (rawSerials is List && rawSerials.isNotEmpty) {
              for (final s in rawSerials) {
                final str = s is Map
                    ? (s['serialNo'] ??
                            s['serialNumber'] ??
                            s['serial'] ??
                            s['number'] ??
                            '')
                        .toString()
                        .trim()
                    : s.toString().trim();
                if (str.isNotEmpty && str != '-' && str != '—') {
                  list.add(GhuSerialDetail(
                    ghuName: groupName,
                    serialNumber: str,
                    weight: wt,
                  ));
                }
              }
            }
          }
        }
      }

      if (list.isEmpty) {
        final topSerials =
            (raw['labelSerials'] is List && (raw['labelSerials'] as List).isNotEmpty)
                ? raw['labelSerials']
                : null;
        if (topSerials is List && topSerials.isNotEmpty) {
          for (final s in topSerials) {
            final str = s is Map
                ? (s['serialNo'] ??
                        s['serialNumber'] ??
                        s['serial'] ??
                        s['number'] ??
                        '')
                    .toString()
                    .trim()
                : s.toString().trim();
            if (str.isNotEmpty && str != '-' && str != '—') {
              list.add(GhuSerialDetail(
                ghuName: parentName,
                serialNumber: str,
                weight: cn.weight,
              ));
            }
          }
        }
      }
    }

    if (list.isEmpty && cn.ghus.isNotEmpty) {
      for (final g in cn.ghus) {
        final num = g.ghuNumber.trim();
        if (num.isNotEmpty &&
            num != '-' &&
            num != '—' &&
            !num.startsWith('GHU-${cn.cnNumber}')) {
          list.add(GhuSerialDetail(
            ghuName: g.ghuName.isNotEmpty ? g.ghuName : (cn.ghuName ?? 'GHU'),
            serialNumber: num,
          ));
        }
      }
    }

    return list;
  }
}
