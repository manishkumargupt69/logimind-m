import 'package:flutter/material.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import 'trip_event_dialog.dart';

/// Backward-compatible delegate pointing to the unified [TripEventDialog].
class TripAddEventDialog extends StatelessWidget {
  final TripExecutionDetailController controller;
  final VoidCallback? onEventAdded;

  const TripAddEventDialog({
    super.key,
    required this.controller,
    this.onEventAdded,
  });

  @override
  Widget build(BuildContext context) {
    return TripEventDialog(
      controller: controller,
      onEventAdded: onEventAdded,
    );
  }
}
