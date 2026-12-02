import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import '../controllers/pending_approval_controller.dart';
import '../models/approval_model.dart';
import '../widgets/approval_action_dialog.dart';

class ApprovalDetailScreen extends StatefulWidget {
  final ApprovalModel approval;
  final bool isHistory;

  const ApprovalDetailScreen({
    super.key,
    required this.approval,
    this.isHistory = false,
  });

  @override
  State<ApprovalDetailScreen> createState() => _ApprovalDetailScreenState();
}

class _ApprovalDetailScreenState extends State<ApprovalDetailScreen> {
  PendingApprovalController? _pendingController;

  @override
  void initState() {
    super.initState();
    if (!widget.isHistory) {
      _pendingController = Get.isRegistered<PendingApprovalController>()
          ? Get.find<PendingApprovalController>()
          : Get.put(PendingApprovalController());

      final id = widget.approval.id.trim();
      if (id.isNotEmpty && id != 'null') {
        _pendingController!.fetchApprovalDetails(id);
      }

      final docTypeCode = widget.approval.documentType?.codeValue?.toLowerCase().trim() ?? '';
      final isJobSheet = docTypeCode == 'jobsheet';
      final isMaterialRequest = docTypeCode == 'materialrequest' || docTypeCode == 'material_request';
      final targetId = widget.approval.targetDocumentId;

      if (isJobSheet && targetId.isNotEmpty && targetId != 'null') {
        if (_pendingController!.loadedDocumentId.value != targetId ||
            _pendingController!.materialRequirements.isEmpty) {
          _pendingController!.fetchJobSheetMaterials(targetId);
        }
      } else if (isMaterialRequest && targetId.isNotEmpty && targetId != 'null') {
        if (_pendingController!.loadedDocumentId.value != targetId ||
            _pendingController!.materialRequirements.isEmpty) {
          _pendingController!.fetchMaterialRequestDetails(targetId);
        }
      }
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == '--') return '—';
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd-MM-yyyy hh:mm a').format(dateTime);
    } catch (_) {
      return dateStr;
    }
  }

  int _calculateAgeing(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == '--') return 0;
    try {
      final date = DateTime.parse(dateStr);
      return DateTime.now().difference(date).inDays;
    } catch (_) {
      return 0;
    }
  }

  void _openActionModal(BuildContext context, ApprovalModel approval, String status) {
    if (_pendingController == null) return;
    final targetApproval = _pendingController?.selectedApprovalDetails.value ?? approval;

    showApprovalActionDialog(
      context: context,
      approval: targetApproval,
      status: status,
      controller: _pendingController!,
      onConfirm: ({required remarks, approvedAmount, materialApprovals}) {
        _pendingController!.processApproval(
          id: targetApproval.id,
          status: status,
          remarks: remarks,
          approvedAmount: approvedAmount,
          materialApprovals: materialApprovals,
          onSuccess: () => Get.back(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final item = _pendingController?.selectedApprovalDetails.value ?? widget.approval;
    final docName = item.documentName ?? 'Approval Details';
    final docType = item.documentType?.codeValue ?? '—';
    final dept = item.department?.nameCode ?? '—';
    final status = item.status ?? 'Pending';
    final amount = item.amount?.toString() ?? '0';
    final level = item.level ?? '—';
    final createdBy = item.createdByRole ?? '—';
    final createdAt = item.createdAt;

    final roles = item.roles ?? [];
    final targetRole = roles.isEmpty
        ? '—'
        : roles.map((r) => r.role?.nameCode ?? '—').join(', ');

    final showBottomActions = !widget.isHistory && item.isPending;

    return CommonCustomDetailsPage(
      appBarTitle: docName,
      bottomAction: showBottomActions
          ? CommonFormActionBar(
              padding: EdgeInsets.zero,
              boxShadow: const [],
              actions: [
                CommonFormButton.outlined(
                  onPressed: () => _openActionModal(context, item, 'Rejected'),
                  label: 'Reject',
                  icon: Icons.close,
                  foregroundColor: AppColors.error,
                  borderColor: AppColors.error,
                ),
                CommonFormButton.primary(
                  onPressed: () => _openActionModal(context, item, 'Approved'),
                  label: 'Approve',
                  icon: Icons.check_circle_outline,
                  backgroundColor: AppColors.success,
                ),
              ],
            )
          : null,
      children: [
        // 1. Reference Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isHistory ? 'WORKFLOW LOG' : 'APPROVAL • PENDING',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    docName,
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: -0.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonCardBadge.type(docType),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(status),
                  ],
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Metric Grid
        CommonCardStatsRow(
          items: [
            CommonCardStatItem(
              label: 'DEPARTMENT',
              value: dept,
              alignment: CrossAxisAlignment.start,
            ),
            CommonCardStatItem(
              label: 'LEVEL',
              value: level,
              alignment: CrossAxisAlignment.center,
            ),
            CommonCardStatItem(
              label: 'REQUEST AMT',
              value: '₹$amount',
              alignment: CrossAxisAlignment.center,
            ),
            CommonCardStatItem(
              label: 'AGEING',
              value: '${_calculateAgeing(createdAt)} Days',
              alignment: CrossAxisAlignment.end,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Information Card
        _buildSectionCard(
          context: context,
          title: 'Approval Information',
          icon: Icons.info_outline,
          children: [
            _buildDetailRow('Document Name', docName),
            _buildDetailRow('Document Type', docType),
            _buildDetailRow('Department', dept),
            _buildDetailRow('Request Amount', '₹$amount', isHighlighted: true),
            _buildDetailRow('Approval Level', level),
            _buildDetailRow('Target Role', targetRole),
            _buildDetailRow('Status', status, isLast: true),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Audit Information Card
        _buildSectionCard(
          context: context,
          title: 'Audit Details',
          icon: Icons.history_outlined,
          children: [
            _buildDetailRow('Created By Role', createdBy),
            _buildDetailRow('Request Date', _formatDate(createdAt), isLast: !widget.isHistory && item.remarks == null),
          ],
        ),

        // 5. Decision & Remarks Card (if available)
        if (widget.isHistory || item.approvedBy != null || item.rejectedBy != null || item.remarks != null) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Decision & Remarks',
            icon: Icons.gavel_outlined,
            children: [
              if (item.approvedAmount != null)
                _buildDetailRow('Approved Amount', '₹${item.approvedAmount}', isHighlighted: true),
              if (item.approvedBy != null && item.approvedBy!.isNotEmpty)
                _buildDetailRow('Approved By', item.approvedBy!),
              if (item.approvedAt != null && item.approvedAt!.isNotEmpty)
                _buildDetailRow('Approved Date', _formatDate(item.approvedAt)),
              if (item.rejectedBy != null && item.rejectedBy!.isNotEmpty)
                _buildDetailRow('Rejected By', item.rejectedBy!),
              if (item.rejectedAt != null && item.rejectedAt!.isNotEmpty)
                _buildDetailRow('Rejected Date', _formatDate(item.rejectedAt)),
              _buildDetailRow('Remarks / Notes', item.remarks ?? '—', isLast: true),
            ],
          ),
        ],

        // 6. Materials Section
        if (!widget.isHistory && _pendingController != null)
          Obx(() {
            if (_pendingController!.isLoadingMaterials.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (_pendingController!.materialRequirements.isEmpty) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'REQUESTED MATERIAL ITEMS (${_pendingController!.materialRequirements.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                ..._pendingController!.materialRequirements.asMap().entries.map((entry) {
                  final idx = entry.key + 1;
                  final mat = entry.value;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CommonItemCard(
                      index: idx,
                      title: mat.item?.nameCode ?? 'Unknown Item',
                      bodyPadding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'REQUIRED QTY',
                                  style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${mat.requiredQty ?? 0}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'AVAILABLE QTY',
                                  style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${mat.availableQty ?? 0}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          }),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(9, 30, 66, 0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: theme.primaryColor),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlighted = false, bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                color: isHighlighted ? const Color(0xFF5B30A6) : const Color(0xFF1E293B),
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
