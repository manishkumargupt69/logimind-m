import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import '../models/gate_pass_models.dart';

class GatePassDetailsScreen extends StatelessWidget {
  final GatePassRecord? gatePass;

  const GatePassDetailsScreen({
    super.key,
    this.gatePass,
  });

  String _fmtDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final normalized = raw.contains(' ') && !raw.contains('T') ? raw.replaceFirst(' ', 'T') : raw;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        return DateFormat('dd-MMM-yyyy hh:mm a').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  String _fmtDateShort(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final normalized = raw.contains(' ') && !raw.contains('T') ? raw.replaceFirst(' ', 'T') : raw;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        return DateFormat('dd-MMM-yyyy').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  Color _statusColor(String? status) {
    final val = (status ?? '').toLowerCase().trim();
    if (val == 'completed' || val == 'approved') {
      return const Color(0xFF047857);
    } else if (val == 'draft') {
      return const Color(0xFF6B21A8);
    } else if (val == 'submitted' || val == 'pending') {
      return const Color(0xFFB45309);
    } else if (val.contains('closed') || val == 'cancelled') {
      return const Color(0xFFDC2626);
    } else {
      return const Color(0xFF475569);
    }
  }

  Color _orderTypeColor(String? type) {
    final val = (type ?? '').toLowerCase().trim();
    if (val == 'claim') {
      return const Color(0xFF0284C7);
    } else if (val == 'remould' || val == 'retread') {
      return const Color(0xFF7C3AED);
    } else if (val == 'scrap') {
      return const Color(0xFFEA580C);
    }
    return const Color(0xFF475569);
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dynamic args = Get.arguments;
    GatePassRecord? record = gatePass;
    if (args is GatePassRecord) {
      record = args;
    } else if (args is Map && args['gatePass'] is GatePassRecord) {
      record = args['gatePass'];
    }

    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: Text('gatePass.detailsTitle'.tr)),
        body: Center(child: Text('gatePass.noDetailsAvailable'.tr)),
      );
    }

    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final gpNoText = record.gpNumber != null && record.gpNumber!.isNotEmpty
        ? record.gpNumber!
        : 'gatePass.singular'.tr.toUpperCase();

    final statusText = record.statusCodeValue ?? 'Pending';
    final orderTypeText = record.orderType ?? 'gatePass.singular'.tr;
    final returnableText = record.isReturnable
        ? 'gatePass.returnable'.tr
        : 'gatePass.nonReturnable'.tr;

    return CommonCustomDetailsPage(
      appBarTitle: 'gatePass.detailsTitle'.tr,
      children: [
        // 1. Reference Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'gatePass.fleetMaintenanceHeader'.tr,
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    gpNoText,
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildBadge(orderTypeText, _orderTypeColor(record.orderType)),
                    const SizedBox(width: 6),
                    _buildBadge(returnableText, record.isReturnable ? const Color(0xFF0D9488) : const Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    _buildBadge(statusText, _statusColor(statusText)),
                  ],
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 2. Gate Pass Information Card
        _buildSectionCard(
          context: context,
          title: 'gatePass.information'.tr,
          icon: Icons.receipt_long_outlined,
          rows: [
            _buildDetailRow('label.gpNumber'.tr, record.gpNumber ?? '—'),
            _buildDetailRow('label.gpDate'.tr, _fmtDateShort(record.gpDate)),
            _buildDetailRow('label.orderType'.tr, record.orderType ?? '—'),
            _buildDetailRow(
              'label.isReturnable'.tr,
              record.isReturnable ? 'label.yes'.tr : 'label.no'.tr,
            ),
            _buildDetailRow('label.purpose'.tr, record.purposeCodeValue ?? '—'),
            _buildDetailRow('label.totalValue'.tr, '₹${record.totalValue.toStringAsFixed(2)}'),
          ],
        ),

        const SizedBox(height: 16),

        // 3. Location, Store & Vendor Card
        _buildSectionCard(
          context: context,
          title: 'gatePass.locationAndVendor'.tr,
          icon: Icons.storefront_outlined,
          rows: [
            _buildDetailRow('label.location'.tr, record.locationNameCode ?? '—'),
            _buildDetailRow('label.store'.tr, record.storeName ?? '—'),
            _buildDetailRow('label.vendorName'.tr, record.vendorNameCode ?? '—'),
            if (record.vendorAddress != null && record.vendorAddress!.isNotEmpty)
              _buildDetailRow('label.vendorAddress'.tr, record.vendorAddress!),
          ],
        ),

        const SizedBox(height: 16),

        // 4. Dispatch Information Card
        _buildSectionCard(
          context: context,
          title: 'gatePass.dispatchDetails'.tr,
          icon: Icons.local_shipping_outlined,
          rows: [
            _buildDetailRow('gatePass.dispatchedBy'.tr, record.dispatchBy ?? '—'),
            _buildDetailRow('label.dispatchDate'.tr, _fmtDateTime(record.dispatchDate)),
          ],
        ),

        const SizedBox(height: 16),

        // 5. Audit Details Card
        _buildSectionCard(
          context: context,
          title: 'gatePass.auditDetails'.tr,
          icon: Icons.history_outlined,
          rows: [
            _buildDetailRow('label.createdBy'.tr, record.createdBy ?? '—'),
            _buildDetailRow('label.role'.tr, record.createdByRole ?? '—'),
            _buildDetailRow('label.createdAt'.tr, _fmtDateTime(record.createdAt)),
            if (record.updateBy != null && record.updateBy!.isNotEmpty)
              _buildDetailRow('label.updatedBy'.tr, record.updateBy!),
            if (record.updateAt != null && record.updateAt!.isNotEmpty)
              _buildDetailRow('label.updatedAt'.tr, _fmtDateTime(record.updateAt)),
          ],
        ),

        // 6. Remarks Card
        if (record.remarks != null && record.remarks!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'label.remarks'.tr,
            icon: Icons.notes_outlined,
            content: Text(
              record.remarks!,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF334155),
                height: 1.4,
              ),
            ),
          ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    List<Widget>? rows,
    Widget? content,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.02),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(icon, size: 17, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: content ?? Column(children: rows ?? []),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
