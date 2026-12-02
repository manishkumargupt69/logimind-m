import 'package:flutter/material.dart';

/// Renders the dynamic body content for an added tyre card in the
/// Tyre Scrap-Retread-Claim form screen.
class AddedTyreCardContent extends StatelessWidget {
  /// The raw tyre data map.
  final Map<String, dynamic> item;

  /// Whether to display the sale amount. Only true for Scrap orders.
  final bool showSaleAmount;

  const AddedTyreCardContent({
    super.key,
    required this.item,
    this.showSaleAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    final stockObj = item['stockStatus'] is Map ? item['stockStatus'] : null;
    final invObj = item['inventoryStatus'] is Map ? item['inventoryStatus'] : null;

    final stockStatus = stockObj?['status']?.toString() ?? stockObj?['nameCode']?.toString();
    final inventoryStatus = invObj?['status']?.toString() ?? invObj?['nameCode']?.toString();
    final saleAmount = item['saleAmount']?.toString();
    final remarks = item['remarks']?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Badges & Sale Amount Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (stockStatus != null)
                    _buildPillBadge(stockStatus, const Color(0xFF0284C7)),
                  if (inventoryStatus != null)
                    _buildPillBadge(inventoryStatus, const Color(0xFF7C3AED)),
                ],
              ),
            ),
            if (showSaleAmount && saleAmount != null && saleAmount.isNotEmpty) ...[
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Sale Amount: ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    '₹$saleAmount',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),

        const SizedBox(height: 8),

        // Stats row (Depths & KMs)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'CURR DEPTH',
                  '${item['currentDepth'] ?? '—'} mm',
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'ORIG DEPTH',
                  '${item['initialDepth'] ?? '—'} mm',
                  crossAxisAlignment: CrossAxisAlignment.center,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'TOTAL KMS',
                  '${item['totalKms'] ?? 0} km',
                  crossAxisAlignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
        ),

        if (remarks != null && remarks.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Remarks: $remarks',
            style: const TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPillBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMetricItem(
    String label,
    String value, {
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start,
  }) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.3,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
