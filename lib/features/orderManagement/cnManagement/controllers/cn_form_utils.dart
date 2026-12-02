// Pure utility functions shared across CN form mixins.
// Free functions (no `this`) so they can be imported by any mixin file.

num numOrZero(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v;
  final s = v.toString().replaceAll(',', '').trim();
  if (s.isEmpty) return 0;
  return num.tryParse(s) ?? 0;
}

num? parseNum(String? text) {
  final v = text?.replaceAll(',', '').trim() ?? '';
  if (v.isEmpty) return null;
  return num.tryParse(v);
}

DateTime? parseServerDateTime(dynamic v) {
  final raw = v?.toString().trim();
  if (raw == null || raw.isEmpty) return null;
  final normalised =
      raw.contains(' ') && !raw.contains('T') ? raw.replaceFirst(' ', 'T') : raw;
  try {
    return DateTime.parse(normalised);
  } catch (_) {
    final parts = raw.split(' ');
    if (parts.isEmpty) return null;
    final dateParts = parts.first.split('-');
    if (dateParts.length != 3) return null;
    final y = int.tryParse(dateParts[0]);
    final m = int.tryParse(dateParts[1]);
    final d = int.tryParse(dateParts[2]);
    if (y == null || m == null || d == null) return null;
    if (parts.length < 2) return DateTime(y, m, d);
    final timeParts = parts[1].split(':');
    final hh = timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 0 : 0;
    final mm = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;
    final ss = timeParts.length > 2 ? int.tryParse(timeParts[2]) ?? 0 : 0;
    return DateTime(y, m, d, hh, mm, ss);
  }
}

DateTime? cnDateOnly(DateTime? v) {
  if (v == null) return null;
  return DateTime(v.year, v.month, v.day);
}

String normaliseJobType(String? raw) {
  final v = raw?.trim().toUpperCase() ?? '';
  if (v == 'TRANSPORT') return 'TRANSPORT';
  if (v == 'NON_TRANSPORT' || v == 'NON TRANSPORT') return 'NON_TRANSPORT';
  return 'NON_TRANSPORT';
}

String dateOnlyUtcIso(DateTime localDate) {
  final d = DateTime(localDate.year, localDate.month, localDate.day);
  return d.toUtc().toIso8601String();
}

String dateTimeUtcIso(DateTime localDateTime) {
  return localDateTime.toUtc().toIso8601String();
}
