import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/bid_summary_model.dart';
import 'bid_response_helpers.dart';

class BidSectionOverviewCard extends StatelessWidget {
  final BidSummaryBidSection section;
  final bool canSelect;

  const BidSectionOverviewCard({
    super.key,
    required this.section,
    required this.canSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allSuppliers = section.details.expand((d) => d.suppliers).toList();
    final respondedCount = allSuppliers.where((s) => s.response != null).length;
    final totalCount = allSuppliers.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Line 1: BID NUMBER (left) & DEADLINE (right)
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Row(
                  children: [
                    Icon(Icons.confirmation_number_outlined,
                        size: 15, color: theme.primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'BID NUMBER',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            section.bidNumber ?? '-',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.schedule_rounded,
                        size: 14,
                        color: canSelect
                            ? Colors.red.shade600
                            : const Color(0xFF2563EB)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'DEADLINE',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            formatBidDate(section.lastResponseDate),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: canSelect
                                  ? Colors.red.shade700
                                  : const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // Line 2: ASKING PRICE, RESPONDED, OWNERSHIP TYPE (and ROWS if not vehicle)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.currency_rupee_rounded,
                    label: 'ASKING PRICE',
                    value: section.askingPrice != null
                        ? '₹${NumberFormat('#,##,###').format(section.askingPrice)}'
                        : '-',
                  ),
                ),
                Container(
                    height: 22, width: 1, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.people_outline_rounded,
                    label: 'RESPONDED',
                    value: '$respondedCount of $totalCount',
                    customWidget: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: respondedCount > 0
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$respondedCount of $totalCount',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: respondedCount > 0
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                    height: 22, width: 1, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: buildBidMetricItem(
                    icon: Icons.category_outlined,
                    label: 'OWNERSHIP',
                    value: section.ownershipType ?? '—',
                  ),
                ),
                if (section.type != 'VEHICLE') ...[
                  Container(
                      height: 22, width: 1, color: const Color(0xFFE2E8F0)),
                  Expanded(
                    child: buildBidMetricItem(
                      icon: Icons.format_list_bulleted_rounded,
                      label: 'ROWS',
                      value: '${section.details.length}',
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (section.lastResponseDate != null &&
              section.lastResponseDate!.isNotEmpty &&
              !section.isConfirmed) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color:
                    canSelect ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: canSelect
                      ? const Color(0xFFA7F3D0)
                      : const Color(0xFFBFDBFE),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    canSelect
                        ? Icons.check_circle_rounded
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: canSelect
                        ? const Color(0xFF047857)
                        : const Color(0xFF1D4ED8),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      canSelect
                          ? 'Response deadline has passed. You can now select and confirm a vendor.'
                          : 'Vendor selection opens after deadline: ${formatBidDate(section.lastResponseDate)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: canSelect
                            ? const Color(0xFF065F46)
                            : const Color(0xFF1E40AF),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
