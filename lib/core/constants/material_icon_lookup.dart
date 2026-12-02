import 'package:flutter/material.dart';

class MaterialIconLookup {
  MaterialIconLookup._();

  // All keys are defined in lowercase without spaces or underscores
  static const Map<String, IconData> map = {
    // Face & Profile
    'face': Icons.face,
    'howtoreg': Icons.how_to_reg,
    'person': Icons.person,
    'personadd': Icons.person_add,
    'users': Icons.people,

    // Status & Approvals
    'pending': Icons.pending,
    'hourglass': Icons.hourglass_empty,
    'check': Icons.check_circle_outline,
    'factcheck': Icons.fact_check,

    // Transportation & Operations
    'truck': Icons.local_shipping,
    'localshipping': Icons.local_shipping,
    'car': Icons.directions_car,
    'notransport': Icons.block,
    'airportshuttle': Icons.airport_shuttle,
    'commute': Icons.commute,
    'carrental': Icons.car_rental,

    // Procurement & Invoicing
    'receipt': Icons.receipt,
    'receiptlong': Icons.receipt_long,
    'qrcodescanner': Icons.qr_code_scanner,
    'wallet': Icons.account_balance_wallet,
    'creditcard': Icons.credit_card,

    // System Utilities & Settings
    'settings': Icons.settings,
    'cog': Icons.settings,
    'bolt': Icons.flash_on,
    'key': Icons.vpn_key,
    'bell': Icons.notifications,
    'calendar': Icons.calendar_today,
    'folder': Icons.folder,
    'box': Icons.inventory_2,
    'ticket': Icons.local_activity,

    // Default Fallback
    'circle': Icons.circle_outlined,
  };

  /// Looks up an icon by name, automatically removing underscores and spaces.
  static IconData lookup(String? name) {
    if (name == null || name.isEmpty) return Icons.circle_outlined;

    // Clean the name: trim, lowercase, and strip all underscores/spaces
    final cleanName = name
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll(' ', '');

    return map[cleanName] ?? Icons.circle_outlined;
  }
}