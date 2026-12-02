import 'package:flutter/material.dart';

Future<void> pickResourceAllocationDateTime(
  BuildContext context,
  ValueChanged<DateTime> onPicked, {
  DateTime? initialDate,
}) async {
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: initialDate ?? now,
    firstDate: now.subtract(const Duration(days: 365)),
    lastDate: now.add(const Duration(days: 365 * 5)),
  );
  if (date != null && context.mounted) {
    final time = await showTimePicker(
      context: context,
      initialTime: initialDate != null
          ? TimeOfDay(hour: initialDate.hour, minute: initialDate.minute)
          : TimeOfDay.now(),
    );
    if (time != null) {
      onPicked(DateTime(date.year, date.month, date.day, time.hour, time.minute));
    }
  }
}
