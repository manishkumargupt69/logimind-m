import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/gsrn_controller.dart';
import '../models/gsrn_model.dart';

void openGsRnDetailSheet(BuildContext context, GSRNHeader item) {
  final controller = Get.find<GsRnController>();
  controller.fetchDetails(item.id);
  Get.to(() => const GsRnDetailsPage());
}

class GsRnDetailsPage extends StatelessWidget {
  const GsRnDetailsPage({super.key});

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
    if (val == 'approved' || val == 'submitted') {
      return const Color(0xFF047857);
    } else if (val == 'draft') {
      return const Color(0xFF6B21A8);
    } else if (val == 'pending') {
      return const Color(0xFFB45309);
    } else if (val.contains('rejected') || val.contains('cancelled')) {
      return const Color(0xFFDC2626);
    } else {
      return const Color(0xFF475569);
    }
  }

  Color _typeColor(String? type) {
    final val = (type ?? '').toLowerCase().trim();
    if (val == 'claim') {
      return const Color(0xFF0284C7);
    } else if (val == 'po') {
      return const Color(0xFF7C3AED);
    } else if (val == 'direct') {
      return const Color(0xFF059669);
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
    final controller = Get.find<GsRnController>();
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return Obx(() {
      if (controller.isLoadingDetails.value) {
        return Scaffold(
          appBar: AppBar(title: const Text('GSRN Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }

      final item = controller.selectedItemDetails.value;
      if (item == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('GSRN Details')),
          body: const Center(child: Text('Failed to load details')),
        );
      }

      // Audit rows
      final hasCreatedBy = item.createdBy != null && item.createdBy!.isNotEmpty;
      final hasCreatedRole = item.createdByRole != null && item.createdByRole!.isNotEmpty;
      final hasCreatedAt = item.createdAt != null && item.createdAt!.isNotEmpty;
      final hasUpdatedBy = item.updateBy != null && item.updateBy!.isNotEmpty;
      final hasUpdatedAt = item.updateAt != null && item.updateAt!.isNotEmpty;
      final hasAuditInfo = hasCreatedBy || hasCreatedRole || hasCreatedAt || hasUpdatedBy || hasUpdatedAt;

      final auditRows = <Widget>[];
      if (hasCreatedBy) auditRows.add(_buildDetailRow('Created By', item.createdBy!));
      if (hasCreatedRole) auditRows.add(_buildDetailRow('Role', item.createdByRole!));
      if (hasCreatedAt) auditRows.add(_buildDetailRow('Created Date', _fmtDateTime(item.createdAt)));
      if (hasUpdatedBy) auditRows.add(_buildDetailRow('Updated By', item.updateBy!));
      if (hasUpdatedAt) auditRows.add(_buildDetailRow('Updated Date', _fmtDateTime(item.updateAt), isLast: true));

      // Shipping & Invoice rows
      final shippingRows = <Widget>[];
      if (item.deliveryChallan.isNotEmpty) {
        shippingRows.add(_buildDetailRow('DC No', item.deliveryChallan));
      }
      final dcDateFmt = _fmtDateShort(item.deliveryChallanDate);
      if (item.deliveryChallanDate != null && item.deliveryChallanDate!.isNotEmpty && dcDateFmt != '—') {
        shippingRows.add(_buildDetailRow('DC Date', dcDateFmt));
      }
      if (item.invoice.isNotEmpty) {
        shippingRows.add(_buildDetailRow('Invoice No', item.invoice));
      }
      final invDateFmt = _fmtDateShort(item.invoiceDate);
      if (item.invoiceDate != null && item.invoiceDate!.isNotEmpty && invDateFmt != '—') {
        shippingRows.add(_buildDetailRow('Invoice Date', invDateFmt, isLast: true));
      }

      // GSRN Info rows
      final gsrnInfoRows = <Widget>[];
      if (item.gsrnType.isNotEmpty) gsrnInfoRows.add(_buildDetailRow('GSRN Type', item.gsrnType));
      if (item.gsrnBasis.isNotEmpty) gsrnInfoRows.add(_buildDetailRow('GSRN Basis', item.gsrnBasis));
      if (item.poNumber != null && item.poNumber!.isNotEmpty) gsrnInfoRows.add(_buildDetailRow('PO Number', item.poNumber!, isLast: true));

      // Location & Vendor rows
      final locationVendorRows = <Widget>[];
      if (item.vendorNameCode.isNotEmpty) locationVendorRows.add(_buildDetailRow('Vendor Name', item.vendorNameCode));
      if (item.branchNameCode.isNotEmpty) locationVendorRows.add(_buildDetailRow('Branch', item.branchNameCode));
      if (item.storeName.isNotEmpty) locationVendorRows.add(_buildDetailRow('Store', item.storeName));
      if (item.itemGroupNameCode.isNotEmpty) locationVendorRows.add(_buildDetailRow('Item Group', item.itemGroupNameCode, isLast: true));

      return CommonCustomDetailsPage(
        appBarTitle: 'GSRN Details',
        children: [
          // 1. Reference Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PROCUREMENT • GSRN',
                style: TextStyle(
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
                      item.gsrnNumber,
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
                      if (item.gsrnType.isNotEmpty) ...[
                        _buildBadge(item.gsrnType, _typeColor(item.gsrnType)),
                        const SizedBox(width: 6),
                      ],
                      if (item.gsrnBasis.isNotEmpty) ...[
                        _buildBadge(item.gsrnBasis, const Color(0xFF0284C7)),
                        const SizedBox(width: 6),
                      ],
                      if (item.status.isNotEmpty)
                        _buildBadge(item.status, _statusColor(item.status)),
                    ],
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 2. GSRN Information Card
          _buildSectionCard(
            context: context,
            title: 'GSRN Information',
            icon: Icons.receipt_long_outlined,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonCardStatsRow(
                  items: [
                    CommonCardStatItem(label: 'GSRN DATE', value: _fmtDateShort(item.gsrnDate)),
                    CommonCardStatItem(label: 'TOTAL QTY', value: '${item.totalGsrnQty % 1 == 0 ? item.totalGsrnQty.toInt() : item.totalGsrnQty}'),
                    if (item.poNumber != null && item.poNumber!.isNotEmpty)
                      CommonCardStatItem(label: 'PO NUMBER', value: item.poNumber!),
                  ],
                ),
                if (gsrnInfoRows.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 12),
                  ...gsrnInfoRows,
                ],
              ],
            ),
          ),

          // 3. Location & Vendor Card
          if (locationVendorRows.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildSectionCard(
              context: context,
              title: 'Location & Vendor Details',
              icon: Icons.storefront_outlined,
              rows: locationVendorRows,
            ),
          ],

          // 4. Shipping & Invoice Card
          if (shippingRows.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildSectionCard(
              context: context,
              title: 'Shipping & Invoice Info',
              icon: Icons.local_shipping_outlined,
              rows: shippingRows,
            ),
          ],

          // 5. Audit Details Card
          if (hasAuditInfo) ...[
            const SizedBox(height: 16),
            _buildSectionCard(
              context: context,
              title: 'Audit Details',
              icon: Icons.history_outlined,
              rows: auditRows,
            ),
          ],

          // 6. Remarks Card
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildSectionCard(
              context: context,
              title: 'Remarks',
              icon: Icons.notes_outlined,
              content: Text(
                item.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF334155),
                  height: 1.4,
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Line Items Header
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'LINE ITEMS (${item.details.length})',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: theme.primaryColor,
                  letterSpacing: 0.5,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Line Items List
          ...item.details.asMap().entries.map((entry) {
            final line = entry.value;
            final idx = entry.key + 1;
            final isClaim = item.gsrnType == 'Claim';

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CommonItemCard(
                index: idx,
                title: line.itemNameCode,
                subtitle: line.itemCode,
                tag: isClaim && line.tyreNumber.isNotEmpty
                    ? CommonCardBadge(
                  label: 'TYRE: ${line.tyreNumber}',
                  backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                  textColor: theme.primaryColor,
                )
                    : null,
                actions: [
                  if (line.stockStatus.isNotEmpty)
                    CommonCardBadge(
                      label: line.stockStatus,
                      backgroundColor: theme.primaryColor.withValues(alpha: 0.08),
                      textColor: theme.primaryColor,
                    ),
                ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonCardStatsRow(
                      items: [
                        CommonCardStatItem(label: 'QTY', value: '${line.gsrnQty % 1 == 0 ? line.gsrnQty.toInt() : line.gsrnQty} ${line.gsrnUom}'),
                        CommonCardStatItem(label: 'RATE', value: '₹${line.gsrnRate % 1 == 0 ? line.gsrnRate.toInt() : line.gsrnRate}'),
                        CommonCardStatItem(label: 'AMOUNT', value: '₹${line.amount % 1 == 0 ? line.amount.toInt() : line.amount}'),
                      ],
                    ),
                    if (line.item.serialNumber || line.needsSerial || line.serialNumbers.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => _showSerialsDialog(context, line.serialNumbers, line.itemNameCode),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.indigo.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.qr_code_rounded, size: 16, color: Colors.indigo),
                                  const SizedBox(width: 8),
                                  Text(
                                    'SERIAL NUMBERS (${line.serialNumbers.length})',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.indigo),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (line.remarks.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      RichText(
                        text: TextSpan(
                          text: 'REMARKS: ',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                          children: [
                            TextSpan(
                              text: line.remarks,
                              style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      );
    });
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
            child: content ?? Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows ?? []),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8.0),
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

  void _showSerialsDialog(
      BuildContext context,
      List<String> serials,
      String itemName,
      ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
            maxWidth: MediaQuery.of(context).size.width * 0.90,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.qr_code_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Serial Numbers',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (itemName.isNotEmpty)
                            Text(
                              itemName,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Close Button
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: serials.isEmpty
                      ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No serial numbers available',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                      : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                        child: GridView.builder(
                          shrinkWrap: true,
                          itemCount: serials.length,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 3.5,
                          ),
                          itemBuilder: (context, index) {
                            final sn = serials[index];

                            return Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.05,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                ),
                              ),
                              child: Text(
                                sn,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.9,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
