import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';

class TripSkipLoadingDialog extends StatefulWidget {
  final TripRouteSegmentItem segment;
  final TripExecutionDetailController? controller;

  const TripSkipLoadingDialog({
    super.key,
    required this.segment,
    this.controller,
  });

  @override
  State<TripSkipLoadingDialog> createState() => _TripSkipLoadingDialogState();
}

class _TripSkipLoadingDialogState extends State<TripSkipLoadingDialog> {
  TripExecutionDetailController get _controller {
    if (widget.controller != null) return widget.controller!;
    final tag = widget.segment.tripId.isNotEmpty ? widget.segment.tripId : null;
    if (tag != null && Get.isRegistered<TripExecutionDetailController>(tag: tag)) {
      return Get.find<TripExecutionDetailController>(tag: tag);
    }
    return Get.find<TripExecutionDetailController>();
  }

  final _remarkController = TextEditingController();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: now.subtract(const Duration(days: 90)),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (date != null) {
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (time != null) {
        setState(() {
          _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  Future<void> _handleSubmit() async {
    final remarks = _remarkController.text.trim();
    if (remarks.isEmpty) {
      SnackbarHelper.showWarning('Please enter remarks.', title: 'Validation Error');
      return;
    }

    final success = await _controller.submitSkipLoading(
      segment: widget.segment,
      eventDateTime: _selectedDate,
      remarks: remarks,
    );

    if (success && mounted) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      } else if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop(true);
      } else {
        Get.back(closeOverlays: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Skip',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Get.isDarkMode ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        Get.back();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date & Time Picker
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(8),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date *',
                        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        suffixIcon: const Icon(Icons.calendar_month_outlined, size: 20, color: Color(0xFF0F172A)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      child: Text(
                        DateFormat('dd-MMM-yyyy hh:mm a').format(_selectedDate),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Remarks Field
                  CustomTextField(
                    controller: _remarkController,
                    label: 'Remarks *',
                    hintText: 'Enter Remarks',
                    maxLines: 2,
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Cancel Button
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Get.back();
                          }
                        },
                        icon: const Icon(Icons.close_rounded, size: 16),
                        label: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ),

                      const SizedBox(width: 12),

                      // Skip Button
                      Obx(() => ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            onPressed: _controller.isSubmittingSkipLoading.value ? null : _handleSubmit,
                            icon: _controller.isSubmittingSkipLoading.value
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.check_rounded, size: 16),
                            label: Text(
                              _controller.isSubmittingSkipLoading.value ? 'Skipping...' : 'Skip',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          )),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
