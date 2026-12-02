import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/tyre_scrap_retread_claim_controller.dart';
import '../models/tyre_order_models.dart';

class TyreOrderDetailsScreen extends StatelessWidget {
  final TyreOrderRecord? order;

  const TyreOrderDetailsScreen({
    super.key,
    this.order,
  });

  String _fmtDate(String? raw) {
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
    } else if (val == 'submitted') {
      return const Color(0xFFB45309);
    } else if (val.contains('closed') || val == 'cancelled') {
      return const Color(0xFFDC2626);
    } else if (val.contains('dispatch')) {
      return const Color(0xFF1D4ED8);
    } else {
      return const Color(0xFF475569);
    }
  }

  Color _orderTypeColor(String? type) {
    final val = (type ?? '').toLowerCase().trim();
    if (val == 'claim') {
      return const Color(0xFF0284C7); // Sky blue
    } else if (val == 'remould' || val == 'retread') {
      return const Color(0xFF7C3AED); // Purple
    } else if (val == 'scrap') {
      return const Color(0xFFEA580C); // Orange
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
    TyreOrderRecord? record = order;
    if (args is TyreOrderRecord) {
      record = args;
    } else if (args is Map && args['order'] is TyreOrderRecord) {
      record = args['order'];
    }

    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tyre Order Details')),
        body: const Center(child: Text('No details available.')),
      );
    }

    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final billText = record.billNo != null && record.billNo!.isNotEmpty
        ? record.billNo!
        : 'DRAFT ORDER';

    final statusText = record.statusCodeValue ?? 'Draft';
    final orderTypeText = record.orderType ?? 'Order';
    final statusUpper = (record.statusCodeValue ?? '').toUpperCase();
    final bool canDispatch = !statusUpper.contains('DISPATCH') && !statusUpper.contains('CLOSED');

    return CommonCustomDetailsPage(
      appBarTitle: 'Tyre Order Details',
      appBarActions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
          tooltip: 'Edit Order',
          onPressed: () async {
            await Get.toNamed(
              AppRoutes.tyreScrapRetreadClaimForm,
              arguments: {
                'orderId': record!.id,
                'isEdit': true,
              },
            );
            if (Get.isRegistered<TyreScrapRetreadClaimController>()) {
              Get.find<TyreScrapRetreadClaimController>().fetch(reset: true);
            }
          },
        ),
        if (canDispatch)
          IconButton(
            icon: const Icon(Icons.near_me_outlined, color: Colors.white, size: 20),
            tooltip: 'Dispatch Order',
            onPressed: () async {
              final controller = Get.isRegistered<TyreScrapRetreadClaimController>()
                  ? Get.find<TyreScrapRetreadClaimController>()
                  : Get.put(TyreScrapRetreadClaimController());
              await controller.dispatchOrder(
                context: context,
                record: record!,
              );
              Get.back();
            },
          ),
      ],
      children: [
        // 1. Reference Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TYRE SCRAP-RETREAD-CLAIM ORDER',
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
                    billText,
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
                    _buildBadge(orderTypeText, _orderTypeColor(orderTypeText)),
                    const SizedBox(width: 6),
                    _buildBadge(statusText, _statusColor(statusText)),
                  ],
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 2. Summary Metrics Card
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.03),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  label: 'TOTAL TYRES',
                  value: record.noOfTyres.toString(),
                  unit: 'tyres',
                ),
              ),
              Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: _buildMetricItem(
                  label: 'BALANCE QTY',
                  value: record.balanceQty.toString(),
                  unit: 'qty',
                  crossAxisAlignment: CrossAxisAlignment.center,
                ),
              ),
              Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: _buildMetricItem(
                  label: 'ATTACHED',
                  value: record.tyres.length.toString(),
                  unit: 'tyres',
                  crossAxisAlignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 3. Order Information Card
        _buildSectionCard(
          context: context,
          title: 'Order Information',
          icon: Icons.receipt_long_outlined,
          children: [
            _buildDetailRow('Vendor', record.vendorNameCode ?? '—'),
            _buildDetailRow('Location', record.locationNameCode ?? '—'),
            _buildDetailRow('Store', record.storeName ?? '—'),
            _buildDetailRow('Order Type', record.orderType ?? '—'),
            _buildDetailRow('Bill Date', _fmtDate(record.billDate)),
            _buildDetailRow('Scrap Date', _fmtDate(record.scrapDate)),
            if (record.saleRemarks != null && record.saleRemarks!.isNotEmpty)
              _buildDetailRow('Sale Remarks', record.saleRemarks!),
            _buildDetailRow('Created By', record.createdBy ?? '—'),
            _buildDetailRow('Created At', _fmtDate(record.createdAt)),
            if (record.updateBy != null && record.updateBy!.isNotEmpty)
              _buildDetailRow('Updated By', record.updateBy!),
            if (record.updateAt != null && record.updateAt!.isNotEmpty)
              _buildDetailRow('Updated At', _fmtDate(record.updateAt)),
          ],
        ),

        const SizedBox(height: 16),

        // 4. Attached Tyres Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Attached Tyres (${record.tyres.length})',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (record.tyres.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: Text(
                'No tyres attached to this order',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
            ),
          )
        else
          ...record.tyres.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final item = entry.value;
            final tyre = item.tyre;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.03),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tyre Header Row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.05),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#$idx',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tyre?.tyreNumber ?? 'Tyre Item',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                        if (item.saleAmount != null)
                          Text(
                            '₹${item.saleAmount}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Color(0xFF047857),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Tyre Body Details
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Make, Model, Size
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${tyre?.make ?? '—'} • ${tyre?.model ?? '—'}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            if (tyre?.size != null)
                              Text(
                                'Size: ${tyre!.size}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Badges Row (Stock Status + Inventory Status)
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (tyre?.stockStatus != null)
                              _buildBadge(tyre!.stockStatus!, const Color(0xFF0284C7)),
                            if (tyre?.inventoryStatus != null)
                              _buildBadge(tyre!.inventoryStatus!, const Color(0xFF7C3AED)),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Depth & KM Readings Row
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildMetricItem(
                                  label: 'CURRENT DEPTH',
                                  value: item.currentDepth != null
                                      ? '${item.currentDepth} mm'
                                      : (tyre?.currentDepth != null ? '${tyre!.currentDepth} mm' : '—'),
                                ),
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: 'INITIAL DEPTH',
                                  value: item.initialDepth != null
                                      ? '${item.initialDepth} mm'
                                      : (tyre?.initialDepth != null ? '${tyre!.initialDepth} mm' : '—'),
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                ),
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: 'TOTAL KMS',
                                  value: tyre?.totalKms != null ? '${tyre!.totalKms} km' : '—',
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Purchase Date & Costs
                        if (tyre?.purchaseDate != null || tyre?.purchaseCost != null || tyre?.currentCost != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (tyre?.purchaseDate != null)
                                Text(
                                  'Purchased: ${_fmtDateShort(tyre!.purchaseDate)}',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                ),
                              if (tyre?.currentCost != null)
                                Text(
                                  'Cost: ₹${tyre!.currentCost}',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                ),
                            ],
                          ),
                        ],

                        // Remarks
                        if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Remarks: ${item.remarks}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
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
          }),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    String? unit,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start,
  }) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
            if (unit != null) ...[
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ],
        ),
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
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 18, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
}
