import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/uom/uom_service.dart';

class HubMetricsBottomBar extends StatelessWidget {
  final int count;
  final num? weightKg;
  final num? weightTon;
  final num? volumeCft;
  final Widget? actionBar;

  const HubMetricsBottomBar({
    super.key,
    required this.count,
    this.weightKg,
    this.weightTon,
    this.volumeCft,
    this.actionBar,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? theme.dividerColor.withValues(alpha: 0.2) : Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF2F6FC),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? theme.dividerColor.withValues(alpha: 0.2) : const Color(0xFFE2E8F0),
                  width: 0.5,
                ),
              ),
            ),
            child: Obx(() {
              final uom = UomService.maybeTo;
              final effectiveKg = weightKg ?? ((weightTon != null) ? weightTon! * 1000 : 0);
              final effectiveVolCft = volumeCft ?? 0;

              final String formattedWeight;
              if (uom != null) {
                formattedWeight = uom.formatWeight(effectiveKg, fromUom: 'KG');
              } else {
                final tonVal = weightTon ?? (effectiveKg / 1000);
                formattedWeight = '${NumberFormat('#,##0.00').format(tonVal)} TON';
              }

              final String formattedVolume;
              if (uom != null) {
                formattedVolume = uom.formatVolume(effectiveVolCft, fromUom: 'CFT');
              } else {
                formattedVolume = '${NumberFormat('#,##0.00').format(effectiveVolCft)} CFT';
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryInfo(
                    context,
                    'Count: $count',
                    icon: Icons.tag_rounded,
                  ),
                  _buildSummaryInfo(
                    context,
                    'Wt: $formattedWeight',
                    icon: Icons.scale_outlined,
                  ),
                  _buildSummaryInfo(
                    context,
                    'Vol: $formattedVolume',
                    icon: Icons.view_in_ar_outlined,
                  ),
                ],
              );
            }),
          ),
          if (actionBar != null) actionBar!,
        ],
      ),
    );
  }

  Widget _buildSummaryInfo(
    BuildContext context,
    String value, {
    IconData? icon,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: 13,
            color: theme.primaryColor,
          ),
          const SizedBox(width: 4),
        ],
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: theme.primaryColor,
          ),
        ),
      ],
    );
  }
}
