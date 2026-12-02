import 'package:flutter/material.dart';
import 'package:transportation/core/widgets/sheets/common_details_sheet.dart';

class CnDetailsDialog {
  static void show(
      BuildContext context, {
        required String title,
        required List<CnDetailItem> details,
        Widget? extraContent, // Kept for interface compatibility
      }) {
    showCommonDetailsSheet(
      context: context,
      title: title,
      sections: [
        DetailSection(
          title: 'Details',
          items: details
              .where((d) => d.value.trim().isNotEmpty)
              .map((d) => DetailItem(
            label: d.label,
            value: d.value,
            icon: Icons.info_outline,
          ))
              .toList(),
        ),
      ],
    );
  }
}

class CnDetailItem {
  final String label;
  final String value;

  CnDetailItem(this.label, this.value);
}