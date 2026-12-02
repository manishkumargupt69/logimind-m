import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/material_issue_controller.dart';
import '../../models/material_issue_model.dart';

class MaterialIssueCard extends StatelessWidget {
  final MaterialIssueModel item;
  final bool showIssueButton;
  final bool showConsumeButton;
  final bool showReturnButton;
  final bool showExtraQtys;

  const MaterialIssueCard({
    super.key,
    required this.item,
    this.showIssueButton = false,
    this.showConsumeButton = false,
    this.showReturnButton = false,
    this.showExtraQtys = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<MaterialIssueController>();

    // Format Date
    String formattedDate = '—';
    try {
      if (item.mrDate != null && item.mrDate!.isNotEmpty) {
        final parsed = DateTime.parse(item.mrDate!);
        formattedDate = DateFormat('dd/MM/yy').format(parsed);
      }
    } catch (_) {
      formattedDate = item.mrDate ?? '—';
    }

    String reqDetailsText = '—';
    if (item.requestType != null) {
      if (item.requestType == 'EMPLOYEE') {
        reqDetailsText = item.employeeFullName ?? '—';
      } else if (item.requestType == 'VEHICLE') {
        reqDetailsText = item.vehicleNumber ?? '—';
      } else if (item.requestType == 'JOBSHEET') {
        reqDetailsText = item.jobSheetNumber ?? '—';
      } else if (item.requestType == 'ORM') {
        reqDetailsText = item.ormNumber ?? '—';
      }
    }

    Widget? actionBtn;
    if (showIssueButton) {
      actionBtn = CommonCardActionButton(
        label: 'ISSUE',
        color: primaryColor,
        onTap: () => controller.showIssueDialog(item),
      );
    } else if (showConsumeButton) {
      actionBtn = CommonCardActionButton(
        label: 'CONSUME',
        color: primaryColor,
        onTap: () => controller.showConsumeDialog(item),
      );
    } else if (showReturnButton) {
      actionBtn = CommonCardActionButton(
        label: 'RETURN',
        color: primaryColor,
        onTap: () => controller.showReturnDialog(item),
      );
    }

    return CommonCard(
      header: CommonCardHeader(
        title: item.mrNumber,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  item.mrNumber,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : primaryColor,
                    fontSize: 18.0,
                    letterSpacing: 0.2,
                  ),
                ),

              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (formattedDate.isNotEmpty) ...[

                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                    ),
                  ),
                ],
                if (item.statusCodeValue != null && item.statusCodeValue!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  CommonCardBadge.status(item.statusCodeValue!),
                ],
              ],
            ),
          ],
        ),
        actions: [
          ?actionBtn,
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Target Name & Request Type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  reqDetailsText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              RichText(
                text: TextSpan(
                  text: 'TYPE: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: item.requestType ?? '—',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Metrics Grid
          if (showConsumeButton || showReturnButton)
            Row(
              children: [
                _buildQtyCol("Issued QTY", item.totalIssuedQty, CrossAxisAlignment.start, isDark),
                _buildQtyCol("Consumed QTY", item.totalConsumedQty, CrossAxisAlignment.center, isDark),
                _buildQtyCol("Returned QTY", item.totalReturnedQty, CrossAxisAlignment.end, isDark),
              ],
            )
          else ...[
            Row(
              children: [
                _buildQtyCol("Requested QTY", item.totalRequestedQty, CrossAxisAlignment.start, isDark),
                _buildQtyCol("Approved QTY", item.totalApprovedQty, CrossAxisAlignment.center, isDark),
                _buildQtyCol("Issued QTY", item.totalIssuedQty, CrossAxisAlignment.end, isDark),
              ],
            ),
            if (showExtraQtys) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildQtyCol("Returned", item.totalReturnedQty, CrossAxisAlignment.start, isDark),
                  _buildQtyCol("Consumed", item.totalConsumedQty, CrossAxisAlignment.end, isDark),
                ],
              ),
            ],
          ],

          if (item.remarks != null && item.remarks!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Remarks: ${item.remarks}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQtyCol(String label, num? value, CrossAxisAlignment alignment, bool isDark) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${value ?? 0}',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
