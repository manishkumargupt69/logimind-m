import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/formatting_utils.dart';

Color getTextColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF1E293B);

Color getSecondaryTextColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

Color getCardBorderColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);

Widget buildSectionWrapper(
  BuildContext context,
  String title,
  IconData icon,
  List<Widget> children, {
  bool initiallyExpanded = false,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final primaryColor = theme.primaryColor;

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: isDark ? theme.cardColor : Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: isDark ? const Color(0xFF334155) : Colors.black.withValues(alpha: 0.08),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        visualDensity: VisualDensity.compact,
        leading: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 18, color: primaryColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: getTextColor(context),
          ),
        ),
        children: children,
      ),
    ),
  );
}

Widget buildCardWrapper({
  required BuildContext context,
  required String title,
  required String date,
  required IconData icon,
  required List<Widget> children,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final primaryColor = theme.primaryColor;

  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: isDark ? theme.cardColor : Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: getCardBorderColor(context)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
          child: Row(
            children: [
              Icon(icon, size: 14, color: primaryColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    color: getTextColor(context),
                  ),
                ),
              ),
              if (date.isNotEmpty)
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 9,
                    color: getSecondaryTextColor(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(children: children),
        ),
      ],
    ),
  );
}

Widget buildInfoRowGroup(List<Widget?> items) {
  final visibleItems = items.where((item) => item != null).cast<Widget>().toList();
  if (visibleItems.isEmpty) return const SizedBox.shrink();

  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: visibleItems,
    ),
  );
}

Widget? infoItem(
  BuildContext context,
  String labelKey,
  String? value, {
  Alignment alignment = Alignment.centerLeft,
}) {
  if (!FormattingUtils.hasValue(value)) return null;
  final labelText = labelKey.startsWith('cn_tracking_') || labelKey.startsWith('trip_tracking_') || labelKey.startsWith('order_visibility_')
      ? labelKey.tr
      : labelKey;
  return Expanded(
    child: buildRichInfoRow(context, "$labelText: ", value!, alignment: alignment),
  );
}

Widget buildRichInfoRow(
  BuildContext context,
  String label,
  String value, {
  bool isFullWidth = false,
  Alignment alignment = Alignment.centerLeft,
}) {
  final isRight = alignment == Alignment.centerRight;
  final isCenter = alignment == Alignment.center;

  final content = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: isRight
        ? CrossAxisAlignment.end
        : (isCenter ? CrossAxisAlignment.center : CrossAxisAlignment.start),
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: getSecondaryTextColor(context),
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(
        value,
        maxLines: isFullWidth ? 4 : 2,
        overflow: TextOverflow.ellipsis,
        textAlign: isRight ? TextAlign.right : (isCenter ? TextAlign.center : TextAlign.left),
        style: TextStyle(
          color: getTextColor(context),
          fontWeight: FontWeight.bold,
          fontSize: 11.5,
        ),
      ),
    ],
  );

  if (isFullWidth) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: content,
      ),
    );
  }

  return Align(
    alignment: alignment,
    child: content,
  );
}

/// Theme-aware shared Empty State Container for screens and dialogs
class CnTrackingEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final double iconSize;

  const CnTrackingEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.iconSize = 56,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: getSecondaryTextColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MilestoneItemData {
  final String? status;
  final String? timeStamp;
  MilestoneItemData({this.status, this.timeStamp});
}

class VisibilityMilestonesCard extends StatelessWidget {
  final String title;
  final List<MilestoneItemData> items;

  const VisibilityMilestonesCard({
    super.key,
    required this.title,
    required this.items,
  });

  int _getLatestIndex(List<MilestoneItemData> items) {
    if (items.isEmpty) return 0;
    int latestIdx = 0;
    DateTime? latestTime;
    for (int i = 0; i < items.length; i++) {
      final ts = items[i].timeStamp;
      if (ts != null) {
        final dt = DateTime.tryParse(ts)?.toLocal();
        if (dt != null) {
          if (latestTime == null || dt.isAfter(latestTime)) {
            latestTime = dt;
            latestIdx = i;
          }
        }
      }
    }
    return latestIdx;
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;
    final latestIndex = _getLatestIndex(items);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: getCardBorderColor(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded, size: 18, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: getTextColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isLast = index == items.length - 1;
              final isLatest = index == latestIndex;

              final iconColor = isLatest ? primaryColor : Colors.green;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Column(
                        children: [
                          Icon(
                            isLatest
                                ? Icons.radio_button_checked_rounded
                                : Icons.check_circle_rounded,
                            size: 18,
                            color: iconColor,
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                color: iconColor.withValues(alpha: 0.3),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.status ?? '--',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: getTextColor(context),
                              ),
                            ),
                            if (item.timeStamp != null &&
                                item.timeStamp!.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Icon(Icons.access_time_rounded,
                                      size: 12, color: getSecondaryTextColor(context)),
                                  const SizedBox(width: 4),
                                  Text(
                                    FormattingUtils.formatDateString(item.timeStamp) ?? item.timeStamp!,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: getSecondaryTextColor(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
