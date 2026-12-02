import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FormattingUtils {
  FormattingUtils._();

  static String s(dynamic v) => (v == null) ? '' : v.toString();

  static Map<String, dynamic>? map(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return null;
  }

  static DateTime? parseDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) {
      final t = v.trim();
      if (t.isEmpty) return null;
      if (t.contains(' ') && !t.contains('T')) {
        final parts = t.split(' ');
        if (parts.length >= 2) {
          final normalized = '${parts[0]}T${parts[1]}';
          return DateTime.tryParse(normalized) ?? DateTime.tryParse(t);
        }
      }
      return DateTime.tryParse(t);
    }
    return null;
  }

  static String formatDateTime(dynamic v) {
    final dt = parseDateTime(v);
    if (dt == null) return '';
    return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
  }

  /// Checks if a value is non-null and not an empty or placeholder string.
  static bool hasValue(dynamic value) {
    if (value == null) return false;
    final str = value.toString().trim();
    if (str.isEmpty ||
        str == '—' ||
        str == '-' ||
        str == 'null' ||
        str == '₹—' ||
        str == '₹null' ||
        str == '₹-' ||
        str == '₹') {
      return false;
    }
    return true;
  }

  /// Parses a raw date string or DateTime and formats it to 'dd-MMM-yy hh:mm a'.
  static String? formatDateString(dynamic raw) {
    if (raw == null) return null;
    final str = raw.toString().trim();
    if (str.isEmpty || str == '—' || str == '-' || str == 'null') return null;

    try {
      final parsed = DateTime.tryParse(str);
      if (parsed != null) {
        return DateFormat('dd-MMM-yy hh:mm a').format(parsed.toLocal());
      }
    } catch (_) {}

    final formats = [
      'dd-MM-yyyy HH:mm:ss',
      'dd-MM-yyyy HH:mm',
      'dd/MM/yyyy HH:mm',
      'dd-MM-yyyy',
      'dd/MM/yyyy',
      'yyyy-MM-dd HH:mm:ss',
      'yyyy-MM-dd HH:mm',
    ];

    for (final fmt in formats) {
      try {
        final parsed = DateFormat(fmt).parse(str);
        return DateFormat('dd-MMM-yy hh:mm a').format(parsed);
      } catch (_) {}
    }

    return str;
  }

  static String boolText(dynamic v) {
    if (v is bool) return v ? 'Yes' : 'No';
    if (v is String) {
      final t = v.trim().toLowerCase();
      if (t == 'true' || t == 'yes' || t == '1') return 'Yes';
      if (t == 'false' || t == 'no' || t == '0') return 'No';
    }
    if (v is num) return v == 1 ? 'Yes' : 'No';
    return '';
  }

  static String subServicesText(dynamic v) {
    if (v is! List) return '';
    final names = v
        .whereType<Map>()
        .map((e) => s(map(e['subService'])?['name']))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    return names.join(', ');
  }

  static num asNum(dynamic v) {
    if (v is num) return v;
    if (v is String) return num.tryParse(v.trim()) ?? 0;
    return 0;
  }

  static num freightCharge(dynamic chargeList) {
    if (chargeList is! List) return 0;
    return chargeList.whereType<Map>().fold<num>(
      0,
          (sum, e) => sum + asNum(e['chargeValue']),
    );
  }

  static num taxAmount(dynamic chargeList) {
    if (chargeList is! List) return 0;
    return chargeList.whereType<Map>().fold<num>(
      0,
          (sum, e) => sum + asNum(e['taxValue']),
    );
  }

  static num totalAmount(dynamic chargeList) {
    if (chargeList is! List) return 0;
    return chargeList.whereType<Map>().fold<num>(
      0,
          (sum, e) => sum + asNum(e['totalAmount']),
    );
  }

  static String money(num v) {
    if (v == 0) return '-';
    return NumberFormat.currency(symbol: '', decimalDigits: 2).format(v).trim();
  }

  static List<Widget> instructionsRows(dynamic v, Widget Function(String label, String value) buildRow) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) {
      final name = s(e['instructionName']);
      final type = s(e['instructionType']);
      final desc = s(e['description']);
      final label = name.isNotEmpty ? name : 'Instruction';
      final value = [type, desc].where((s) => s.trim().isNotEmpty).join(' • ');
      return buildRow(label, value);
    }).toList();
  }

  static List<Widget> articlesRows(dynamic v, Widget Function(String label, String value) buildRow) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) {
      final name = s(e['articleName']);
      final qty = s(e['quantity']);
      final unit = s(e['unitPrice']);
      final total = s(e['totalPrice']);
      final value = [
        if (qty.isNotEmpty) 'Qty: $qty',
        if (unit.isNotEmpty) 'Unit: $unit',
        if (total.isNotEmpty) 'Total: $total',
      ].join(' • ');
      return buildRow(name.isNotEmpty ? name : 'Article', value);
    }).toList();
  }

  static List<Widget> shipmentRows(dynamic v, Widget Function(String label, String value) buildRow) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) {
      final name = s(e['ghuName']);
      final desc = s(e['ghuDescription']);
      final qty = s(e['quantity']);
      final value = [
        if (desc.isNotEmpty) desc,
        if (qty.isNotEmpty) 'Qty: $qty',
        if (s(e['weight']).isNotEmpty) 'Wt: ${s(e['weight'])}',
        if (s(e['goodsValue']).isNotEmpty) 'Value: ${s(e['goodsValue'])}',
      ].join(' • ');
      return buildRow(name.isNotEmpty ? name : 'Shipment', value);
    }).toList();
  }

  static List<Widget> invoiceRows(dynamic v, Widget Function(String label, String value) buildRow) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) {
      final number = s(e['invoiceNumber']);
      final date = formatDateTime(e['invoiceDate']);
      final value = s(e['value']);
      final ewb = s(e['eWaybill']);
      final combined = [
        if (date.isNotEmpty) date,
        if (value.isNotEmpty) 'Value: $value',
        if (ewb.isNotEmpty) 'EWB: $ewb',
      ].join(' • ');
      return buildRow(
        number.isNotEmpty ? number : 'Invoice',
        combined,
      );
    }).toList();
  }

  static List<Widget> chargeRows(dynamic v, Widget Function(String label, String value) buildRow) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) {
      final name = s(e['chargeName']);
      final chargeValue = asNum(e['chargeValue']);
      final taxValue = asNum(e['taxValue']);
      final totalAmount = asNum(e['totalAmount']);
      final value = [
        'Charge: ${money(chargeValue)}',
        'Tax: ${money(taxValue)}',
        'Total: ${money(totalAmount)}',
      ].join(' • ');
      return buildRow(name.isNotEmpty ? name : 'Charge', value);
    }).toList();
  }

  /// Formats any numeric value or String to the specified decimal places.
  ///
  /// Examples:
  /// - `formatDecimal(0.15, decimals: 2)` -> `"0.15"`
  /// - `formatDecimal(0.1567, decimals: 2)` -> `"0.16"`
  /// - `formatDecimal("0.1500", decimals: 2)` -> `"0.15"`
  /// - `formatDecimal(1.500, decimals: 2, trimTrailingZeros: true)` -> `"1.5"`
  /// - `formatDecimal(null, fallback: "—")` -> `"—"`
  static String formatDecimal(
    dynamic value, {
    int decimals = 2,
    bool trimTrailingZeros = false,
    bool useGrouping = false,
    String fallback = '—',
  }) {
    if (value == null) return fallback;

    double? numVal;
    if (value is num) {
      numVal = value.toDouble();
    } else if (value is String) {
      final cleaned = value.replaceAll(',', '').trim();
      if (cleaned.isEmpty ||
          cleaned.toLowerCase() == 'null' ||
          cleaned == '—' ||
          cleaned == '-') {
        return fallback;
      }
      numVal = double.tryParse(cleaned);
    }

    if (numVal == null || numVal.isNaN || numVal.isInfinite) {
      return fallback;
    }

    String formatted = numVal.toStringAsFixed(decimals);

    if (trimTrailingZeros && formatted.contains('.')) {
      formatted = formatted.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    if (useGrouping) {
      final parts = formatted.split('.');
      final intPart =
          NumberFormat('#,##,###').format(int.tryParse(parts[0]) ?? 0);
      return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
    }

    return formatted;
  }

  /// Mathematically rounds a value to [decimals] places and returns a double.
  static double? roundTo(dynamic value, {int decimals = 2}) {
    if (value == null) return null;
    final numVal = value is num
        ? value.toDouble()
        : double.tryParse(value.toString().replaceAll(',', '').trim());
    if (numVal == null || numVal.isNaN || numVal.isInfinite) return null;
    final factor = math.pow(10, decimals);
    return (numVal * factor).round() / factor;
  }
}

