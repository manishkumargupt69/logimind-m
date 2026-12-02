import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';

class StepToolsVerification extends GetView<JobSheetFormController> {
  const StepToolsVerification({super.key});

  void _showVerifyToolDialog(BuildContext context, int initialIndex) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return VerifyToolDialog(
          initialIndex: initialIndex,
          controller: controller,
          onShowHistory: (tool) => _showVerificationHistoryDialog(context, tool),
        );
      },
    );
  }

  void _showToolDetailsDialog(BuildContext context, VehicleToolItem tool) {
    String formatIsoDate(String? isoDate) {
      if (isoDate == null || isoDate.isEmpty) return '-';
      try {
        final parsed = DateTime.parse(isoDate).toLocal();
        return DateFormat('dd-MMM-yyyy hh:mm a').format(parsed);
      } catch (_) {
        return isoDate;
      }
    }

    Widget buildDetailRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value.isNotEmpty ? value : '-',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      builder: (context) {
        return CommonFormDialog(
          title: 'Tool Details',
          showCloseIcon: true,
          showFooter: true,
          showCloseButton: true,
          closeButtonText: 'Close',
          contentPadding: const EdgeInsets.all(16),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildDetailRow('Item Name', tool.itemName.isNotEmpty ? tool.itemName : tool.itemNameCode),
              if (tool.itemCode.isNotEmpty)
                buildDetailRow('Item Code', tool.itemCode),
              buildDetailRow('Serial No', tool.serialNo ?? '-'),
              buildDetailRow('Sub Group', tool.itemSubGroupName.isNotEmpty ? tool.itemSubGroupName : '-'),
              if (tool.itemGroupName.isNotEmpty)
                buildDetailRow('Item Group', tool.itemGroupName),
              buildDetailRow('Equipment Qty', '${tool.quantity ?? 1}'),
              Obx(() => buildDetailRow('Current Qty', '${tool.currentQty.value ?? tool.quantity ?? 1}')),
              buildDetailRow('UOM', tool.uom ?? 'Each'),
              if (tool.mrNumber.isNotEmpty)
                buildDetailRow('MR Number', tool.mrNumber),
              buildDetailRow('Issued Date', formatIsoDate(tool.issuedAt)),
              buildDetailRow('Tool Status', tool.status ?? 'Active'),
              Obx(() => buildDetailRow('Verification', tool.verificationStatus.value)),
            ],
          ),
        );
      },
    );
  }

  String _formatHistoryDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '—';
    try {
      final parsed = DateTime.tryParse(rawDate) ??
          DateFormat('yyyy-MM-dd HH:mm:ss').parse(rawDate, true);
      return DateFormat('MMM d, yyyy, hh:mm:ss a').format(parsed.toLocal());
    } catch (_) {
      return rawDate;
    }
  }

  void _showVerificationHistoryDialog(BuildContext context, VehicleToolItem tool) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return CommonFormDialog(
          title: 'Verification History',
          badgeText: '${tool.verificationHistories.length} Record${tool.verificationHistories.length == 1 ? '' : 's'}',
          showCloseIcon: true,
          showFooter: true,
          showCloseButton: true,
          closeButtonText: 'Close',
          contentPadding: const EdgeInsets.all(14),
          topContent: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.handyman_outlined, size: 16, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tool.itemNameCode.isNotEmpty ? tool.itemNameCode : tool.itemName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          content: tool.verificationHistories.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      'No verification history found for this tool.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: tool.verificationHistories.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final h = entry.value;

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: idx == tool.verificationHistories.length - 1 ? 0 : 10,
                      ),
                      child: CommonItemCard(
                        index: idx + 1,
                        title: _formatHistoryDate(h.verifiedAt),
                        actions: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _getStatusBgColor(h.verificationStatus),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getStatusBorderColor(h.verificationStatus),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIcon(h.verificationStatus),
                                  size: 11,
                                  color: _getStatusTextColor(h.verificationStatus),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  h.verificationStatus,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusTextColor(h.verificationStatus),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        bodyPadding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildInfoItem(
                                    label: 'Verified Qty',
                                    value: '${h.quantity ?? 1}',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoItem(
                                    label: 'Issued Qty',
                                    value: '${h.issueQty ?? 1}',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoItem(
                                    label: 'Verified By',
                                    value: h.verifiedBy ?? '—',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildInfoItem(
                              label: 'Remarks',
                              value: (h.remarks != null && h.remarks!.isNotEmpty) ? h.remarks! : '—',
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        );
      },
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFFDEF7EC);
      case 'Missing':
        return const Color(0xFFFDE8E8);
      case 'Damaged':
        return const Color(0xFFFEF08A);
      case 'Replaced':
        return const Color(0xFFEDEBFE);
      default:
        return const Color(0xFFFEF3C7);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFF03543F);
      case 'Missing':
        return const Color(0xFF9B1C1C);
      case 'Damaged':
        return const Color(0xFF92400E);
      case 'Replaced':
        return const Color(0xFF5521B5);
      default:
        return const Color(0xFF92400E);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFF31C48D);
      case 'Missing':
        return const Color(0xFFF98080);
      case 'Damaged':
        return const Color(0xFFFCD34D);
      case 'Replaced':
        return const Color(0xFFAC94FA);
      default:
        return const Color(0xFFFCD34D);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Present':
        return Icons.check_circle_rounded;
      case 'Missing':
        return Icons.cancel_rounded;
      case 'Damaged':
        return Icons.warning_amber_rounded;
      case 'Replaced':
        return Icons.swap_horiz_rounded;
      default:
        return Icons.pending_actions_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Summary Badges Row (Total Tools & Verified)
          Obx(() {
            final total = controller.vehicleTools.length;
            final verifiedCount = controller.vehicleTools.where((t) =>
                t.isVerified.value ||
                (t.verificationStatus.value.isNotEmpty && t.verificationStatus.value.toLowerCase() != 'pending')
            ).length;

            return Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Tools: ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        '$total',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: verifiedCount == total && total > 0
                        ? const Color(0xFFDEF7EC)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: verifiedCount == total && total > 0
                          ? const Color(0xFF31C48D)
                          : const Color(0xFFFCD34D),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        verifiedCount == total && total > 0
                            ? Icons.check_circle_rounded
                            : Icons.pending_actions_rounded,
                        size: 13,
                        color: verifiedCount == total && total > 0
                            ? const Color(0xFF03543F)
                            : const Color(0xFF92400E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Verified: $verifiedCount / $total',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: verifiedCount == total && total > 0
                            ? const Color(0xFF03543F)
                            : const Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 12),

          // Tools Content Area
          Expanded(
            child: Obx(() {
              if (controller.isLoadingVehicleTools.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text(
                        'Fetching active tools for vehicle...',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                );
              }

              if (controller.selectedVehicleId.value.trim().isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.directions_car_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'Please select a vehicle in Step 1 to view active tools.',
                        style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              if (controller.vehicleTools.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.handyman_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No active tools currently issued to this vehicle.',
                        style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      // Only show Refresh button in Draft mode (hidden once submitted)
                      if (!controller.isSubmitted) ...[
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => controller.fetchActiveToolsByVehicle(force: true),
                          icon: const Icon(Icons.refresh, size: 14),
                          label: const Text('Refresh', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return ListView.separated(
                clipBehavior: Clip.none,
                itemCount: controller.vehicleTools.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final tool = controller.vehicleTools[idx];

                  return CommonItemCard(
                    index: idx + 1,
                    title: tool.itemName.isNotEmpty ? tool.itemName : tool.itemNameCode,
                    actions: [
                      Obx(() {
                        final rawStatus = tool.verificationStatus.value;
                        final st = (tool.isVerified.value || (rawStatus.isNotEmpty && rawStatus.toLowerCase() != 'pending'))
                            ? rawStatus
                            : 'Pending';

                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _getStatusBgColor(st),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusBorderColor(st),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusIcon(st),
                                size: 11,
                                color: _getStatusTextColor(st),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                st,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: _getStatusTextColor(st),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    bodyPadding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Line 1: Serial No | Item Sub Group | MR Number
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildInfoItem(
                                label: 'Serial No',
                                value: tool.serialNo ?? '-',
                                isHighlighted: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildInfoItem(
                                label: 'Item Sub Group',
                                value: tool.itemSubGroupName.isNotEmpty
                                    ? tool.itemSubGroupName
                                    : '-',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildInfoItem(
                                label: 'MR Number',
                                value: tool.mrNumber.isNotEmpty ? tool.mrNumber : '-',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Line 2: Equipment Qty | Current Qty | UOM
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildInfoItem(
                                label: 'Equipment Qty',
                                value: '${tool.quantity ?? 1}',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Obx(() => _buildInfoItem(
                                label: 'Current Qty',
                                value: '${tool.currentQty.value ?? tool.quantity ?? 1}',
                              )),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildInfoItem(
                                label: 'UOM',
                                value: tool.uom?.isNotEmpty == true ? tool.uom! : 'Each',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Line 3: Status | History
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'STATUS',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF94A3B8),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Obx(() {
                                    final rawStatus = tool.verificationStatus.value;
                                    final st = (tool.isVerified.value || (rawStatus.isNotEmpty && rawStatus.toLowerCase() != 'pending'))
                                        ? rawStatus
                                        : 'Pending';
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _getStatusBgColor(st),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: _getStatusBorderColor(st), width: 0.8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(_getStatusIcon(st), size: 10, color: _getStatusTextColor(st)),
                                          const SizedBox(width: 3),
                                          Text(
                                            st,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: _getStatusTextColor(st),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'HISTORY',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF94A3B8),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  if (tool.verificationHistories.isNotEmpty)
                                    InkWell(
                                      onTap: () => _showVerificationHistoryDialog(context, tool),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: const Color(0xFFFCD34D), width: 0.8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.history_rounded, size: 12, color: Color(0xFF92400E)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'History (${tool.verificationHistories.length})',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF92400E),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    const Padding(
                                      padding: EdgeInsets.only(top: 2),
                                      child: Text(
                                        'No history',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        const SizedBox(height: 10),

                        // Bottom Action Row: Details & Verify/Edit Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Details Button
                            GestureDetector(
                              onTap: () => _showToolDetailsDialog(context, tool),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 15,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'View Details',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Verify / Edit Action Button (Matching Web UI)
                            Obx(() {
                              final isVer = tool.isVerified.value;

                              if (isVer) {
                                return ElevatedButton.icon(
                                  onPressed: () => _showVerifyToolDialog(context, idx),
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    size: 14,
                                    color: Color(0xFF78350F),
                                  ),
                                  label: const Text(
                                    'Edit',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF78350F),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFBBF24),
                                    foregroundColor: const Color(0xFF78350F),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                );
                              }

                              return ElevatedButton.icon(
                                onPressed: () => _showVerifyToolDialog(context, idx),
                                icon: const Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: Color(0xFF78350F),
                                ),
                                label: const Text(
                                  'Verify',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF78350F),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFBBF24),
                                  foregroundColor: const Color(0xFF78350F),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required String label,
    required String value,
    bool isHighlighted = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        if (isHighlighted)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
                fontFamily: 'monospace',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          )
        else
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

/// Dialog widget for Verifying Tool with static status dropdown and Next/Previous navigation
class VerifyToolDialog extends StatefulWidget {
  final int initialIndex;
  final JobSheetFormController controller;
  final void Function(VehicleToolItem tool)? onShowHistory;

  const VerifyToolDialog({
    super.key,
    required this.initialIndex,
    required this.controller,
    this.onShowHistory,
  });

  @override
  State<VerifyToolDialog> createState() => _VerifyToolDialogState();
}

class _VerifyToolDialogState extends State<VerifyToolDialog> {
  late int _currentIndex;
  late String _selectedStatus;
  late num _currentQty;
  late Set<String> _selectedSerials;

  static const List<String> _statusOptions = [
    'Present',
    'Missing',
    'Damaged',
    'Replaced',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _initStatusForCurrentTool();
  }

  void _initStatusForCurrentTool() {
    if (_currentIndex < 0 || _currentIndex >= widget.controller.vehicleTools.length) return;
    final tool = widget.controller.vehicleTools[_currentIndex];
    final currentStatus = tool.verificationStatus.value;
    if (_statusOptions.contains(currentStatus)) {
      _selectedStatus = currentStatus;
    } else {
      _selectedStatus = 'Present';
    }

    final maxQty = tool.quantity ?? 1;
    if (_selectedStatus.toLowerCase() == 'missing') {
      _currentQty = 0;
    } else {
      final val = tool.currentQty.value ?? maxQty;
      _currentQty = val <= 0 ? maxQty : val;
    }

    _selectedSerials = <String>{};
    if (tool.serialNo != null && tool.serialNo!.trim().isNotEmpty) {
      if (_selectedStatus.toLowerCase() != 'missing' && _currentQty > 0) {
        _selectedSerials.add(tool.serialNo!.trim());
      }
    }
  }

  void _onPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _initStatusForCurrentTool();
      });
    }
  }

  void _onNext() {
    if (_currentIndex < widget.controller.vehicleTools.length - 1) {
      setState(() {
        _currentIndex++;
        _initStatusForCurrentTool();
      });
    }
  }

  void _onStatusChanged(String? newStatus) {
    if (newStatus == null) return;
    setState(() {
      _selectedStatus = newStatus;
      final tool = widget.controller.vehicleTools[_currentIndex];
      final maxQty = tool.quantity ?? 1;
      final hasSerial = tool.serialNo != null && tool.serialNo!.trim().isNotEmpty;

      if (newStatus.toLowerCase() == 'missing') {
        // In case of missing the current qty turns to zero and serial unselected
        _currentQty = 0;
        _selectedSerials.clear();
      } else if (newStatus.toLowerCase() == 'present') {
        // Vice versa: turns back to issued quantity and serial selected
        _currentQty = maxQty;
        if (hasSerial) {
          _selectedSerials.add(tool.serialNo!.trim());
        }
      } else {
        // Damaged / Replaced
        if (_currentQty == 0) {
          _currentQty = maxQty;
          if (hasSerial) {
            _selectedSerials.add(tool.serialNo!.trim());
          }
        }
      }
    });
  }

  void _onDecrementQty() {
    if (_currentQty <= 0) return;
    setState(() {
      _currentQty--;
      if (_currentQty == 0) {
        _selectedSerials.clear();
        _selectedStatus = 'Missing';
      }
    });
  }

  void _onIncrementQty() {
    final tool = widget.controller.vehicleTools[_currentIndex];
    final maxQty = tool.quantity ?? 1;
    if (_currentQty >= maxQty) return;
    setState(() {
      _currentQty++;
      if (_selectedStatus.toLowerCase() == 'missing') {
        _selectedStatus = 'Present';
      }
      if (tool.serialNo != null && tool.serialNo!.trim().isNotEmpty) {
        _selectedSerials.add(tool.serialNo!.trim());
      }
    });
  }

  void _toggleSerial(String serial) {
    final tool = widget.controller.vehicleTools[_currentIndex];
    final maxQty = tool.quantity ?? 1;
    setState(() {
      if (_selectedSerials.contains(serial)) {
        _selectedSerials.remove(serial);
        _currentQty = (_currentQty - 1).clamp(0, maxQty);
        if (_currentQty == 0) {
          _selectedStatus = 'Missing';
        }
      } else {
        _selectedSerials.add(serial);
        _currentQty = (_currentQty + 1).clamp(0, maxQty);
        if (_selectedStatus.toLowerCase() == 'missing') {
          _selectedStatus = 'Present';
        }
      }
    });
  }

  String _formatIssuedDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    try {
      final parsed = DateTime.parse(isoDate).toLocal();
      return DateFormat('MMM dd, yyyy, hh:mm:ss a').format(parsed);
    } catch (_) {
      return isoDate;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFFDEF7EC);
      case 'Missing':
        return const Color(0xFFFDE8E8);
      case 'Damaged':
        return const Color(0xFFFEF08A);
      case 'Replaced':
        return const Color(0xFFEDEBFE);
      default:
        return const Color(0xFFFEF3C7);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFF03543F);
      case 'Missing':
        return const Color(0xFF9B1C1C);
      case 'Damaged':
        return const Color(0xFF92400E);
      case 'Replaced':
        return const Color(0xFF5521B5);
      default:
        return const Color(0xFF92400E);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFF31C48D);
      case 'Missing':
        return const Color(0xFFF98080);
      case 'Damaged':
        return const Color(0xFFFCD34D);
      case 'Replaced':
        return const Color(0xFFAC94FA);
      default:
        return const Color(0xFFFCD34D);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Present':
        return Icons.check_circle_rounded;
      case 'Missing':
        return Icons.cancel_rounded;
      case 'Damaged':
        return Icons.warning_amber_rounded;
      case 'Replaced':
        return Icons.swap_horiz_rounded;
      default:
        return Icons.pending_actions_rounded;
    }
  }

  Widget _buildFieldRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '-',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalTools = widget.controller.vehicleTools.length;

    if (totalTools == 0 || _currentIndex >= totalTools) {
      return const SizedBox.shrink();
    }

    final tool = widget.controller.vehicleTools[_currentIndex];
    final hasSerial = tool.serialNo != null && tool.serialNo!.trim().isNotEmpty;

    return CommonFormDialog(
      title: 'Verify Tool',
      badgeText: 'Item ${_currentIndex + 1} of $totalTools',
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      contentPadding: const EdgeInsets.all(14),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section 1: Tool Details Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        size: 20,
                        color: Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ITEM NAME',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tool.itemName.isNotEmpty ? tool.itemName : tool.itemNameCode,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Status pill & History button
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Obx(() {
                          final rawStatus = tool.verificationStatus.value;
                          final st = (tool.isVerified.value || (rawStatus.isNotEmpty && rawStatus.toLowerCase() != 'pending'))
                              ? rawStatus
                              : 'Pending';
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _getStatusBgColor(st),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getStatusBorderColor(st),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIcon(st),
                                  size: 11,
                                  color: _getStatusTextColor(st),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  st,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusTextColor(st),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        if (tool.verificationHistories.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => widget.onShowHistory?.call(tool),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFFCD34D), width: 0.8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.history_rounded, size: 12, color: Color(0xFF92400E)),
                                  const SizedBox(width: 4),
                                  Text(
                                    'History (${tool.verificationHistories.length})',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF92400E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Serial No
                const Text(
                  'SERIAL NO',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    tool.serialNo ?? '-',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1D4ED8),
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Qty & Sub Group
                Row(
                  children: [
                    Expanded(
                      child: _buildFieldRow(
                        'Equipment Quantity',
                        '${tool.quantity ?? 1} ${tool.uom ?? ''}'.trim(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFieldRow(
                        'Item Sub Group',
                        tool.itemSubGroupName.isNotEmpty ? tool.itemSubGroupName : '-',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Group & Issued Date
                Row(
                  children: [
                    Expanded(
                      child: _buildFieldRow(
                        'Item Group',
                        tool.itemGroupName.isNotEmpty ? tool.itemGroupName : '-',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFieldRow(
                        'Issued Date',
                        _formatIssuedDate(tool.issuedAt),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Section 2: Verification Details Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'VERIFICATION DETAILS',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Field 1: Verification Status Dropdown
                const Row(
                  children: [
                    Text(
                      'Verification Status ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      '*',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1), width: 1.1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStatus,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF64748B),
                      ),
                      items: _statusOptions.map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Row(
                            children: [
                              Icon(
                                _getStatusIcon(status),
                                size: 15,
                                color: _getStatusTextColor(status),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                status,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: _onStatusChanged,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Field 2: Current Qty with Stepper
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Current Qty ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          '*',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '* Issued Qty: ${tool.quantity ?? 1} ${tool.uom ?? 'Each'}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFEA580C),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1), width: 1.1),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: _currentQty > 0 ? _onDecrementQty : null,
                        borderRadius: const BorderRadius.horizontal(left: Radius.circular(7)),
                        child: Container(
                          width: 44,
                          height: double.infinity,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
                          ),
                          child: Icon(
                            Icons.remove_rounded,
                            size: 18,
                            color: _currentQty > 0 ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            '$_currentQty',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _currentQty < (tool.quantity ?? 1) ? _onIncrementQty : null,
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(7)),
                        child: Container(
                          width: 44,
                          height: double.infinity,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            border: Border(left: BorderSide(color: Color(0xFFE2E8F0))),
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: _currentQty < (tool.quantity ?? 1)
                                ? const Color(0xFF334155)
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Field 3: Present Serial Numbers
                if (hasSerial) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Present Serial Numbers ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            '*',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '* ${_selectedSerials.length} / 1 Selected',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _selectedSerials.isNotEmpty
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFEA580C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1), width: 1.1),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        InkWell(
                          onTap: () => _toggleSerial(tool.serialNo!.trim()),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _selectedSerials.contains(tool.serialNo!.trim())
                                  ? const Color(0xFFDEF7EC)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _selectedSerials.contains(tool.serialNo!.trim())
                                    ? const Color(0xFF31C48D)
                                    : const Color(0xFFCBD5E1),
                                width: 1.1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_selectedSerials.contains(tool.serialNo!.trim())) ...[
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Color(0xFF03543F),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  tool.serialNo!.trim(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                    color: _selectedSerials.contains(tool.serialNo!.trim())
                                        ? const Color(0xFF03543F)
                                        : const Color(0xFF64748B),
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
              ],
            ),
          ),
        ],
      ),
      customFooter: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Previous & Next navigation buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: _currentIndex > 0 ? _onPrevious : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFBBF24),
                      foregroundColor: const Color(0xFF78350F),
                      disabledBackgroundColor: const Color(0xFFF1F5F9),
                      disabledForegroundColor: const Color(0xFF94A3B8),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chevron_left_rounded, size: 16),
                        SizedBox(width: 2),
                        Text(
                          'Previous',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: _currentIndex < totalTools - 1 ? _onNext : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFBBF24),
                      foregroundColor: const Color(0xFF78350F),
                      disabledBackgroundColor: const Color(0xFFF1F5F9),
                      disabledForegroundColor: const Color(0xFF94A3B8),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Next',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Verify action button
            Obx(() {
              final isVerifying = widget.controller.isVerifyingTool.value;

              return SizedBox(
                height: 36,
                child: ElevatedButton.icon(
                  onPressed: isVerifying
                      ? null
                      : () async {
                          final currentTool = widget.controller.vehicleTools[_currentIndex];
                          final success = await widget.controller.verifyVehicleTool(
                            tool: currentTool,
                            status: _selectedStatus,
                            currentQty: _currentQty,
                          );
                          if (success) {
                            setState(() {});
                          }
                        },
                  icon: isVerifying
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                  label: Text(
                    isVerifying ? 'Verifying...' : 'Verify',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF10B981).withValues(alpha: 0.6),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
