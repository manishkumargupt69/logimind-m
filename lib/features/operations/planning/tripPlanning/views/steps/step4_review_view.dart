import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/tripPlanningFormController.dart';

class Step4ReviewView extends GetView<TripPlanningFormController> {
  const Step4ReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selectedVehicle = controller.vehicleTypesList.firstWhereOrNull(
      (v) => v['id'] == controller.selectedVehicleTypeId.value,
    );
    final selectedVehicleName =
        selectedVehicle?['vehicleType']?.toString() ?? 'N/A';

    // Get the list of selected jobs to display their consignment details
    final selectedJobs = controller.plannedJobs.toList();

    // Calculate additions and removals for updating/editing diff summary
    final addedJobs = controller.plannedJobs
        .where((j) => !controller.originalJobIds.contains(j.id))
        .toList();
    final removedJobs = controller.originalPrefilledJobs
        .where((j) => !controller.selectedJobIds.contains(j.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 4: Review Trip Allocation',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),

        // Allocation Change Diff Summary Box (Only in Edit mode)
        if (controller.isEditing) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.shade50.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.shade300, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.difference_outlined,
                      color: Colors.amber.shade800,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Trip Allocation Change Summary',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber.shade900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (addedJobs.isEmpty && removedJobs.isEmpty)
                  Text(
                    'No jobs added or removed in this update.',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else ...[
                  if (addedJobs.isNotEmpty) ...[
                    Text(
                      'Added Consignments (${addedJobs.length}):',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...addedJobs.map(
                      (job) => Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.add_circle,
                              color: Colors.green,
                              size: 12,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'CN: ${job.gcNumber ?? "N/A"} (BR: ${job.bookingNo ?? "N/A"})',
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (removedJobs.isNotEmpty) ...[
                    Text(
                      'Removed Consignments (${removedJobs.length}):',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...removedJobs.map(
                      (job) => Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.remove_circle,
                              color: Colors.red,
                              size: 12,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'CN: ${job.gcNumber ?? "N/A"} (BR: ${job.bookingNo ?? "N/A"})',
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],

        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Route Summary',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildReviewRow(
                context,
                'Mode',
                controller.selectedTransportMode.value,
              ),
              _buildReviewRow(
                context,
                'Leg Behaviour',
                controller.selectedLegBehaviours.join(', '),
              ),
              _buildReviewRow(
                context,
                'Source',
                controller.selectedSource.value ?? 'N/A',
              ),
              _buildReviewRow(
                context,
                'Destination',
                controller.selectedDestination.value ?? 'N/A',
              ),
              if (controller.selectedVias.isNotEmpty)
                _buildReviewRow(
                  context,
                  'Via Route',
                  controller.selectedVias.join(', '),
                ),
              Obx(() {
                final dateVal = controller.selectedTripPlanStartDate.value;
                if (dateVal == null) return const SizedBox.shrink();
                return _buildReviewRow(
                  context,
                  'Planned Start Date',
                  DateFormat('yyyy-MM-dd HH:mm:ss').format(dateVal),
                );
              }),
              const Divider(height: 24),
              Text(
                'Asset Details',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildReviewRow(context, 'Vehicle Type', selectedVehicleName),
              _buildReviewRow(
                context,
                'Ownership',
                controller.selectedOwnershipType.value ?? 'Own (Default)',
              ),
              const Divider(height: 24),
              Text(
                'Selection summary',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildReviewRow(
                context,
                'Selected Jobs',
                '${controller.selectedJobIds.length} Jobs',
              ),
              _buildReviewRow(
                context,
                'Total Weight',
                '${controller.totalWeight.value.toStringAsFixed(3)} Ton',
              ),
              _buildReviewRow(
                context,
                'Total Volume',
                '${controller.totalVolume.value.toStringAsFixed(1)} CFT',
              ),

              if (selectedJobs.isNotEmpty) ...[
                const Divider(height: 24),
                Text(
                  'Selected Consignment Details',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...selectedJobs.map((job) {
                  final behavior = (job.legBehavior ?? job.jobType ?? '')
                      .trim()
                      .toLowerCase();
                  final srcAddr = (job.sourceLocationAddress != null && job.sourceLocationAddress!.trim().isNotEmpty)
                      ? job.sourceLocationAddress!.trim()
                      : (job.consignorAddress ?? '').trim();
                  final destAddr = (job.destinationLocationAddress != null && job.destinationLocationAddress!.trim().isNotEmpty)
                      ? job.destinationLocationAddress!.trim()
                      : (job.consigneeAddress ?? '').trim();

                  String displayFrom = job.from ?? "N/A";
                  String displayTo = job.to ?? "N/A";

                  if (behavior.contains('pickup') && srcAddr.isNotEmpty) {
                    displayFrom = srcAddr;
                  }
                  if (behavior.contains('delivery') && destAddr.isNotEmpty) {
                    displayTo = destAddr;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.grey.shade900
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'CN No: ${job.gcNumber ?? 'N/A'}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Booking No: ${job.bookingNo ?? 'N/A'}',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left side: Icon + Origin
                            Expanded(
                              flex: 5,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: colorScheme.onSurface.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      displayFrom,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Middle: Arrow
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                '→',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.4,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Right side: Destination (Right aligned)
                            Expanded(
                              flex: 5,
                              child: Text(
                                displayTo,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Cust: ${job.customerName ?? 'N/A'}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Weight: ${job.totalWeight.toStringAsFixed(3)} Ton',
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildReviewRow(BuildContext context, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
