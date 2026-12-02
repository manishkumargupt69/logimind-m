import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/cn_tracking_model.dart';
import '../../common/widgets/visibility_common_widgets.dart';

class CnTrackingRouteFlowCard extends StatelessWidget {
  final CnTrackingRouteModel route;

  const CnTrackingRouteFlowCard({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final srcName = route.bookingBranch?.name ?? '--';
    final srcType = route.bookingBranch?.type ?? 'Booking Branch';

    final midName = route.currentLocation?.name ?? '--';
    final midType = route.currentLocation?.type ?? 'Current Location';

    final dstName = route.destinationBranch?.name ?? '--';
    final dstType = route.destinationBranch?.type ?? 'Delivery Branch';

    final progressRatio = ((route.journeyProgress ?? 0) / 100).clamp(0.0, 1.0);

    final titleWithDistance = route.totalDistance != null && route.totalDistance!.isNotEmpty
        ? "${'cn_tracking_branch_route_flow'.tr} (${route.totalDistance})"
        : 'cn_tracking_branch_route_flow'.tr;

    return buildSectionWrapper(
      context,
      titleWithDistance,
      Icons.alt_route_rounded,
      [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildRouteNode(
                      context,
                      title: srcName,
                      subtitle: srcType,
                      icon: Icons.location_on_outlined,
                      iconColor: Colors.green,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                  ),
                  Expanded(
                    child: _buildRouteNode(
                      context,
                      title: midName,
                      subtitle: midType,
                      icon: Icons.unarchive_outlined,
                      iconColor: Colors.orange,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                  ),
                  Expanded(
                    child: _buildRouteNode(
                      context,
                      title: dstName,
                      subtitle: dstType,
                      icon: Icons.flag_outlined,
                      iconColor: Colors.blue,
                    ),
                  ),
                ],
              ),
              if (route.journeyProgress != null || route.progressLabel != null) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      route.progressLabel ?? "${route.journeyProgress ?? 0}% completed",
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: getSecondaryTextColor(context),
                      ),
                    ),
                    Text(
                      "${(route.journeyProgress ?? 0)}%",
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressRatio,
                    minHeight: 6,
                    backgroundColor: primaryColor.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      progressRatio >= 1.0 ? Colors.green : primaryColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
      initiallyExpanded: false,
    );
  }

  Widget _buildRouteNode(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: iconColor.withValues(alpha: 0.15),
          child: Icon(icon, size: 15, color: iconColor),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: getTextColor(context),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: getSecondaryTextColor(context),
          ),
        ),
      ],
    );
  }
}
