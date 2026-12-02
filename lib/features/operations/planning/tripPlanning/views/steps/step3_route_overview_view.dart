import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/tripPlanningFormController.dart';

class Step3RouteOverviewView extends GetView<TripPlanningFormController> {
  const Step3RouteOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Obx(() {
      if (controller.routeStopsList.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text('No route planned.'),
          ),
        );
      }

      return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline Reorderable List of Stops
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.routeStopsList.length,
          onReorder: controller.reorderStops,
          buildDefaultDragHandles: false, // Disables default long-press drag
          proxyDecorator: (child, index, animation) {
            return AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final double animValue = Curves.easeInOut.transform(
                  animation.value,
                );
                final double elevation = 0.0 + (8.0 - 0.0) * animValue;
                return Material(
                  elevation: elevation,
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.transparent,
                  shadowColor: Colors.black.withValues(alpha: 0.15),
                  child: child,
                );
              },
            );
          },
          itemBuilder: (context, index) {
            final stop = controller.routeStopsList[index];
            final isFirst = index == 0;
            final isLast = index == controller.routeStopsList.length - 1;

            final String rolePrefix = isFirst
                ? 'source'
                : isLast
                    ? 'destination'
                    : 'stop_$index';
            final ValueKey itemKey = ValueKey(
              '${rolePrefix}_${stop.locationName}_${stop.latitude}_${stop.longitude}',
            );

            // Determine if pickup or unload behavior
            final hasPickup = stop.loadWeight > 0;
            final hasUnload = stop.unloadWeight > 0;

            final double peakWt = controller.peakLoadWeight.value;
            final bool isMax =
                stop.balanceWeight > 0 && stop.balanceWeight == peakWt;

            // 1. Build the action badge on the right
            Widget? actionBadge;
            if (isFirst) {
              actionBadge = _buildTimelineActionBadge(
                'LOAD',
                Icons.arrow_downward,
                const Color(0xFF1565C0),
              );
            } else if (hasPickup && hasUnload) {
              actionBadge = _buildTimelineActionBadge(
                'LOAD & UNLOAD',
                Icons.sync_alt,
                const Color(0xFF7B1FA2),
              );
            } else if (hasPickup) {
              actionBadge = _buildTimelineActionBadge(
                'LOAD',
                Icons.arrow_downward,
                const Color(0xFF1565C0),
              );
            } else if (hasUnload || isLast) {
              actionBadge = _buildTimelineActionBadge(
                'UNLOAD',
                Icons.arrow_upward,
                const Color(0xFF2E7D32),
              );
            }

            // 2. Build the drag handle / menu icon on the top right
            Widget menuIcon = Icon(
              Icons.more_horiz,
              color: Colors.grey.shade400,
              size: 20,
            );
            if (!isFirst && !isLast) {
              menuIcon = ReorderableDragStartListener(
                index: index,
                child: menuIcon,
              );
            }

            return Padding(
              key: itemKey,
              padding: const EdgeInsets.only(bottom: 16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Timeline column (connector line and sequence number circle)
                    Column(
                      children: [
                        // Top half dotted line
                        Expanded(
                          child: isFirst
                              ? const SizedBox()
                              : CustomPaint(
                                  size: const Size(2, double.infinity),
                                  painter: DottedLinePainter(
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isFirst
                                ? const Color(0xFF2E7D32)
                                : isLast
                                    ? const Color(0xFFC62828)
                                    : theme.primaryColor,
                          ),
                          child: Center(
                            child: Text(
                              isFirst
                                  ? 'S'
                                  : isLast
                                      ? 'D'
                                      : '$index',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        // Bottom half dotted line
                        Expanded(
                          child: isLast
                              ? const SizedBox()
                              : CustomPaint(
                                  size: const Size(2, double.infinity),
                                  painter: DottedLinePainter(
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),

                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade200,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Top line: Location Name & Menu Icon
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    stop.locationName,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                menuIcon,
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Subtitle: CN list (Load CNs & Unload CNs)
                            Builder(
                              builder: (context) {
                                final hasLoad = stop.loadCNs != '-' &&
                                    stop.loadCNs.trim().isNotEmpty;
                                final hasUnload = stop.unloadCNs != '-' &&
                                    stop.unloadCNs.trim().isNotEmpty;

                                if (!hasLoad && !hasUnload) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (hasLoad)
                                        Text(
                                          '(CNs: ${stop.loadCNs})',
                                          style: TextStyle(
                                            color: theme.primaryColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      if (hasLoad && hasUnload)
                                        const SizedBox(height: 2),
                                      if (hasUnload)
                                        Text(
                                          '(Unload CNs: ${stop.unloadCNs})',
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            // Bottom line: Metrics & Action Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Left: Route + Weight Metrics
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.route_outlined,
                                      size: 14,
                                      color: theme.primaryColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Builder(
                                      builder: (context) {
                                        if (isLast) {
                                          return Text(
                                            '-',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: Colors.grey.shade800,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          );
                                        }
                                        final int totalSeconds =
                                            stop.durationSeconds;
                                        final hours = totalSeconds ~/ 3600;
                                        final minutes =
                                            (totalSeconds % 3600) ~/ 60;
                                        String durationText;
                                        if (hours > 0) {
                                          durationText =
                                              '${hours}h ${minutes}m';
                                        } else {
                                          durationText = '${minutes}m';
                                        }
                                        final distanceText =
                                            '(${stop.distanceKm.toStringAsFixed(2)})';
                                        return Text(
                                          '$durationText $distanceText',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: Colors.grey.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                // Right: Action Badge
                                ?actionBadge,
                              ],
                            ),
                            const SizedBox(height: 6),
                            // Second row: Load Wt / Unload Wt (Left) + Balance Wt (Right)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Left: Load and Unload Weights
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.arrow_downward,
                                      size: 12,
                                      color: Color(0xFF1565C0),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      'L: ${stop.loadWeight.toStringAsFixed(3)} Ton',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: Colors.grey.shade800,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.arrow_upward,
                                      size: 12,
                                      color: Color(0xFF2E7D32),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      'U: ${stop.unloadWeight.toStringAsFixed(3)} Ton',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: Colors.grey.shade800,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                // Right: Balance Weight Metric
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.scale_outlined,
                                      size: 14,
                                      color: Colors.grey.shade700,
                                    ),
                                    const SizedBox(width: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: Colors.grey.shade800,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: stop.balanceWeight
                                                .toStringAsFixed(3),
                                            style: TextStyle(
                                              color: isMax
                                                  ? Colors.green.shade800
                                                  : Colors.grey.shade800,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' Ton',
                                            style: TextStyle(
                                              color: isMax
                                                  ? Colors.green.shade800
                                                  : Colors.grey.shade800,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (isMax) ...[
                                            const TextSpan(text: ' '),
                                            TextSpan(
                                              text: '(Max)',
                                              style: TextStyle(
                                                color: Colors.orange.shade900,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
      );
    });
  }

  Widget _buildTimelineActionBadge(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class DottedLinePainter extends CustomPainter {
  final Color color;

  DottedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    double max = size.height;
    double dashHeight = 4.0;
    double dashSpace = 4.0;
    double startY = 0.0;

    while (startY < max) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
