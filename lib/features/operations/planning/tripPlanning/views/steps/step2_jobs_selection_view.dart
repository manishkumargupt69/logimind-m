import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/tripPlanningFormController.dart';
import '../widgets/route_map_sheet.dart';
import 'step3_route_overview_view.dart';

class Step2JobsSelectionView extends GetView<TripPlanningFormController> {
  const Step2JobsSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Custom Tab Selector + Select All Option Row
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Obx(() {
              final scannedJobs = controller.plannedJobs.toList();
              final eligibleJobsOnly = controller.eligibleJobs.toList();

              final activeTab = controller.selectedJobTab.value;
              final currentList = activeTab == 0
                  ? eligibleJobsOnly
                  : scannedJobs;
              final currentSelection = activeTab == 0
                  ? controller.eligibleTabSelection
                  : controller.scannedTabSelection;
              final isAllSelected =
                  currentList.isNotEmpty &&
                  currentSelection.length == currentList.length;

              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.0,
                    ),
                  ),
                ),
                padding: const EdgeInsets.only(bottom: 2.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left side: Eligible & Scanned Tabs with live counts
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildTabItem(
                              title: 'Eligible (${eligibleJobsOnly.length})',
                              isActive: activeTab == 0,
                              onTap: () => controller.selectedJobTab.value = 0,
                              theme: theme,
                            ),
                            const SizedBox(width: 4),
                            _buildTabItem(
                              title: 'Scanned (${scannedJobs.length})',
                              isActive: activeTab == 1,
                              onTap: () => controller.selectedJobTab.value = 1,
                              theme: theme,
                            ),
                            const SizedBox(width: 4),
                            _buildTabItem(
                              title: 'Planning',
                              isActive: activeTab == 2,
                              onTap: () async {
                                if (controller.selectedJobTab.value != 2) {
                                  if (controller.selectedJobIds.isEmpty) {
                                    showCommonDialog(
                                      title: 'Validation Error',
                                      message: 'Please scan at least one job.',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  if (controller.routeStopsList.isEmpty) {
                                    controller.isLoading.value = true;
                                    try {
                                      await controller.optimizeAndPlanRoute();
                                    } catch (e) {
                                      showCommonDialog(
                                        title: 'Error',
                                        message: 'Failed to plan route: $e',
                                        isError: true,
                                      );
                                    } finally {
                                      controller.isLoading.value = false;
                                    }
                                  }
                                  if (controller.routeStopsList.isNotEmpty) {
                                    controller.selectedJobTab.value = 2;
                                  }
                                }
                              },
                              theme: theme,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Right side: Select All label and Checkbox at the extreme right
                    if (activeTab != 2 && currentList.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Select All',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: isAllSelected,
                              activeColor: theme.primaryColor,
                              checkColor: Colors.white,
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return theme.primaryColor;
                                  }
                                  return Colors.white;
                                },
                              ),
                              side: BorderSide(
                                color: isAllSelected
                                    ? theme.primaryColor
                                    : Colors.grey.shade400,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: (val) {
                                if (val == true) {
                                  currentSelection.addAll(
                                    currentList.map((j) => j.id),
                                  );
                                } else {
                                  currentSelection.clear();
                                }
                              },
                            ),
                          ),
                        ],
                      )
                    else if (activeTab == 2)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => controller.optimizeAndPlanRoute(),
                            icon: Icon(
                              Icons.refresh,
                              color: theme.primaryColor,
                              size: 18,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(32, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ),
                            tooltip: 'Optimize Route',
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () => _showRouteMapBottomSheet(context),
                            icon: Icon(
                              Icons.map_outlined,
                              color: theme.primaryColor,
                              size: 18,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(32, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ),
                            tooltip: 'View Map',
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                  ],
                ),
              );
            }),
          ),

          // Scrollable List
          Expanded(
            child: Obx(() {
              final scannedJobs = controller.plannedJobs.toList();
              final eligibleJobsOnly = controller.eligibleJobs.toList();

              final scannedJobsData = scannedJobs
                  .map(
                    (j) => {
                      'id': j.id,
                      'bookingNo': j.bookingNo,
                      'gcNumber': j.gcNumber,
                      'jobName': j.jobName,
                      'jobType': j.jobType,
                      'from': j.from,
                      'to': j.to,
                      'legBehavior': j.legBehavior,
                      'totalPackages': j.totalPackages,
                      'totalWeight': j.totalWeight,
                      'totalVolume': j.totalVolume,
                      'status': j.status,
                      'sourceLatitude': j.sourceLatitude,
                      'sourceLongitude': j.sourceLongitude,
                      'destinationLatitude': j.destinationLatitude,
                      'destinationLongitude': j.destinationLongitude,
                    },
                  )
                  .toList();

              final eligibleJobsOnlyData = eligibleJobsOnly
                  .map(
                    (j) => {
                      'id': j.id,
                      'bookingNo': j.bookingNo,
                      'gcNumber': j.gcNumber,
                      'jobName': j.jobName,
                      'jobType': j.jobType,
                      'from': j.from,
                      'to': j.to,
                      'legBehavior': j.legBehavior,
                      'totalPackages': j.totalPackages,
                      'totalWeight': j.totalWeight,
                      'totalVolume': j.totalVolume,
                      'status': j.status,
                      'sourceLatitude': j.sourceLatitude,
                      'sourceLongitude': j.sourceLongitude,
                      'destinationLatitude': j.destinationLatitude,
                      'destinationLongitude': j.destinationLongitude,
                    },
                  )
                  .toList();

              debugPrint('--- Job Selection Debug Info ---');
              debugPrint(
                'Total eligibleJobs: ${controller.eligibleJobs.length}',
              );
              debugPrint(
                'selectedJobIds: ${controller.selectedJobIds.toList()}',
              );
              debugPrint('scannedJobs (scanned tab): $scannedJobsData');
              debugPrint(
                'eligibleJobsOnly (eligible tab): $eligibleJobsOnlyData',
              );
              debugPrint('--------------------------------');

              final activeTab = controller.selectedJobTab.value;
              final currentList = activeTab == 0
                  ? eligibleJobsOnly
                  : scannedJobs;
              final currentSelection = activeTab == 0
                  ? controller.eligibleTabSelection
                  : controller.scannedTabSelection;

              if (activeTab == 2) {
                return const SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 0.0,
                    right: 0.0,
                    top: 12.0,
                    bottom: 12.0,
                  ),
                  child: Step3RouteOverviewView(),
                );
              }

              if (currentList.isEmpty) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 40,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colorScheme.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              activeTab == 0
                                  ? Icons.inbox_outlined
                                  : Icons.qr_code_scanner_outlined,
                              size: 48,
                              color: colorScheme.primary.withValues(alpha: 0.6),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              activeTab == 0
                                  ? 'No Eligible Jobs Found'
                                  : 'No Scanned Jobs Found',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              activeTab == 0
                                  ? 'Check route options or try a different source/destination.'
                                  : 'Select jobs in the Eligible tab and press the Scan button to add them here.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: currentList.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final job = currentList[index];

                  final behavior = (job.legBehavior ?? job.jobType ?? '')
                      .trim()
                      .toLowerCase();
                  final srcAddr = (job.sourceLocationAddress != null &&
                          job.sourceLocationAddress!.trim().isNotEmpty)
                      ? job.sourceLocationAddress!.trim()
                      : (job.consignorAddress ?? '').trim();
                  final destAddr = (job.destinationLocationAddress != null &&
                          job.destinationLocationAddress!.trim().isNotEmpty)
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

                  return Obx(() {
                    final isSelected = currentSelection.contains(job.id);
                    return GestureDetector(
                      onTap: () {
                        if (currentSelection.contains(job.id)) {
                          currentSelection.remove(job.id);
                        } else {
                          currentSelection.add(job.id);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFF5F8FF)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? theme.primaryColor
                                : Colors.grey.shade200,
                            width: isSelected ? 1.5 : 1.0,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(67, 71, 85, 0.27),
                              blurRadius: 4,
                              offset: Offset.zero,
                            ),
                            BoxShadow(
                              color: Color.fromRGBO(90, 125, 188, 0.05),
                              blurRadius: 16,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 10.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1) Top Line: CN Number (Left) & BR Number + Checkmark (Right)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'CN: ${job.gcNumber ?? "N/A"}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: theme.primaryColor,
                                      ),
                                    ),
                                    if (controller.isEditing &&
                                        controller.originalJobIds.contains(
                                          job.id,
                                        )) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.primaryColor.withValues(
                                            alpha: 0.10,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: theme.primaryColor
                                                .withValues(alpha: 0.3),
                                            width: 0.5,
                                          ),
                                        ),
                                        child: Text(
                                          'Current Trip',
                                          style: TextStyle(
                                            color: theme.primaryColor,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'BR: ${job.bookingNo ?? "N/A"}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: theme.primaryColor,
                                      ),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.check_circle,
                                        color: theme.primaryColor,
                                        size: 16,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // 2) Second Line: Route (Left)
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
                                        size: 13,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          displayFrom,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade700,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Middle: Arrow
                                if (job.to != null && job.to!.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Text(
                                      '→',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade400,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  // Right side: Destination (Right aligned)
                                  Expanded(
                                    flex: 5,
                                    child: Text(
                                      displayTo,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.right,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),

                            const Divider(
                              height: 1,
                              thickness: 0.5,
                              color: Color(0xFFEEEEEE),
                            ),
                            const SizedBox(height: 6),

                            // 3) Bottom Line: Packages, Weight, Volume (Left) & Transport Mode + Leg Behavior Badge (Right)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    _buildCompactMetric(
                                      Icons.scale_outlined,
                                      '${job.totalWeight.toStringAsFixed(3)} Ton',
                                    ),
                                    const SizedBox(width: 12),
                                    _buildCompactMetric(
                                      Icons.view_in_ar_outlined,
                                      '${job.totalVolume.toStringAsFixed(1)} CFT',
                                    ),
                                  ],
                                ),
                                Flexible(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (job.cnType != null &&
                                            job.cnType!.trim().isNotEmpty) ...[
                                          _buildCnTypeBadge(job.cnType),
                                          const SizedBox(width: 6),
                                        ],
                                        _buildTransportModeBadge(
                                          controller.selectedTransportMode.value,
                                          theme,
                                        ),
                                        if (job.legBehavior != null ||
                                            job.jobType != null) ...[
                                          const SizedBox(width: 6),
                                          _buildLegBehaviorBadge(
                                            job.legBehavior ?? job.jobType,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCnTypeBadge(String? cnType) {
    if (cnType == null || cnType.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final type = cnType.trim().toLowerCase();
    Color bgColor = const Color(0xFFF1F5F9);
    Color textColor = const Color(0xFF475569);

    if (type == 'commercial') {
      bgColor = const Color(0xFFEEF2FF); // Light indigo
      textColor = const Color(0xFF3730A3); // Deep indigo
    } else if (type == 'hhg') {
      bgColor = const Color(0xFFFDF2F8); // Light rose
      textColor = const Color(0xFFBE185D); // Deep rose
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        cnType.trim().toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTransportModeBadge(String mode, ThemeData theme) {
    if (mode.isEmpty) return const SizedBox.shrink();

    final m = mode.trim().toLowerCase();
    Color bgColor = const Color(0xFFFFF3E0); // Default Vibrant Light Orange
    Color textColor = const Color(0xFFE65100); // Default Vibrant Dark Orange

    if (m == 'road') {
      bgColor = const Color(0xFFFFF3E0); // Vibrant Light Orange
      textColor = const Color(0xFFE65100); // Vibrant Dark Orange
    } else if (m == 'air') {
      bgColor = const Color(0xFFE0F7FA); // Vibrant Light Cyan/Teal
      textColor = const Color(0xFF006064); // Vibrant Dark Cyan/Teal
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        mode.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLegBehaviorBadge(String? legBehavior) {
    if (legBehavior == null || legBehavior.isEmpty) {
      return const SizedBox.shrink();
    }

    final behavior = legBehavior.trim().toLowerCase();
    Color bgColor = Colors.grey.shade100;
    Color textColor = Colors.grey.shade800;

    if (behavior == 'pickup') {
      bgColor = const Color(0xFFE3F2FD); // Light blue
      textColor = const Color(0xFF1565C0); // Deep blue
    } else if (behavior == 'delivery') {
      bgColor = const Color(0xFFE8F5E9); // Light green
      textColor = const Color(0xFF2E7D32); // Deep green
    } else if (behavior == 'linehaul') {
      bgColor = const Color(0xFFF3E5F5); // Light purple
      textColor = const Color(0xFF7B1FA2); // Deep purple
    } else if (behavior == 'pickup and delivery' ||
        behavior == 'pickup & delivery') {
      bgColor = const Color(0xFFE0F2F1); // Light teal
      textColor = const Color(0xFF00695C); // Deep teal
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        legBehavior.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCompactMetric(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade500),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  void _showRouteMapBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const RouteMapSheet(),
    );
  }

  Widget _buildTabItem({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? theme.primaryColor : Colors.transparent,
              width: 2.0,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isActive ? theme.primaryColor : Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
