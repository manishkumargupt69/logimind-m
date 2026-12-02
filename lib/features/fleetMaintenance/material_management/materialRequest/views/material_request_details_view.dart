import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import '../controllers/material_request_controller.dart';


class MaterialRequestDetailsView extends StatefulWidget {
  final String mrId;

  const MaterialRequestDetailsView({super.key, required this.mrId});

  @override
  State<MaterialRequestDetailsView> createState() => _MaterialRequestDetailsViewState();
}

class _MaterialRequestDetailsViewState extends State<MaterialRequestDetailsView> {
  final controller = Get.find<MaterialRequestController>();

  @override
  void initState() {
    super.initState();
    controller.fetchDetails(widget.mrId);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'completed':
      case 'approved':
        return const Color(0xFF047857);
      case 'draft':
        return const Color(0xFF6B21A8);
      case 'submitted':
        return const Color(0xFFB45309);
      case 'closed':
      case 'cancelled':
        return const Color(0xFFDC2626);
      case 'under review':
      case 'under_review':
      case 'pending':
        return const Color(0xFF1D4ED8);
      default:
        return Colors.blueGrey;
    }
  }

  String _fmtDt(String? dtStr, {bool includeTime = true}) {
    if (dtStr == null || dtStr.isEmpty) return '—';
    try {
      final parsed = DateTime.parse(dtStr);
      return DateFormat(includeTime ? 'dd MMM yyyy hh:mm a' : 'dd MMM yyyy').format(parsed);
    } catch (_) {
      return dtStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isDetailsLoading.value) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      if (controller.detailsErrorMsg.value != null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(controller.detailsErrorMsg.value!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
            ),
          ),
        );
      }

      final data = controller.mrDetailsData;
      final statusText = data['status']?['codeValue'] ?? '—';

      return CommonCustomDetailsPage(
        appBarTitle: data['mrNumber'] ?? 'Material Request Details',
        children: [
          // 1. Reference Header (Custom Implementation)
          _buildReferenceHeader(
            'PROCUREMENT',
            data['mrNumber'] ?? '—',
            [
              _buildBadge(statusText, _statusColor(statusText)),
              _buildBadge(data['requestType'] ?? '—', Colors.blueGrey.shade600, isTag: true),
            ],
          ),
          const SizedBox(height: 14),

          // 2. Metric Grid (Custom Implementation)
          _buildMetricGrid([
            _MetricData(Icons.storefront_outlined, 'Store', data['store']?['storeName'] ?? '—'),
            _MetricData(
              Icons.calendar_today_outlined,
              'MR Date',
              _fmtDt(data['mrDate'], includeTime: false),
              subtitle: data['mrDate'] != null ? DateFormat('hh:mm a').format(DateTime.parse(data['mrDate'])) : null,
            ),
            _MetricData(Icons.shopping_cart_outlined, 'Total Qty', '${data['totalRequestedQty'] ?? 0}'),
            _MetricData(Icons.person_outline, 'Created By', data['createdBy'] ?? '—', subtitle: data['createdByRole']),
          ]),
          const SizedBox(height: 14),

          // 3. Information Card (Custom Implementation)
          _buildSectionCard(
            title: 'Request Information',
            children: [
              _buildDetailRow('MR Number', data['mrNumber'] ?? '—', icon: Icons.numbers, isHighlighted: true),
              _buildDetailRow('Request Type', data['requestType'] ?? '—', icon: Icons.category_outlined),
              _buildDetailRow('MR Date', _fmtDt(data['mrDate']), icon: Icons.event),
              _buildDetailRow('Store Name', data['store']?['storeName'] ?? '—', icon: Icons.store),
              if (data['remarks'] != null && data['remarks'].toString().trim().isNotEmpty)
                _buildDetailRow('Remarks', data['remarks'], icon: Icons.comment_outlined),
            ],
          ),
          const SizedBox(height: 14),

          // 4. Items List Header
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'REQUESTED MATERIAL ITEMS',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 0.5,
                color: Color(0xFF64748B),
              ),
            ),
          ),

          // 5. Items List (Custom Tailored Material Cards)
          ...(data['materialRequestDetails'] as List? ?? []).map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5B30A6).withValues(alpha: 0.05),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                    ),
                    child: Text(
                      (item['itemName'] ?? '—').toString().toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF5B30A6),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0.1,
                      ),
                      softWrap: true,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildDetailRow('Item Code', item['itemDescription'] ?? '—', isBold: true),
                        _buildDetailRow('UOM', item['uom'] ?? '—'),
                        _buildDetailRow('Requested Qty', '${item['requestedQty'] ?? 0}', isHighlighted: true),
                        _buildDetailRow('Need Date', _fmtDt(item['needDate'], includeTime: false)),
                        _buildDetailRow('Stock Status', item['stockStatus']?['nameCode'] ?? '—'),
                        _buildDetailRow('Inv Status', item['inventoryStatus']?['nameCode'] ?? '—'),
                        if (item['remarks'] != null && item['remarks'].toString().trim().isNotEmpty)
                          _buildDetailRow('Item Notes', item['remarks'], isItalic: true),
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
    });
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CUSTOM UI HELPER WIDGETS (Independent Implementation)
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildReferenceHeader(String category, String ref, List<Widget> badges) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(category.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                ref,
                style: const TextStyle(color: Color(0xFF5B30A6), fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.2),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(mainAxisSize: MainAxisSize.min, children: badges),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(String text, Color color, {bool isTag = false}) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isTag ? const Color(0xFFF1F5F9) : color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: isTag ? const Color(0xFFE2E8F0) : color.withValues(alpha: 0.28), width: 0.9),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(fontWeight: FontWeight.w800, color: isTag ? const Color(0xFF475569) : color, fontSize: 9.5, letterSpacing: 0.3),
      ),
    );
  }

  Widget _buildMetricGrid(List<_MetricData> items) {
    List<Widget> rows = [];
    for (var i = 0; i < items.length; i += 2) {
      rows.add(
        Row(
          children: [
            Expanded(child: _buildMetricCard(items[i])),
            const SizedBox(width: 8),
            if (i + 1 < items.length) Expanded(child: _buildMetricCard(items[i + 1])) else const Spacer(),
          ],
        ),
      );
      if (i + 2 < items.length) rows.add(const SizedBox(height: 8));
    }
    return Column(children: rows);
  }

  Widget _buildMetricCard(_MetricData m) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(m.icon, color: const Color(0xFF5B30A6), size: 15),
              Text(m.label.toUpperCase(), style: const TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 5),
          Text(m.value, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
          if (m.subtitle != null) Text(m.subtitle!, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(title, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w900, fontSize: 15)),
          ),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.all(16), child: Column(children: children)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {IconData? icon, bool isHighlighted = false, bool isBold = false, bool isItalic = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 8),
          ],
          Expanded(flex: 4, child: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500))),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                color: isHighlighted ? const Color(0xFF5B30A6) : const Color(0xFF1E293B),
                fontWeight: (isHighlighted || isBold) ? FontWeight.bold : FontWeight.w600,
                fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricData {
  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  _MetricData(this.icon, this.label, this.value, {this.subtitle});
}
