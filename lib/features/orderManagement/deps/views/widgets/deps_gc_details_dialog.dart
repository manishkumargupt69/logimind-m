import 'package:flutter/material.dart';
import '../../../../../core/widgets/dialogs/common_form_dialog.dart';

void showGcDetailsDialog(BuildContext context, Map<String, dynamic> gc) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  final gcNumber = gc['gcNumber']?.toString() ?? '—';
  final gcDate = gc['gcDate']?.toString() ?? '—';

  final customerStr = () {
    if (gc['customerName'] != null) {
      final code = gc['customerCode']?.toString() ?? '';
      return code.isNotEmpty ? '${gc['customerName']} ($code)' : '${gc['customerName']}';
    }
    if (gc['customer'] is Map) {
      final c = gc['customer'] as Map;
      final name = c['name'] ?? c['nameCode'] ?? '—';
      final code = c['code']?.toString() ?? '';
      return code.isNotEmpty ? '$name ($code)' : '$name';
    }
    return '—';
  }();

  final consignorStr = () {
    if (gc['consignorName'] != null) return gc['consignorName'].toString();
    if (gc['consignor'] is Map) {
      final c = gc['consignor'] as Map;
      return (c['nameCode'] ?? c['name'] ?? '—').toString();
    }
    return '—';
  }();

  final consigneeStr = () {
    if (gc['consigneeName'] != null) return gc['consigneeName'].toString();
    if (gc['consignee'] is Map) {
      final c = gc['consignee'] as Map;
      return (c['nameCode'] ?? c['name'] ?? '—').toString();
    }
    return '—';
  }();

  final totalPkgs = gc['totalPackages'] ?? 0;
  final totalWt = gc['totalWeight'] ?? gc['loadWeight'] ?? 0;
  final wtUom = gc['loadWeightUom'] ?? gc['weightUom'] ?? '';
  final totalWeightStr = wtUom.toString().isNotEmpty ? '$totalWt $wtUom' : '$totalWt';

  showCommonFormDialog(
    context: context,
    title: 'Consignment Details',
    headerColor: theme.primaryColor,
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    showSaveButton: false,
    showSaveAndCloseButton: false,
    content: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Key Info Header Chips (GC Number & Date)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.receipt_long, size: 20, color: theme.primaryColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CN NUMBER',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              gcNumber,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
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
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_month, size: 20, color: theme.primaryColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CN DATE',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              gcDate,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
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
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2. Party Information Card
          Text(
            'PARTY DETAILS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                _buildPartyRow(
                  context: context,
                  icon: Icons.business,
                  label: 'CUSTOMER',
                  value: customerStr,
                ),
                Divider(height: 18, color: Colors.grey.shade300),
                _buildPartyRow(
                  context: context,
                  icon: Icons.unarchive_outlined,
                  label: 'CONSIGNOR (PICKUP)',
                  value: consignorStr,
                ),
                Divider(height: 18, color: Colors.grey.shade300),
                _buildPartyRow(
                  context: context,
                  icon: Icons.archive_outlined,
                  label: 'CONSIGNEE (DELIVERY)',
                  value: consigneeStr,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. Package & Weight Summary Stat Cards
          Text(
            'CARGO METRICS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor.withValues(alpha: 0.12),
                  theme.primaryColor.withValues(alpha: 0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.primaryColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 20,
                          color: theme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL PACKAGES',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$totalPkgs',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: theme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 32,
                  width: 1,
                  color: theme.primaryColor.withValues(alpha: 0.25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.scale_outlined,
                          size: 20,
                          color: theme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL WEIGHT',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              totalWeightStr,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: theme.primaryColor,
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
          ),
        ],
      ),
    ),
  );
}

Widget _buildPartyRow({
  required BuildContext context,
  required IconData icon,
  required String label,
  required String value,
}) {
  final theme = Theme.of(context);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: theme.primaryColor),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
