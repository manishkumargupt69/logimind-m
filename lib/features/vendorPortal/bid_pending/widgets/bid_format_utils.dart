part of '../views/bid_pending_screen.dart';

String _formatDate(String? raw) {
  final v = (raw ?? '').replaceAll('`', '').trim();
  if (v.isEmpty) return '-';
  try {
    final parsed = DateFormat('yyyy-MM-dd HH:mm:ss').parse(v, true).toLocal();
    return DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
  } catch (_) {
    try {
      final parsed = DateTime.parse(v.replaceFirst(' ', 'T')).toLocal();
      return DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
    } catch (_) {
      return v;
    }
  }
}

String _formatShortDate(String? raw) {
  final v = (raw ?? '').replaceAll('`', '').trim();
  if (v.isEmpty) return '-';
  try {
    final parsed = DateFormat('yyyy-MM-dd HH:mm:ss').parse(v, true).toLocal();
    return DateFormat('dd-MMM-yyyy').format(parsed);
  } catch (_) {
    try {
      final parsed = DateTime.parse(v.replaceFirst(' ', 'T')).toLocal();
      return DateFormat('dd-MMM-yyyy').format(parsed);
    } catch (_) {
      return v;
    }
  }
}
