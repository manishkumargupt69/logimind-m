import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';

class TripExecutionEventDialog extends StatefulWidget {
  final TripRouteSegmentItem segment;
  final String eventType; // 'ARRIVE' or 'DEPARTURE'
  final TripExecutionDetailController? controller;

  const TripExecutionEventDialog({
    super.key,
    required this.segment,
    required this.eventType,
    this.controller,
  });

  @override
  State<TripExecutionEventDialog> createState() => _TripExecutionEventDialogState();
}

class _TripExecutionEventDialogState extends State<TripExecutionEventDialog> {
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

  bool get isArrive => widget.eventType == 'ARRIVE';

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

  Future<void> _handleSave() async {
    final ok = await _controller.submitEvent(
      routeSegmentId: widget.segment.id,
      eventType: widget.eventType,
      eventDateTime: _selectedDate,
      remarks: _remarkController.text,
    );
    if (ok && mounted) {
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
    final dialogTitle = isArrive ? 'Arrival' : 'Departure';
    final buttonColor = isArrive ? const Color(0xFF10B981) : const Color(0xFF0284C7);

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
            Container(
              color: isArrive ? const Color(0xFF059669) : theme.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        isArrive ? Icons.location_on_rounded : Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dialogTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else if (Navigator.of(context, rootNavigator: true).canPop()) {
                        Navigator.of(context, rootNavigator: true).pop();
                      } else {
                        Get.back();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location Info Chip / Text
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Get.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 18, color: Color(0xFF64748B)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.segment.displaySequenceAndLocation,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Date & Time Picker
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(8),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Start Date *',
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
                    label: 'Remarks',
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
                          } else if (Navigator.of(context, rootNavigator: true).canPop()) {
                            Navigator.of(context, rootNavigator: true).pop();
                          } else {
                            Get.back();
                          }
                        },
                        icon: const Icon(Icons.close_rounded, size: 16),
                        label: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ),

                      const SizedBox(width: 12),

                      // Save Button
                      Obx(() => ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            onPressed: _controller.isSavingEvent.value ? null : _handleSave,
                            icon: _controller.isSavingEvent.value
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.check_rounded, size: 16),
                            label: Text(
                              _controller.isSavingEvent.value ? 'Saving...' : 'Save',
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
