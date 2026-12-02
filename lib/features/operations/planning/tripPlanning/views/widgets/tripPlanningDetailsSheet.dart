import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/tripPlanningModels.dart';

class TripPlanningDetailsSheet extends StatelessWidget {
  final TripPlanningRecord trip;
  final int initialTab;

  const TripPlanningDetailsSheet({
    super.key,
    required this.trip,
    required this.initialTab,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DefaultTabController(
      length: 4,
      initialIndex: initialTab,
      child: Container(
        height: Get.height * 0.75,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: scheme.onSurface.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Trip Details: ${trip.tripNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            TabBar(
              labelColor: theme.primaryColor,
              unselectedLabelColor: scheme.onSurfaceVariant,
              indicatorColor: theme.primaryColor,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Jobs'),
                Tab(text: 'Handlers'),
                Tab(text: 'Equipment'),
                Tab(text: 'Events'),
              ],
            ),

            Expanded(
              child: TabBarView(
                children: [
                  _buildJobsTab(context),
                  _buildHandlersTab(context),
                  _buildEquipmentsTab(context),
                  _buildEventsTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobsTab(BuildContext context) {
    final theme = Theme.of(context);
    final list = trip.bookingJobs;
    if (list.isEmpty) return _buildEmptyTab(context, 'No booking jobs linked to this trip.');

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final job = list[index];
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      job.jobName ?? 'Job #${job.sequence}',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (job.status != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          job.status!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Service: ${job.serviceName ?? job.subServiceName ?? "-"}', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(child: Text('From: ${job.from ?? "-"}', style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis)),
                    Expanded(child: Text('To: ${job.to ?? "-"}', style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  job.totalPackages > 0
                      ? 'Packages: ${job.totalPackages} • Weight: ${job.totalWeight.toStringAsFixed(3)} Ton • Volume: ${job.totalVolume} m³'
                      : 'Weight: ${job.totalWeight.toStringAsFixed(3)} Ton • Volume: ${job.totalVolume} m³',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandlersTab(BuildContext context) {
    final theme = Theme.of(context);
    final list = trip.tripHandlers;
    if (list.isEmpty) return _buildEmptyTab(context, 'No handlers allocated.');

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final handler = list[index];
        return Column(
          children: handler.details.map((detail) {
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(detail.handlerInfo?.employeeName ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Role: ${detail.role?.roleName ?? "-"} • Code: ${detail.handlerInfo?.empCode ?? "-"}'),
                trailing: detail.handlerInfo?.employeeContact != null
                    ? IconButton(
                  icon: const Icon(Icons.phone, color: Colors.green),
                  onPressed: () {},
                )
                    : null,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEquipmentsTab(BuildContext context) {
    final theme = Theme.of(context);
    final list = trip.tripEquipments;
    if (list.isEmpty) return _buildEmptyTab(context, 'No equipments allocated.');

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final equipment = list[index];
        return Column(
          children: equipment.details.map((detail) {
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(Icons.build, color: theme.primaryColor),
                title: Text(detail.equipment?.nameCode ?? 'Equipment Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  'Operator: ${detail.equipmentInfo?.operatorName ?? "-"} • Sr No: ${detail.equipmentInfo?.equipmentSrNo ?? "-"}',
                ),
                trailing: detail.equipmentInfo?.operatorContact != null
                    ? IconButton(
                  icon: const Icon(Icons.phone, color: Colors.green),
                  onPressed: () {},
                )
                    : null,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEventsTab(BuildContext context) {
    final theme = Theme.of(context);
    final list = trip.tripEvents;
    if (list.isEmpty) return _buildEmptyTab(context, 'No event logs logged.');

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final event = list[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (index < list.length - 1)
                  Container(
                    width: 2,
                    height: 50,
                    color: theme.primaryColor.withValues(alpha: 0.3),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.eventName ?? 'Trip Event',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.eventDate ?? '-',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyTab(BuildContext context, String msg) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 48, color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
          const SizedBox(height: 12),
          Text(msg, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}