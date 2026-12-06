import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/bid_summary_model.dart';
import 'bid_response_helpers.dart';

class BidSupplierCard extends StatelessWidget {
  final String type;
  final BidSummaryDetail detail;
  final BidSummarySupplier supplier;
  final bool isSelected;
  final bool canSelect;
  final bool isRowConfirmed;
  final VoidCallback onSelect;
  final VoidCallback onLockedTap;

  const BidSupplierCard({
    super.key,
    required this.type,
    required this.detail,
    required this.supplier,
    required this.isSelected,
    required this.canSelect,
    this.isRowConfirmed = false,
    required this.onSelect,
    required this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final resp = supplier.response;
    final isVehicle = type == 'VEHICLE';

    final isConfirmedSupplier = (detail.selectedBidSupplierId != null &&
            detail.selectedBidSupplierId == supplier.bidSupplierId) ||
        (isSelected && isRowConfirmed);

    // Calculate Vs Asking %
    String? vsAskingText;
    bool isAskingHigher = false;
    if (detail.askingPrice != null &&
        resp?.price != null &&
        detail.askingPrice! > 0) {
      final diff = resp!.price! - detail.askingPrice!;
      final pct = (diff.abs() / detail.askingPrice! * 100).toStringAsFixed(1);
      if (diff > 0) {
        vsAskingText = '↑ $pct%';
        isAskingHigher = true;
      } else if (diff < 0) {
        vsAskingText = '↓ $pct%';
        isAskingHigher = false;
      } else {
        vsAskingText = '0.0%';
      }
    }

    final cardContent = Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isConfirmedSupplier
            ? const Color(0xFFF0FDF4)
            : (isSelected
                ? theme.primaryColor.withValues(alpha: 0.06)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isConfirmedSupplier
              ? const Color(0xFF16A34A)
              : (isSelected
                  ? theme.primaryColor
                  : (resp != null
                      ? theme.primaryColor.withValues(alpha: 0.35)
                      : theme.dividerColor.withValues(alpha: 0.4))),
          width: (isSelected || isConfirmedSupplier) ? 1.5 : 1.0,
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Selection + Ranking + Score + Price + Vs Asking
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: canSelect ? onSelect : onLockedTap,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    canSelect
                        ? (isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked)
                        : (isConfirmedSupplier
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked),
                    size: 20,
                    color: canSelect
                        ? (isSelected
                            ? theme.primaryColor
                            : Colors.grey.shade400)
                        : (isConfirmedSupplier
                            ? const Color(0xFF16A34A)
                            : Colors.grey.shade300),
                  ),
                ),
              ),

              // Confirmed badge if supplier is confirmed
              if (isConfirmedSupplier) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 11, color: Color(0xFF16A34A)),
                      const SizedBox(width: 3),
                      Text(
                        isVehicle ? 'Confirmed' : 'Selected',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
              ],

              // Ranking Badge (L1, L2, etc.)
              if (resp?.ranking != null &&
                  resp!.ranking!.trim().isNotEmpty) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: resp.ranking!.toUpperCase() == 'L1'
                        ? const Color(0xFF16A34A)
                        : theme.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    resp.ranking!.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],

              // Score Ranking Badge (#1, #2, etc.)
              if (resp?.scoreRanking != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#${resp!.scoreRanking}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],

              // Supplier Name
              Expanded(
                child: Text(
                  supplier.vendorName ?? supplier.bidSupplierName ?? 'Vendor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),

              // Quoted Price & vs Asking Badge
              if (resp?.price != null) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${NumberFormat('#,##,###').format(resp!.price)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: isConfirmedSupplier
                            ? const Color(0xFF16A34A)
                            : theme.primaryColor,
                      ),
                    ),
                    if (vsAskingText != null)
                      Text(
                        vsAskingText,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: isAskingHigher
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                        ),
                      ),
                  ],
                ),
              ] else ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'No Price',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),
              ],
            ],
          ),

          // Secondary Row: Contact person + Response date
          const SizedBox(height: 6),
          Row(
            children: [
              if (supplier.contactPersonName != null &&
                  supplier.contactPersonName!.isNotEmpty) ...[
                Icon(Icons.person_outline,
                    size: 12, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  supplier.contactPersonName!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (resp?.responseDate != null) ...[
                Icon(Icons.access_time, size: 12, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  formatBidDate(resp!.responseDate),
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),

          // Vehicle specific details: Vehicle Number & Driver Info
          if (isVehicle &&
              supplier.vehicleInfo != null &&
              ((supplier.vehicleInfo!.vehicleNumber != null &&
                      supplier.vehicleInfo!.vehicleNumber!.isNotEmpty) ||
                  (supplier.vehicleInfo!.driverName != null &&
                      supplier.vehicleInfo!.driverName!.isNotEmpty))) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  if (supplier.vehicleInfo!.vehicleNumber != null &&
                      supplier.vehicleInfo!.vehicleNumber!.isNotEmpty) ...[
                    const Icon(Icons.directions_car_outlined,
                        size: 14, color: Color(0xFF1E293B)),
                    const SizedBox(width: 4),
                    Text(
                      supplier.vehicleInfo!.vehicleNumber!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (supplier.vehicleInfo!.driverName != null &&
                      supplier.vehicleInfo!.driverName!.isNotEmpty) ...[
                    const Icon(Icons.person_outline,
                        size: 14, color: Color(0xFF1E293B)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${supplier.vehicleInfo!.driverName}${supplier.vehicleInfo!.driverContact != null && supplier.vehicleInfo!.driverContact!.isNotEmpty ? ' (${supplier.vehicleInfo!.driverContact})' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Handler info rows
          if (type == 'HANDLER' && supplier.handlerInfo.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: supplier.handlerInfo.map((h) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_outline,
                          size: 12, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Text(
                        '${h.employeeName ?? 'Handler'}${h.employeeContact != null && h.employeeContact!.isNotEmpty ? ' (${h.employeeContact})' : ''}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],

          // Equipment info rows
          if (type == 'EQUIPMENT' && supplier.equipmentInfo.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: supplier.equipmentInfo.map((eq) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.build_outlined,
                          size: 12, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Text(
                        '${eq.equipmentSrNo ?? eq.vehicleNumber ?? 'Eq'}${eq.operatorName != null && eq.operatorName!.isNotEmpty ? ' - ${eq.operatorName}' : ''}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],

          // Remarks if any
          if (resp?.remarks != null &&
              resp!.remarks!.trim().isNotEmpty &&
              resp.remarks != '-') ...[
            const SizedBox(height: 6),
            Text(
              'Remarks: ${resp.remarks!.trim()}',
              style: TextStyle(
                fontSize: 10,
                fontStyle: FontStyle.italic,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ],
      ),
    );

    if (isRowConfirmed && !isConfirmedSupplier) {
      return Opacity(
        opacity: 0.55,
        child: cardContent,
      );
    }

    return cardContent;
  }
}