import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/tripPlanningController.dart';
import '../../models/tripPlanningModels.dart';

class StartTripDialog extends StatefulWidget {
  final TripPlanningRecord trip;
  const StartTripDialog({super.key, required this.trip});

  @override
  State<StartTripDialog> createState() => _StartTripDialogState();
}

class _StartTripDialogState extends State<StartTripDialog> {
  final _controller = Get.find<TripPlanningController>();
  final _remarkController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final picked = await _pickActionDateTime(
      context: context,
      initialDate: _selectedDate,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return _TripActionDialogShell(
      title: 'Start Trip',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Start Date
          InkWell(
            onTap: _pickDateTime,
            child: IgnorePointer(
              child: CustomTextField(
                label: 'Start Date *',
                hintText: 'Select Start Date',
                readOnly: true,
                controller: TextEditingController(
                  text: DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate),
                ),
                suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Remark
          CustomTextField(
            label: 'Remark',
            hintText: 'Enter remark (optional)',
            controller: _remarkController,
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.close, size: 16),
          label: const Text('No'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey.shade700,
            side: BorderSide(color: Colors.grey.shade300),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Obx(() => FilledButton.icon(
              onPressed: _controller.isLoading.value
                  ? null
                  : () async {
                      final success = await _controller.startTrip(
                        widget.trip.id,
                        _selectedDate,
                        _remarkController.text,
                      );
                      if (success) {
                        Get.back();
                        _controller.refreshList();
                      }
                    },
              icon: _controller.isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, size: 16),
              label: const Text('Yes'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            )),
      ],
    );
  }
}

class EndTripDialog extends StatefulWidget {
  final TripPlanningRecord trip;
  const EndTripDialog({super.key, required this.trip});

  @override
  State<EndTripDialog> createState() => _EndTripDialogState();
}

class _EndTripDialogState extends State<EndTripDialog> {
  final _controller = Get.find<TripPlanningController>();
  final _remarkController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final picked = await _pickActionDateTime(
      context: context,
      initialDate: _selectedDate,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return _TripActionDialogShell(
      title: 'End Trip',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // End Date
          InkWell(
            onTap: _pickDateTime,
            child: IgnorePointer(
              child: CustomTextField(
                label: 'End Date *',
                hintText: 'Select End Date',
                readOnly: true,
                controller: TextEditingController(
                  text: DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate),
                ),
                suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Remark
          CustomTextField(
            label: 'Remark',
            hintText: 'Enter remark (optional)',
            controller: _remarkController,
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.close, size: 16),
          label: const Text('No'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey.shade700,
            side: BorderSide(color: Colors.grey.shade300),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Obx(() => FilledButton.icon(
              onPressed: _controller.isLoading.value
                  ? null
                  : () async {
                      final success = await _controller.endTrip(
                        widget.trip.id,
                        _selectedDate,
                        _remarkController.text,
                      );
                      if (success) {
                        Get.back();
                        _controller.refreshList();
                      }
                    },
              icon: _controller.isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, size: 16),
              label: const Text('Yes'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            )),
      ],
    );
  }
}

class CancelTripDialog extends StatefulWidget {
  final TripPlanningRecord trip;
  const CancelTripDialog({super.key, required this.trip});

  @override
  State<CancelTripDialog> createState() => _CancelTripDialogState();
}

class _CancelTripDialogState extends State<CancelTripDialog> {
  final _controller = Get.find<TripPlanningController>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return _TripActionDialogShell(
      title: 'Cancel Trip',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Reason
          CustomTextField(
            label: 'Reason *',
            hintText: 'Enter reason for cancellation',
            controller: _reasonController,
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.close, size: 16),
          label: const Text('No'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey.shade700,
            side: BorderSide(color: Colors.grey.shade300),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Obx(() => FilledButton.icon(
              onPressed: _controller.isLoading.value
                  ? null
                  : () async {
                      final reason = _reasonController.text.trim();
                      if (reason.isEmpty) {
                        Get.snackbar(
                          "Error",
                          "Reason is required",
                          backgroundColor: Colors.redAccent,
                          colorText: Colors.white,
                        );
                        return;
                      }
                      final success = await _controller.cancelTrip(
                        widget.trip.id,
                        reason,
                      );
                      if (success) {
                        Get.back();
                        _controller.refreshList();
                      }
                    },
              icon: _controller.isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, size: 16),
              label: const Text('Yes'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            )),
      ],
    );
  }
}

class ReleaseTripDialog extends StatelessWidget {
  final TripPlanningRecord trip;
  const ReleaseTripDialog({super.key, required this.trip});

  static Future<void> show(BuildContext context, TripPlanningRecord trip) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ReleaseTripDialog(trip: trip),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TripPlanningController>();
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: Colors.white,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Title & Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Release Confirmation',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Warning Icon + Question text
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 28,
                  color: Color(0xFF334155),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Are you sure you want to Release?',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons (No & Yes)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                    elevation: 0,
                  ),
                  child: const Text(
                    'No',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : () async {
                              Navigator.of(context).pop();
                              final success = await controller.releaseTrip(trip.id);
                              if (success) {
                                controller.refreshList();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                        elevation: 0,
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Yes',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Common date-time picker helper for trip action dialogs.
Future<DateTime?> _pickActionDateTime({
  required BuildContext context,
  required DateTime initialDate,
}) async {
  final date = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime.now().subtract(const Duration(days: 30)),
    lastDate: DateTime.now().add(const Duration(days: 30)),
  );
  if (date != null && context.mounted) {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time != null) {
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    }
  }
  return null;
}

/// Reusable dialog shell providing consistent card shape, header, and action footer.
class _TripActionDialogShell extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget> actions;

  const _TripActionDialogShell({
    required this.title,
    required this.body,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              color: theme.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: body,
              ),
            ),

            const Divider(height: 1),

            // Footer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


