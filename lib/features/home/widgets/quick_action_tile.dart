import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/menu/controllers/menu_controller.dart' as app_menu;
import 'package:transportation/features/menu/models/menu_response.dart';
import 'package:transportation/routes/app_routes.dart';

/// Reusable UI Tile matching the Quick Actions icon design:
/// - 56x56 circular container with pastel background and subtle matching border
/// - 26px centered icon
/// - Optional notification or count badge
/// - Centered 11.5pt semi-bold label underneath (up to 2 lines)
class QuickActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? badge;
  final Color? badgeColor;

  const QuickActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge,
    this.badgeColor,
  });

  /// Formats labels with spaces so they break cleanly across lines at word boundaries
  String _formatLabel(String text) {
    final trimmed = text.trim();
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length == 2) {
      return '${words[0]}\n${words[1]}';
    } else if (words.length > 2) {
      final mid = (words.length / 2).ceil();
      return '${words.sublist(0, mid).join(' ')}\n${words.sublist(mid).join(' ')}';
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2430) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF1F5F9),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: isDark
                        ? color.withValues(alpha: 0.15)
                        : color.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: color,
                      size: 22,
                    ),
                  ),
                ),
                if (badge != null && badge!.isNotEmpty)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: badgeColor ?? color,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark ? const Color(0xFF1E2430) : Colors.white,
                          width: 1.5,
                        ),
                      ),
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                      child: Center(
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 28,
              width: double.infinity,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(
                    _formatLabel(label),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : const Color(0xFF1E293B),
                      height: 1.15,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Navigation and presentation helper for Menu and Sub-Menu items
class MenuNavigationHelper {
  MenuNavigationHelper._();

  /// Safe navigation handler supporting both dynamic route links and fallback constants
  static void handleNavigation(String? routeLink, String keyword, BuildContext context) {
    final lower = keyword.toLowerCase();

    // 1. Explicit priority overrides
    if (lower.contains('work transfer') || lower.contains('mechanic work transfer') || (routeLink != null && (routeLink.contains('mechanicWorkTransfer') || routeLink.contains('mechanic-work-transfer')))) {
      Get.toNamed(AppRoutes.mechanicWorkTransfer);
      return;
    }
    if (lower.contains('gate pass') || lower.contains('gatepass') || (routeLink != null && routeLink.contains('gate-pass'))) {
      Get.toNamed(AppRoutes.gatePass);
      return;
    }
    if (lower.contains('trip tracking') || lower.contains('trip-tracking') || (lower.contains('trip') && lower.contains('track')) || (routeLink != null && (routeLink.contains('trip-visibility') || routeLink.contains('tripTracking')))) {
      Get.toNamed(AppRoutes.tripTracking);
      return;
    }
    if (lower.contains('cn tracking') || lower.contains('cn-tracking') || (lower.contains('cn') && lower.contains('track')) || (routeLink != null && routeLink.contains('cn-tracking'))) {
      Get.toNamed(AppRoutes.cnTracking);
      return;
    }

    if (routeLink != null && routeLink.isNotEmpty) {
      try {
        Get.toNamed(routeLink);
        return;
      } catch (_) {}
    }

    String fallback = '';
    if (lower.contains('advance')) {
      fallback = AppRoutes.tripAdvanceRequest;
    } else if (lower.contains('tripsheet') ) {
      fallback = AppRoutes.tripSheet;
    } else if (lower.contains('empty')) {
      fallback = AppRoutes.emptyTrip;
    } else if (lower.contains('booking')) {
      fallback = AppRoutes.bookingRequest;
    } else if (lower.contains('cn') || lower.contains('consignment')) {
      fallback = AppRoutes.cnManagement;
    } else if (lower.contains('receipt')) {
      fallback = AppRoutes.hubReceipt;
    } else if (lower.contains('inventory') && lower.contains('consignment')) {
      fallback = AppRoutes.consignmentInventory;
    } else if (lower.contains('consolidation') && !lower.contains('de')) {
      fallback = AppRoutes.consolidation;
    } else if (lower.contains('deconsolidation')) {
      fallback = AppRoutes.deConsolidation;
    } else if (lower.contains('loading')) {
      fallback = AppRoutes.hubLoading;
    } else if (lower.contains('orm')) {
      fallback = AppRoutes.orm;
    } else if (lower.contains('trace tyre') || lower.contains('tracetyre')) {
      fallback = AppRoutes.traceTyre;
    } else if (lower.contains('tyre master') || lower.contains('tyremaster')) {
      fallback = AppRoutes.tyreMaster;
    } else if (lower.contains('tyre jobsheet') || lower.contains('tyre job sheet')) {
      fallback = AppRoutes.tyreJobSheet;
    } else if (lower.contains('jobsheet')) {
      fallback = AppRoutes.jobSheet;
    } else if (lower.contains('mechanic work transfer') || lower.contains('work transfer')) {
      fallback = AppRoutes.mechanicWorkTransfer;
    } else if (lower.contains('work assignment') || lower.contains('mechanic')) {
      fallback = AppRoutes.mechanicAssignment;
    } else if (lower.contains('work item history') || lower.contains('last work')) {
      fallback = AppRoutes.lastWorkItemComplete;
    } else if (lower.contains('task')) {
      fallback = AppRoutes.task;
    } else if (lower.contains('gate pass') || lower.contains('gatepass')) {
      fallback = AppRoutes.gatePass;
    } else if (lower.contains('scrap') || lower.contains('retread') || lower.contains('claim')) {
      fallback = AppRoutes.tyreScrapRetreadClaim;
    } else if (lower.contains('tyre')) {
      fallback = AppRoutes.tyreManagement;
    } else if (lower.contains('face') || lower.contains('verification')) {
      fallback = AppRoutes.faceVerification;
    } else if (lower.contains('pending approval') || lower.contains('approval')) {
      fallback = AppRoutes.pendingApproval;
    } else if (lower.contains('ticket') || lower.contains('support')) {
      fallback = AppRoutes.support;
    } else if (lower.contains('actionable') || lower.contains('assigned')) {
      fallback = AppRoutes.ticketAssigned;
    } else if (lower.contains('vendor') && lower.contains('equipment')) {
      fallback = AppRoutes.vendorEquipment;
    } else if (lower.contains('vendor')) {
      fallback = AppRoutes.vendorTeam;
    } else if (lower.contains('bid')) {
      fallback = AppRoutes.bidPending;
    } else if (lower.contains('plan') || lower.contains('planning')) {
      fallback = AppRoutes.tripPlanning;
    } else if (lower.contains('execution') || lower.contains('trip execute') || lower.contains('transit')) {
      fallback = AppRoutes.tripExecution;
    } else if (lower.contains('trip management') || lower == 'management') {
      fallback = AppRoutes.tripManagement;
    } else if (lower.contains('transfer') || lower.contains('stn')) {
      fallback = AppRoutes.generateStn;
    } else if (lower.contains('log')) {
      fallback = AppRoutes.workflowLog;
    } else if (lower.contains('trip tracking') || lower.contains('trip-tracking') || (lower.contains('trip') && lower.contains('track'))) {
      fallback = AppRoutes.tripTracking;
    } else if (lower.contains('cn tracking') || lower.contains('cn-tracking') || (lower.contains('cn') && lower.contains('track'))) {
      fallback = AppRoutes.cnTracking;
    } else if (lower.contains('order visibility') || lower.contains('order-visibility') || (lower.contains('visibility') && !lower.contains('trip'))) {
      fallback = AppRoutes.orderVisibility;
    } else if (lower.contains('tracking') && !lower.contains('trip') && !lower.contains('cn')) {
      fallback = AppRoutes.tracking;
    }

    if (fallback.isNotEmpty) {
      try {
        Get.toNamed(fallback);
        return;
      } catch (_) {}
    }

    showCommonDialog(
      title: 'Coming Soon',
      message: 'Feature under development',
      isError: false,
    );
  }

  /// Maps menu components or names to crisp, intuitive Material Icons
  static IconData getItemIcon(MenuComponent item, app_menu.MenuController controller) {
    if (item.mobileIcon != null && item.mobileIcon!.isNotEmpty) {
      final icon = controller.getIcon(item.mobileIcon);
      if (icon != Icons.circle_outlined) return icon;
    }
    if (item.icon != null && item.icon!.isNotEmpty) {
      final icon = controller.getIcon(item.icon);
      if (icon != Icons.circle_outlined) return icon;
    }

    final name = (item.componentName ?? '').toLowerCase();
    if (name == 'face') {
      return Icons.settings_rounded;
    }
    if (name.contains('ai module') || name == 'ai') {
      return Icons.bolt_rounded;
    }
    if (name.contains('actionable')) {
      return Icons.flash_on_rounded;
    }
    if (name == 'operations') {
      return Icons.person_rounded;
    }
    if (name.contains('procurement')) {
      return Icons.person_rounded;
    }
    if (name.contains('fleet operation')) {
      return Icons.format_list_bulleted_rounded;
    }
    if (name.contains('order')) {
      return Icons.badge_rounded;
    }
    if (name == 'hub') {
      return Icons.local_shipping_rounded;
    }
    if (name.contains('maintenance')) {
      return Icons.person_rounded;
    }
    if (name.contains('util') || name.contains('system')) {
      return Icons.tune_rounded;
    }
    if (name.contains('inventory')) {
      return Icons.auto_awesome_rounded;
    }
    if (name.contains('support')) {
      return Icons.format_list_bulleted_rounded;
    }
    if (name.contains('report')) {
      return Icons.description_rounded;
    }
    if (name == 'settings') {
      return Icons.format_list_bulleted_rounded;
    }
    if (name.contains('trip advance') || name.contains('advance')) {
      return Icons.attach_money_rounded;
    }
    if (name.contains('tripsheet') || name.contains('trip sheet')) {
      return Icons.assignment_outlined;
    }
    if (name.contains('empty trip') || name.contains('empty')) {
      return Icons.local_shipping_rounded;
    }
    if (name.contains('booking')) {
      return Icons.add_circle_outline_rounded;
    }
    if (name.contains('cn') || name.contains('credit note')) {
      return Icons.receipt_long_rounded;
    }
    if (name.contains('receipt')) {
      return Icons.inbox_rounded;
    }
    if (name.contains('deconsolidation')) {
      return Icons.call_split_rounded;
    }
    if (name.contains('consolidation')) {
      return Icons.share_outlined;
    }
    if (name.contains('loading')) {
      return Icons.local_shipping_outlined;
    }
    if (name.contains('tyre jobsheet') || name.contains('tyre job sheet')) {
      return Icons.tire_repair_rounded;
    }
    if (name.contains('job')) {
      return Icons.build_rounded;
    }
    if (name.contains('tyre')) {
      return Icons.tire_repair_rounded;
    }
    if (name.contains('verification')) {
      return Icons.face_rounded;
    }
    if (name.contains('registration')) {
      return Icons.how_to_reg_rounded;
    }
    if (name.contains('chat') || name.contains('bot')) {
      return Icons.smart_toy_rounded;
    }
    if (name.contains('approval')) {
      return Icons.fact_check_rounded;
    }
    if (name.contains('bid')) {
      return Icons.gavel_rounded;
    }
    if (name.contains('vendor')) {
      return Icons.handshake_outlined;
    }
    if (name.contains('log')) {
      return Icons.history_rounded;
    }
    if (name.contains('execution') || name.contains('execute')) {
      return Icons.play_circle_outline_rounded;
    }
    if (name.contains('plan')) {
      return Icons.calendar_today_rounded;
    }
    if (name.contains('transfer')) {
      return Icons.swap_horiz_rounded;
    }
    if (name.contains('trip tracking') || name.contains('trip-tracking') || (name.contains('trip') && name.contains('track'))) {
      return Icons.alt_route_rounded;
    }
    if (name.contains('cn tracking') || name.contains('cn-tracking') || (name.contains('cn') && name.contains('track'))) {
      return Icons.track_changes_rounded;
    }
    if (name.contains('visibility')) {
      return Icons.visibility_rounded;
    }
    if (name.contains('tracking')) {
      return Icons.location_on_rounded;
    }
    if (name.contains('management')) {
      return Icons.dashboard_customize_rounded;
    }

    return Icons.widgets_outlined;
  }

  /// Assigns dynamic vibrant color palettes to menu items
  static Color getDynamicColor(String name, BuildContext context) {
    if (name.isEmpty) return context.theme.primaryColor;

    final lower = name.toLowerCase();
    if (lower == 'face') {
      return const Color(0xFF2563EB); // Blue
    }
    if (lower.contains('ai module') || lower == 'ai') {
      return const Color(0xFF8B5CF6); // Violet
    }
    if (lower.contains('actionable') || lower.contains('approval')) {
      return const Color(0xFFF59E0B); // Amber
    }
    if (lower == 'operations') {
      return const Color(0xFF10B981); // Teal
    }
    if (lower.contains('procurement')) {
      return const Color(0xFF22C55E); // Mint Green
    }
    if (lower.contains('fleet operation') || lower.contains('empty trip') || lower.contains('empty')) {
      return const Color(0xFFEC4899); // Pink
    }
    if (lower.contains('order') || lower.contains('booking') || lower.contains('cn')) {
      return const Color(0xFF06B6D4); // Cyan
    }
    if (lower == 'hub') {
      return const Color(0xFF8B5CF6); // Purple
    }
    if (lower.contains('maintenance')) {
      return const Color(0xFF8B5CF6); // Lavender/Purple
    }
    if (lower.contains('util') || lower.contains('system')) {
      return const Color(0xFFF97316); // Orange
    }
    if (lower.contains('inventory')) {
      return const Color(0xFF8B5CF6); // Purple
    }
    if (lower.contains('support') || lower.contains('ticket')) {
      return const Color(0xFF8B5CF6); // Purple
    }
    if (lower.contains('report') || lower.contains('analytics')) {
      return const Color(0xFF2563EB); // Blue
    }
    if (lower == 'settings') {
      return const Color(0xFF8B5CF6); // Purple
    }
    if (lower.contains('advance') || lower.contains('completed')) {
      return const Color(0xFF10B981); // Green
    }
    if (lower.contains('tripsheet') || lower.contains('trip sheet') || lower.contains('transit')) {
      return const Color(0xFFF97316); // Orange
    }
    if (lower.contains('tyre jobsheet') || lower.contains('tyre job sheet')) {
      return const Color(0xFF06B6D4); // Cyan
    }
    if (lower.contains('trip tracking') || lower.contains('trip-tracking') || (lower.contains('trip') && lower.contains('track'))) {
      return const Color(0xFF2563EB); // Blue
    }
    if (lower.contains('cn tracking') || lower.contains('cn-tracking') || (lower.contains('cn') && lower.contains('track'))) {
      return const Color(0xFF06B6D4); // Cyan
    }
    if (lower.contains('visibility')) {
      return const Color(0xFF8B5CF6); // Purple
    }
    if (lower.contains('tracking')) {
      return const Color(0xFF10B981); // Teal
    }

    final List<Color> palette = [
      const Color(0xFF2563EB), // Blue
      const Color(0xFF8B5CF6), // Violet
      const Color(0xFFF59E0B), // Amber
      const Color(0xFF10B981), // Teal
      const Color(0xFF22C55E), // Green
      const Color(0xFFEC4899), // Pink
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFF6366F1), // Indigo
      const Color(0xFFF97316), // Orange
    ];

    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash = name.codeUnitAt(i) + ((hash << 5) - hash);
    }

    final index = hash.abs() % palette.length;
    return palette[index];
  }
}