/// Extension on [num] (e.g. [double], [int]) for easy rounding and decimal formatting.
extension AppNumberFormattingExtension on num {
  /// Formats the number to [decimals] fixed places (default: 2).
  /// Optional [trimTrailingZeros] strips redundant zeros (e.g. `1.50` -> `1.5`, `1.00` -> `1`).
  String toFixed([int decimals = 2, bool trimTrailingZeros = false]) {
    return FormattingUtils.formatDecimal(
      this,
      decimals: decimals,
      trimTrailingZeros: trimTrailingZeros,
    );
  }

  /// Mathematically rounds the number to [decimals] decimal places and returns a [double].
  double roundTo([int decimals = 2]) {
    return FormattingUtils.roundTo(this, decimals: decimals) ?? toDouble();
  }
}

/// Extension on nullable [String] for safe, easy parsing and decimal formatting.
extension AppStringNumberFormattingExtension on String? {
  /// Safely parses and formats a nullable string number to [decimals] places (default: 2).
  /// If null or invalid, returns [fallback] (default: `'—'`).
  /// Optional [trimTrailingZeros] strips redundant zeros.
  String toFixed([
    int decimals = 2,
    bool trimTrailingZeros = false,
    String fallback = '—',
  ]) {
    return FormattingUtils.formatDecimal(
      this,
      decimals: decimals,
      trimTrailingZeros: trimTrailingZeros,
      fallback: fallback,
    );
  }

  /// Safely parses and mathematically rounds to [decimals] decimal places, returning a [double?].
  double? roundTo([int decimals = 2]) {
    return FormattingUtils.roundTo(this, decimals: decimals);
  }
}