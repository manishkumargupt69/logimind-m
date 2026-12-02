import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/tripPlanningModels.dart';
import '../bid_response_screen.dart';

/// Backward-compatible wrapper for [BidResponseScreen].
/// Previously a 2,200-line bottom sheet dialog, now cleanly forwards to the modular screen.
class BidSummaryDialog extends StatelessWidget {
  final TripPlanningRecord trip;

  const BidSummaryDialog({super.key, required this.trip});

  static Future<void>? show(BuildContext context, TripPlanningRecord trip) {
    return Get.to(() => BidResponseScreen(trip: trip));
  }

  @override
  Widget build(BuildContext context) {
    return BidResponseScreen(trip: trip);
  }
}
