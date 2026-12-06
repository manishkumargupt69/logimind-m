import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/bid_summary_model.dart';
import 'bid_response_helpers.dart';
import 'bid_supplier_card.dart';

class BidDetailCard extends StatelessWidget {
  final String type;
  final BidSummaryDetail detail;
  final bool canSelect;
  final bool isRowConfirmed;
  final bool Function(String type, String detailKey, String bidSupplierId) isSupplierSelected;
  final void Function(String type, String detailKey, String bidSupplierId) onSelectSupplier;
  final VoidCallback onLockedTap;

  const BidDetailCard({
    super.key,
    required this.type,
    required this.detail,
    required this.canSelect,
    this.isRowConfirmed = false,
    required this.isSupplierSelected,
    required this.onSelectSupplier,
    required this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isVehicle = type == 'VEHICLE';
    final detailKey = detail.detailId ?? '';

    final title = type == 'HANDLER'
        ? '${detail.roleName ?? 'Handler'} ${detail.roleCode != null ? '(${detail.roleCode})' : ''}'
        : (type == 'EQUIPMENT'
            ? (detail.equipmentName ?? 'Equipment')
            : 'Vehicle');

    final countLabel = type == 'HANDLER' ? 'COUNT' : 'QTY';
    final countValue = type == 'HANDLER'
        ? '${detail.handlerCount ?? '-'}'
        : '${detail.quantity ?? '-'}';

    final respondedSuppliers = detail.suppliers
        .where((s) => s.response != null || s.interested)
        .toList();
    final uninterestedSuppliers = detail.suppliers
        .where((s) => s.response == null && !s.interested)
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Detail Table Header Bar (Only for Handler & Equipment sub-rows)
          if (!isVehicle)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LOCATION',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detail.location ?? '-',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (isRowConfirmed &&
                            detail.selectedVendorName != null &&
                            detail.selectedVendorName!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF9C3),
                              borderRadius: BorderRadius.circular(4),
                              border:
                                  Border.all(color: const Color(0xFFFDE047)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock,
                                    size: 10, color: Color(0xFF854D0E)),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    detail.selectedVendorName!,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF854D0E),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          countLabel,
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          countValue,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type == 'HANDLER' ? 'ROLE' : 'EQUIPMENT',
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (detail.askingPrice != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'ASKING PRICE',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '₹${NumberFormat('#,##,###').format(detail.askingPrice)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timing Row (if available)
                if (detail.timeFrom != null || detail.timeTo != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: buildBidInfoPair('FROM', formatBidDate(detail.timeFrom)),
                      ),
                      Expanded(
                        child: buildBidInfoPair(
                          'TO',
                          formatBidDate(detail.timeTo),
                          rightAlign: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                // Market Vendors Section
                if (respondedSuppliers.isNotEmpty) ...[
                  Text(
                    'MARKET VENDOR',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...respondedSuppliers.map(
                    (supplier) => BidSupplierCard(
                      type: type,
                      detail: detail,
                      supplier: supplier,
                      isSelected: isSupplierSelected(type, detailKey, supplier.bidSupplierId ?? ''),
                      canSelect: canSelect,
                      isRowConfirmed: isRowConfirmed,
                      onSelect: () => onSelectSupplier(type, detailKey, supplier.bidSupplierId ?? ''),
                      onLockedTap: onLockedTap,
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 28, horizontal: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEFF6FF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.inbox_outlined,
                              size: 26,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No Vendor Responses Yet',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Quotation responses submitted by invited vendors will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Not Interested / Unresponded Vendors Pills
                if (uninterestedSuppliers.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.person_off_outlined,
                          size: 13, color: Colors.orange.shade800),
                      const SizedBox(width: 4),
                      Text(
                        'NOT INTERESTED / NO RESPONSE (${uninterestedSuppliers.length}):',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.orange.shade900,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: uninterestedSuppliers.map((s) {
                      final name =
                          s.vendorName ?? s.bidSupplierName ?? 'Vendor';
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFFED7AA)),
                        ),
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFC2410C),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
