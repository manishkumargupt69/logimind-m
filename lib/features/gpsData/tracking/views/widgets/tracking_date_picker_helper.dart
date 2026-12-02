import 'package:flutter/material.dart';
import 'package:transportation/core/constants/app_colors.dart';

Widget trackingDatePickerTheme(BuildContext context, Widget? child, bool isDark) {
  return Theme(
    data: Theme.of(context).copyWith(
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: const Color(0xFF1E293B),
              onSurface: Colors.white,
            )
          : ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
    ),
    child: child!,
  );
}

Future<DateTime?> pickTrackingDateTime(
  BuildContext context,
  DateTime current,
  DateTime first,
  DateTime last,
  bool isDark,
) async {
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: current.isBefore(first) ? first : (current.isAfter(last) ? last : current),
    firstDate: first,
    lastDate: last,
    builder: (ctx, child) => trackingDatePickerTheme(ctx, child, isDark),
  );
  if (pickedDate == null) return null;
  if (!context.mounted) return null;

  final pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(current),
    builder: (ctx, child) => trackingDatePickerTheme(ctx, child, isDark),
  );

  final time = pickedTime ?? TimeOfDay.fromDateTime(current);
  return DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    time.hour,
    time.minute,
    current.second,
  );
}
