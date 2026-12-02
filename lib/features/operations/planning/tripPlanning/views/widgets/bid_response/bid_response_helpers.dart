import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

DateTime? parseBidDateTime(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    return DateTime.parse(raw);
  } catch (_) {
    final formats = [
      'yyyy-MM-dd HH:mm:ss',
      'yyyy-MM-ddTHH:mm:ss',
      'dd-MM-yyyy HH:mm:ss',
      'dd-MMM-yyyy hh:mm a',
      'dd-MMM-yyyy HH:mm',
      'yyyy-MM-dd',
      'dd/MM/yyyy HH:mm:ss',
      'dd/MM/yyyy hh:mm a',
    ];
    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parse(raw);
      } catch (_) {}
    }
    return null;
  }
}

bool isBidDeadlinePassed(String? deadlineStr) {
  if (deadlineStr == null || deadlineStr.trim().isEmpty) return true;
  final dt = parseBidDateTime(deadlineStr);
  if (dt == null) return true;
  return DateTime.now().isAfter(dt);
}

String formatBidDate(String? raw) {
  if (raw == null || raw.isEmpty) return '-';
  final dt = parseBidDateTime(raw);
  if (dt != null) {
    return DateFormat('dd-MMM-yyyy, hh:mm a').format(dt);
  }
  return raw;
}

Widget buildBidStatusBadge(String status) {
  Color bg;
  Color fg;
  final lower = status.toLowerCase();
  if (lower.contains('created') || lower.contains('pending')) {
    bg = const Color(0xFFFEF3C7);
    fg = const Color(0xFFB45309);
  } else if (lower.contains('quotation') ||
      lower.contains('received') ||
      lower.contains('bidding')) {
    bg = const Color(0xFFEFF6FF);
    fg = const Color(0xFF1D4ED8);
  } else if (lower.contains('planned') ||
      lower.contains('confirmed') ||
      lower.contains('allocated')) {
    bg = const Color(0xFFECFDF5);
    fg = const Color(0xFF047857);
  } else if (lower.contains('cancel')) {
    bg = const Color(0xFFFEE2E2);
    fg = const Color(0xFFB91C1C);
  } else {
    bg = const Color(0xFFF1F5F9);
    fg = const Color(0xFF475569);
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: fg,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget buildBidMetricItem({
  required IconData icon,
  required String label,
  required String value,
  Widget? customWidget,
  bool center = true,
}) {
  return Column(
    crossAxisAlignment:
        center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment:
            center ? MainAxisAlignment.center : MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.5, color: const Color(0xFF64748B)),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      const SizedBox(height: 3),
      customWidget ??
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
    ],
  );
}

Widget buildBidInfoPair(
  String label,
  String value, {
  bool rightAlign = false,
}) {
  return Column(
    crossAxisAlignment:
        rightAlign ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Color(0xFF64748B),
          letterSpacing: 0.4,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        textAlign: rightAlign ? TextAlign.end : TextAlign.start,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
        ),
      ),
    ],
  );
}
