import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/consolidation_controller.dart';
import '../../models/consolidation_model.dart';

class ConsolidationGhuCard extends StatelessWidget {
  final ConsolidationGhuDetail detail;
  final ConsolidationController controller;

  const ConsolidationGhuCard({
    super.key,
    required this.detail,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cnText = (detail.parentGcNumber != null && detail.parentGcNumber!.isNotEmpty)
        ? 'CN: ${detail.parentGcNumber}'
        : 'CN: N/A';

    final weightVal = detail.totalWeight ?? detail.weight ?? 0;
    final volumeVal = detail.totalVolume ?? 0;
    final qtyVal = detail.quantity ?? 0;

    final nextLoc = (detail.parentNextLocationName != null && detail.parentNextLocationName!.isNotEmpty)
        ? detail.parentNextLocationName!
        : (detail.ghuDescription ?? '');

    return Obx(() {
      final isScanned = detail.scan;
      final isSelected = controller.selectedGhuIds.contains(detail.id);
      final isHighlighted = isScanned || isSelected;

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GestureDetector(
          onTap: isScanned ? null : () => controller.toggleGhuSelection(detail),
          child: Container(
            decoration: BoxDecoration(
              color: isHighlighted
                  ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFF5F8FF))
                  : (isDark ? theme.cardColor : Colors.white),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isHighlighted
                    ? theme.primaryColor
                    : (isDark ? theme.dividerColor.withValues(alpha: 0.3) : Colors.grey.shade200),
                width: isHighlighted ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 4,
                  offset: Offset.zero,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 10.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1) Top Line: CN Number (Left) & GHU Code + Checkmark / Undo (Right)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      cnText,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: theme.primaryColor,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'GHU: ${detail.displayPackageNumber}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        if (isSelected && !isScanned) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.check_circle,
                            color: theme.primaryColor,
                            size: 16,
                          ),
                        ],
                        if (isScanned) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF10B981),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => controller.undoScanGhu(detail),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFFFCC80), width: 0.8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.undo_rounded, size: 11, color: Color(0xFFE65100)),
                                  const SizedBox(width: 3),
                                  Text(
                                    'undo'.tr,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFE65100),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 2) Second Line: GHU Name -> Destination / Description
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.widgets_outlined,
                            size: 13,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              detail.ghuName,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (nextLoc.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '→',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: Text(
                          nextLoc,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),

                Divider(
                  height: 1,
                  thickness: 0.5,
                  color: isDark ? theme.dividerColor.withValues(alpha: 0.2) : const Color(0xFFEEEEEE),
                ),
                const SizedBox(height: 6),

                // 3) Bottom Line: Metrics (Left) & Badges (Right)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildCompactMetric(
                          Icons.scale_outlined,
                          '$weightVal kg',
                          isDark: isDark,
                        ),
                        const SizedBox(width: 12),
                        _buildCompactMetric(
                          Icons.view_in_ar_outlined,
                          '$volumeVal CFT',
                          isDark: isDark,
                        ),
                      ],
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildBadge(
                              'QTY: $qtyVal',
                              const Color(0xFFEEF2FF),
                              const Color(0xFF3730A3),
                            ),
                            if (detail.parentNextLocationCode != null &&
                                detail.parentNextLocationCode!.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              _buildBadge(
                                detail.parentNextLocationCode!,
                                const Color(0xFFFFF3E0),
                                const Color(0xFFE65100),
                              ),
                            ],
                            if (detail.parentStatus != null &&
                                detail.parentStatus!.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              _buildBadge(
                                detail.parentStatus!.toUpperCase(),
                                const Color(0xFFE0F2F1),
                                const Color(0xFF00695C),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCompactMetric(IconData icon, String text, {required bool isDark}) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade500),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
