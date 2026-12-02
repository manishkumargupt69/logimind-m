import 'package:flutter/material.dart';
import '../../../../../core/widgets/sheets/serial_numbers_sheet.dart';

/// Opens the standardized [SerialNumbersSheet] to view package serial numbers.
void showSerialsDialog(
  BuildContext context,
  List<String> serials,
  String itemName, {
  String title = 'Serial Numbers',
}) {
  SerialNumbersSheet.show(
    context: context,
    requiredCount: serials.length,
    existingSerials: serials,
    title: title,
    labelName: itemName,
    ghuName: itemName,
    allowManual: false,
    allowSingle: false,
    allowRange: false,
    allowScan: false,
    allowRandom: false,
    allowGenerate: false,
    allowPrint: false
  );
}
