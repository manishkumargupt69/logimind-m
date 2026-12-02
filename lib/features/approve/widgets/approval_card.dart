import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import '../models/approval_model.dart';

enum ApprovalCardType { pending, history }

class PendingApprovalCard extends StatelessWidget {
  final ApprovalModel approval;
  final ApprovalCardType cardType;
  final bool showActions;
  final bool showApprovedAmount;
  final bool showDecisionInfo;
  final bool showAgeing;
  final VoidCallback? onTitleTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onViewDetails;

  const PendingApprovalCard({
    super.key,
    required this.approval,
    this.cardType = ApprovalCardType.pending,
    this.showActions = true,
    this.showApprovedAmount = false,
    this.showDecisionInfo = false,
    this.showAgeing = true,
    this.onTitleTap,
    this.onApprove,
    this.onReject,
    this.onViewDetails,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == '--' || dateStr == '—') return '—';
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy hh:mm a').format(dateTime);
    } catch (_) {
      return dateStr;
    }
  }

  int _calculateAgeing(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == '--' || dateStr == '—') return 0;
    try {
      final date = DateTime.parse(dateStr);
      return DateTime.now().difference(date).inDays;
    } catch (_) {
      return 0;
    }
  }

  String _formatAmount(double? amt) {
    if (amt == null) return '₹0';
    try {
      if (amt == amt.toInt()) {
        return '₹${NumberFormat('#,##,###').format(amt.toInt())}';
      }
      return '₹${NumberFormat('#,##,###.##').format(amt)}';
    } catch (_) {
      return '₹$amt';
    }
  }

  Widget _buildLabelValueCol({
    required String label,
    required String value,
    required bool isDark,
    CrossAxisAlignment alignment = CrossAxisAlignment.start,
  }) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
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
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final dept = approval.department?.nameCode ?? '—';
    final docName = approval.documentName ?? 'No Name';
    final docType = approval.documentType?.codeValue ?? '—';
    final status = approval.status ?? 'Pending';
    final level = approval.level ?? '—';
    final createdBy = approval.createdByRole ?? '—';
    final createdAt = approval.createdAt ?? '—';

    final isHistory = cardType == ApprovalCardType.history;
    final isApproved = approval.isApproved;
    final isRejected = approval.isRejected;
    final approvedBy = approval.approvedBy;
    final approvedAt = approval.approvedAt;
    final rejectedBy = approval.rejectedBy;
    final rejectedAt = approval.rejectedAt;
    final remarks = approval.remarks;
    final hasApprovedAmt = approval.approvedAmount != null && approval.approvedAmount! > 0;

    final raw = approval.rawJson ?? {};
    final vehicleNo = (raw['vehicleNumber'] ?? raw['vehicleNo'] ?? raw['vehicle']?['registrationNumber'])?.toString().trim();
    final locationName = (raw['locationName'] ?? raw['location']?['name'] ?? raw['branchName'])?.toString().trim();
    final vendorName = (raw['vendorName'] ?? raw['vendor']?['name'] ?? raw['supplierName'])?.toString().trim();

    String? secondaryContext;
    if (vehicleNo != null && vehicleNo.isNotEmpty) {
      secondaryContext = 'Veh: $vehicleNo';
    } else if (locationName != null && locationName.isNotEmpty) {
      secondaryContext = 'Loc: $locationName';
    } else if (vendorName != null && vendorName.isNotEmpty) {
      secondaryContext = 'Vendor: $vendorName';
    }

    final List<CommonCardStatItem> statsItems = [
      CommonCardStatItem(
        label: 'REQUEST AMT',
        value: _formatAmount(approval.amount),
        alignment: CrossAxisAlignment.start,
      ),
      if (showAgeing)
        CommonCardStatItem(
          label: 'AGEING',
          value: '${_calculateAgeing(createdAt)} Days',
          alignment: hasApprovedAmt ? CrossAxisAlignment.center : CrossAxisAlignment.end,
        ),
      if (hasApprovedAmt)
        CommonCardStatItem(
          label: 'APPROVED AMT',
          value: _formatAmount(approval.approvedAmount),
          alignment: CrossAxisAlignment.end,
        ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CommonCard(
        onTap: onViewDetails,
        header: CommonCardHeader(
          title: docName,
          titleFontSize: 17.0,
          leading: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onTitleTap ?? onViewDetails,
                borderRadius: BorderRadius.circular(4),
                child: Text(
                  docName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : primaryColor,
                    fontSize: 16.5,
                    letterSpacing: 0.2,
                    decoration: onTitleTap != null ? TextDecoration.underline : TextDecoration.none,
                    decorationColor: isDark ? Colors.white : primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (docType != '—' && docType.isNotEmpty) ...[
                    CommonCardBadge.type(docType),
                    const SizedBox(width: 6),
                  ],
                  CommonCardBadge.status(status),
                ],
              ),
            ],
          ),
          actions: [
            if (!isHistory && showActions && onApprove != null) ...[
              CommonCardIconButton(
                icon: Icons.check,
                color: AppColors.success.withValues(alpha: 0.15),
                iconColor: AppColors.success,
                size: 28,
                iconSize: 16,
                tooltip: 'Approve',
                onTap: onApprove!,
              ),
              const SizedBox(width: 6),
            ],
            if (!isHistory && showActions && onReject != null) ...[
              CommonCardIconButton(
                icon: Icons.close,
                color: AppColors.error.withValues(alpha: 0.15),
                iconColor: AppColors.error,
                size: 28,
                iconSize: 16,
                tooltip: 'Reject',
                onTap: onReject!,
              ),
              const SizedBox(width: 6),
            ],
            CommonCardMenuButton<String>(
              onSelected: (value) {
                if (value == 'view_details') {
                  onViewDetails?.call();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'view_details',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Department & Level
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildLabelValueCol(
                    label: 'DEPARTMENT',
                    value: dept,
                    isDark: isDark,
                    alignment: CrossAxisAlignment.start,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildLabelValueCol(
                    label: secondaryContext != null ? 'LEVEL ($secondaryContext)' : 'LEVEL',
                    value: level,
                    isDark: isDark,
                    alignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Metrics Row
            CommonCardStatsRow(items: statsItems),
            const SizedBox(height: 10),

            // Row 3: Requested On & Created By
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildLabelValueCol(
                    label: 'REQUESTED ON',
                    value: _formatDate(createdAt),
                    isDark: isDark,
                    alignment: CrossAxisAlignment.start,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildLabelValueCol(
                    label: 'CREATED BY',
                    value: createdBy,
                    isDark: isDark,
                    alignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),

            // Row 4: Decision Info Section
            if (isHistory || isApproved || isRejected || showDecisionInfo) ...[
              if (isApproved || (approvedBy != null && approvedBy.isNotEmpty)) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildLabelValueCol(
                        label: 'APPROVED BY',
                        value: approvedBy ?? '—',
                        isDark: isDark,
                        alignment: CrossAxisAlignment.start,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildLabelValueCol(
                        label: 'APPROVED TIME',
                        value: _formatDate(approvedAt),
                        isDark: isDark,
                        alignment: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
              ],
              if (isRejected || (rejectedBy != null && rejectedBy.isNotEmpty)) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildLabelValueCol(
                        label: 'REJECTED BY',
                        value: rejectedBy ?? '—',
                        isDark: isDark,
                        alignment: CrossAxisAlignment.start,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildLabelValueCol(
                        label: 'REJECTED TIME',
                        value: _formatDate(rejectedAt),
                        isDark: isDark,
                        alignment: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
              ],
              if (remarks != null && remarks.trim().isNotEmpty && remarks != '--' && remarks != '—') ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.grey800.withValues(alpha: 0.5) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDark ? AppColors.grey700 : const Color(0xFFE2E8F0),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.chat_bubble_outline_rounded, size: 13, color: Color(0xFF64748B)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Remarks: $remarks',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
