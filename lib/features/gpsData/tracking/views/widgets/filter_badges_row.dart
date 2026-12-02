import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/tracking_controller.dart';

class FilterBadgesRow extends StatelessWidget {
  const FilterBadgesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TrackingController>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildFilterBadge(context, controller, 'All', 'Total', Colors.blue.shade700, Icons.grid_view_rounded),
          _buildFilterBadge(context, controller, 'Running', 'Running', Colors.green.shade700, Icons.play_circle_fill),
          _buildFilterBadge(context, controller, 'Stopped', 'Stopped', Colors.red.shade700, Icons.stop_circle),
          _buildFilterBadge(context, controller, 'No GPS', 'No GPS', Colors.grey.shade800, Icons.gps_off_rounded),
          _buildFilterBadge(context, controller, 'Offline', 'Offline', Colors.orange.shade800, Icons.wifi_off_rounded),
        ],
      ),
    );
  }

  Widget _buildFilterBadge(
      BuildContext context,
      TrackingController controller,
      String filterKey,
      String label,
      Color color,
      IconData icon,
      ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      final isSelected = controller.selectedStatus.value == filterKey;
      int count = 0;
      final sum = controller.summary.value;
      if (sum != null) {
        switch (filterKey) {
          case 'All': count = sum.total; break;
          case 'Running': count = sum.running; break;
          case 'Stopped': count = sum.stopped; break;
          case 'No GPS': count = sum.noGPS; break;
          case 'Offline': count = sum.offline; break;
        }
      }
      final safeIconColor = isSelected
          ? Colors.white
          : (filterKey == 'No GPS' && isDark ? Colors.grey.shade400 : color);
      return Padding(
        padding: const EdgeInsets.only(right: 8.0),
        child: InkWell(
          onTap: () => controller.selectStatusFilter(filterKey),
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? color : (isDark ? const Color(0xFF1E293B) : Colors.white.withValues(alpha: 0.95)),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
              border: Border.all(
                color: isSelected ? Colors.transparent : (isDark ? color.withValues(alpha: 0.4) : color.withValues(alpha: 0.3)),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: safeIconColor),
                const SizedBox(width: 6),
                Text(
                  '$label ($count)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : (isDark ? Colors.grey.shade300 : Colors.grey.shade900),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}