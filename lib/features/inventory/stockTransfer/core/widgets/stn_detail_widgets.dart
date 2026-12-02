import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';

/// Centralized STN date formatter for cards/list views (e.g. '15-Oct-2026').
String formatStnDateShort(String? raw, {String fallback = '-'}) {
  final v = (raw ?? '').trim();
  if (v.isEmpty || v == 'null') return fallback;
  final parsed = FormattingUtils.parseDateTime(v);
  if (parsed == null) return v;
  return DateFormat('dd-MMM-yyyy').format(parsed.toLocal());
}

/// Centralized STN date formatter for detail views & sheets (e.g. '15/10/2026 14:30').
String formatStnDateTime(String? raw, {String fallback = '—'}) {
  final v = (raw ?? '').trim();
  if (v.isEmpty || v == 'null') return fallback;
  final parsed = FormattingUtils.parseDateTime(v);
  if (parsed == null) return v;
  return DateFormat('dd/MM/yyyy HH:mm').format(parsed.toLocal());
}

class StnDetailSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const StnDetailSectionCard({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      header: CommonCardHeader(
        title: title,
        titleFontSize: 12.5,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class StnDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isLast;

  const StnDetailRow(
    this.label,
    this.value,
    this.icon, {
    super.key,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: theme.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Centralized "FROM ➔ TO" Location Card Box Widget for STN list view cards.
class StnFromToRouteBox extends StatelessWidget {
  final String fromLocation;
  final String fromStore;
  final String toLocation;
  final String toStore;

  const StnFromToRouteBox({
    super.key,
    required this.fromLocation,
    required this.fromStore,
    required this.toLocation,
    required this.toStore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FROM',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 8.5,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                fromLocation.isEmpty ? '-' : fromLocation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              if (fromStore.isNotEmpty)
                Text(
                  fromStore,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: scheme.primary,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'TO',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 8.5,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                toLocation.isEmpty ? '-' : toLocation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              if (toStore.isNotEmpty)
                Text(
                  toStore,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

