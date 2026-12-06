import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/drawer/drawer_main/flutter_zoom_drawer.dart';
import 'package:transportation/features/menu/controllers/menu_controller.dart'
    as app_menu;
import 'package:transportation/features/menu/models/menu_response.dart';
import 'package:transportation/routes/app_routes.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transportation/core/services/api/dilog/logout_confermation.dart';

// Place this right below your imports and above class MenuScreen
class SubmenuTreePainter extends CustomPainter {
  final bool isLast;
  final Color color;

  SubmenuTreePainter({required this.isLast, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final double verticalX = size.width / 2;

    // Draw vertical connection guide
    final double startY = 0;
    final double endY = isLast ? size.height / 2 : size.height;
    canvas.drawLine(Offset(verticalX, startY), Offset(verticalX, endY), paint);

    // Draw horizontal branch connector
    canvas.drawLine(Offset(verticalX, size.height / 2), Offset(size.width, size.height / 2), paint);
  }

  @override
  bool shouldRepaint(covariant SubmenuTreePainter oldDelegate) {
    return oldDelegate.isLast != isLast || oldDelegate.color != color;
  }
}

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  // Evaluates if the current menu option is actively open on screen
  // Evaluates if the current menu option matches the active screen route
  bool _isRouteActive(MenuComponent item) {
    // Prioritize mobileRouteLink, fallback to routeLink
    final route = (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty)
        ? item.mobileRouteLink
        : item.routeLink;

    if (route == null || route.isEmpty) return false;
    return Get.currentRoute == route;
  }

  @override
  Widget build(BuildContext context) {
    // Ensure controller is available
    final controller = Get.put(app_menu.MenuController());
    final primaryColor = context.theme.primaryColor;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            // decoration: const BoxDecoration(
            //   image: DecorationImage(
            //     image: AssetImage("assets/background.png"),
            //     fit: BoxFit.cover,
            //   ),
            // ),
          ),
          // Replace this Container completely:
          // Replace this Container inside your Scaffold body Stack in menu_screen.dart:
          // Replace this Container inside your Scaffold body Stack:
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: context.isDarkMode
                    ? [
                  Colors.black,
                  primaryColor.withValues(alpha: 0.22), // Modern clean syntax
                ]
                    : [
                  primaryColor.withValues(alpha: 0.28), // Modern clean syntax
                  primaryColor.withValues(alpha: 0.06), // Modern clean syntax
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Unified Search + Close Header Row
                Padding(
                  padding: const EdgeInsets.only(left: 12.0, top: 10.0, bottom: 6.0, right: 12.0),
                  child: Row(
                    children: [
                      // Search field taking all available horizontal space on the left
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: context.isDarkMode
                                ? Colors.white.withOpacity(0.07)
                                : Colors.black.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: context.isDarkMode
                                  ? Colors.white.withOpacity(0.15)
                                  : Colors.black.withOpacity(0.1),
                              width: 1.0,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search,
                                color: context.isDarkMode ? Colors.white38 : Colors.black45,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: controller.searchController,
                                  onChanged: (value) {
                                    controller.searchQuery.value = value;
                                  },
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: context.isDarkMode ? Colors.white70 : Colors.black87,
                                    fontSize: 14,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    filled: false,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    hintText: 'search_menu_item'.tr,
                                    hintStyle: context.textTheme.bodyMedium?.copyWith(
                                      color: context.isDarkMode ? Colors.white30 : Colors.black45,
                                      fontSize: 14,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                ),
                              ),
                              Obx(() {
                                return controller.searchQuery.value.isNotEmpty
                                    ? GestureDetector(
                                  onTap: () {
                                    controller.searchController.clear();
                                    controller.searchQuery.value = '';
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 8.0),
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: context.isDarkMode ? Colors.white38 : Colors.black45,
                                    ),
                                  ),
                                )
                                    : const SizedBox.shrink();
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Styled Full-Screen Close Button on the right
                      GestureDetector(
                        onTap: () {
                          ZoomDrawer.of(context)?.close();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: context.isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.05),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: context.isDarkMode ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Dynamic Menu Items
                // 2. Dynamic Menu Items (Scrollable Area)
                Expanded(
                  child: Obx(() {
                    final _ = controller.localizedNames.length;
                    if (controller.isLoading.value &&
                        controller.menuItems.isEmpty) {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        itemCount: 8,
                        itemBuilder: (context, index) {
                          return Shimmer.fromColors(
                            baseColor: context.isDarkMode
                                ? Colors.white24
                                : Colors.grey[300]!,
                            highlightColor: context.isDarkMode
                                ? Colors.white12
                                : Colors.grey[100]!,
                            child: ListTile(
                              leading: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: context.isDarkMode
                                      ? Colors.white
                                      : Colors.black,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              title: Container(
                                width: double.infinity,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: context.isDarkMode
                                      ? Colors.white
                                      : Colors.black,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }

                    if (controller.menuItems.isEmpty) {
                      return ListView(
                        children: [
                          _buildStaticItem(context, Icons.home, 'home'.tr, () {
                            ZoomDrawer.of(context)?.close();
                          }),
                        ],
                      );
                    }

                    final isSearching = controller.searchQuery.value.isNotEmpty;
                    final displayList = isSearching ? controller.filteredMenuItems : controller.menuItems;

                    if (isSearching && displayList.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 40.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 48,
                                color: context.isDarkMode ? Colors.white24 : Colors.black26,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'no_matching_items'.tr,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.isDarkMode ? Colors.white38 : Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        final item = displayList[index];
                        return _buildDynamicMenuItem(context, item, controller);
                      },
                    );
                  }),
                ),

                // 3. Fixed Bottom Section (Only visible when not searching)
                Obx(() {
                  final isSearching = controller.searchQuery.value.isNotEmpty;
                  if (isSearching) {
                    return const SizedBox.shrink(); // Hide bottom options while searching
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Divider(
                        color: context.isDarkMode ? Colors.white24 : Colors.black.withOpacity(0.06),
                        height: 1.0,
                      ),
                      _buildProfileCard(context, controller),
                      _buildStaticItem(
                        context,
                        Icons.logout,
                        'logout'.tr,
                            () {
                          ZoomDrawer.of(context)?.close();
                          showLogoutConfirmationDialog(context);
                        },
                        color: Colors.redAccent, // Turns logout red
                        dense: true,            // Shrinks spacing to match the profile card
                      ),
                      const SizedBox(height: 10), // Small margin from screen bottom edge
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicMenuItem(
    BuildContext context,
    MenuComponent item,
    app_menu.MenuController controller,{
        bool isSubmenuChild = false,
        bool isLastChild = false,
      }
  ) {
    final hasChildren = item.children != null && item.children!.isNotEmpty;
    final isActive = _isRouteActive(item);
    final icon = (item.mobileIcon != null && item.mobileIcon!.isNotEmpty)
        ? controller.getIcon(item.mobileIcon)
        : controller.getIcon(item.icon);

    final Color primaryColor = context.theme.primaryColor;

    final Color textColor = isActive
        ? (context.isDarkMode ? Colors.white : primaryColor)
        : (context.isDarkMode ? Colors.white70 : Colors.black87);

    final Color iconColor = isActive
        ? (context.isDarkMode ? Colors.white : primaryColor)
        : (context.isDarkMode ? Colors.white38 : Colors.black45);

    final BoxDecoration? itemDecoration = isActive
        ? BoxDecoration(
      color: context.isDarkMode
          ? primaryColor.withOpacity(0.25)
          : primaryColor.withOpacity(0.12),
      borderRadius: BorderRadius.circular(10),
    )
        : null;

    final Widget itemTile;

    if (hasChildren) {
      itemTile = Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          hoverColor: Colors.transparent,
          splashColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0), // Tight padding
          visualDensity: const VisualDensity(horizontal: -4, vertical: -4), // Maximum compression
          leading: Icon(icon, color: iconColor, size: 20),
          title: Text(
            controller.getDisplayName(item),
            style: context.textTheme.titleMedium?.copyWith(
              color: textColor,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
              fontSize: 14, // Slightly smaller text size for clean alignment
            ),
          ),
          iconColor: iconColor,
          collapsedIconColor: iconColor,
          trailing: Icon(
            Icons.keyboard_arrow_down,
            color: iconColor,
            size: 16,
          ),
          children: () {
            int childIndex = 0;
            return item.children!.map((child) {
              final isLast = childIndex == item.children!.length - 1;
              childIndex++;
              return _buildDynamicMenuItem(
                context,
                child,
                controller,
                isSubmenuChild: true,
                isLastChild: isLast,
              );
            }).toList();
          }(),
        ),
      );
    } else {
      itemTile = Container(
        decoration: itemDecoration,
        margin: const EdgeInsets.symmetric(vertical: 1.0),
        child: ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
          leading: Icon(icon, color: iconColor, size: isSubmenuChild ? 18 : 20),
          title: Text(
            controller.getDisplayName(item),
            style: context.textTheme.titleMedium?.copyWith(
              color: textColor,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
              fontSize: isSubmenuChild ? 13 : 14,
            ),
          ),
          trailing: (isSubmenuChild && isActive)
              ? Icon(
            Icons.chevron_right,
            color: iconColor,
            size: 14,
          )
              : (!isSubmenuChild ? Icon(
            Icons.chevron_right,
            color: context.isDarkMode ? Colors.white24 : Colors.black26,
            size: 14,
          ) : null),
          onTap: () {
            // Prioritize mobileRouteLink, fallback to routeLink
            final targetRoute = (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty)
                ? item.mobileRouteLink
                : item.routeLink;

            if (targetRoute != null && targetRoute.isNotEmpty) {
              // Reset the search input when an option is selected
              controller.searchController.clear();
              ZoomDrawer.of(context)?.close();

              // Dynamic Direct Navigation!
              Get.toNamed(targetRoute);
            }
          },
        ),
      );
    }

    // Wrap nested submenus inside the tree painter guide layout
    // Replace the tree painter Row at the bottom of _buildDynamicMenuItem:
    if (isSubmenuChild) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(width: 24),
          CustomPaint(
            size: const Size(16, 36), // Reduced height from 44 to 36 for compact fit
            painter: SubmenuTreePainter(
              isLast: isLastChild,
              color: context.isDarkMode ? Colors.white12 : Colors.black.withOpacity(0.08),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(child: itemTile),
        ],
      );
    }

    return itemTile;
  }

  Widget _buildStaticItem(
      BuildContext context,
      IconData icon,
      String title,
      VoidCallback onTap, {
        Color? color,
        bool dense = false,
      }) {
    final defaultIconColor = context.isDarkMode ? Colors.white38 : Colors.black45;
    final defaultTextColor = context.isDarkMode ? Colors.white70 : Colors.black87;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1.0), // Reduced margin from 2.0 to 1.0
      child: ListTile(
        dense: dense,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0), // Aligns padding with profile card
        visualDensity: dense ? const VisualDensity(horizontal: -4, vertical: -4) : null, // Tight alignment
        leading: SizedBox(
          width: 36, // Centers the icon horizontally to match the 36px avatar width exactly
          child: Center(
            child: Icon(
              icon,
              color: color ?? defaultIconColor,
              size: dense ? 20 : 22,
            ),
          ),
        ),
        title: Text(
          title,
          style: context.textTheme.titleMedium?.copyWith(
            color: color ?? defaultTextColor,
            fontWeight: FontWeight.w600,
            fontSize: dense ? 14 : 15,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: color?.withOpacity(0.6) ?? (context.isDarkMode ? Colors.white24 : Colors.black26),
          size: dense ? 14 : 16,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, app_menu.MenuController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1.0), // Reduced margin to 1.0
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(horizontal: -4, vertical: -4), // Compresses spacing
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
        leading: Obx(() {
          final imagePath = controller.profileImagePath.value;
          return Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.isDarkMode ? Colors.white24 : context.theme.primaryColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: context.isDarkMode ? Colors.white10 : Colors.grey[200],
                  backgroundImage: (imagePath != null && File(imagePath).existsSync())
                      ? FileImage(File(imagePath))
                      : null,
                  child: (imagePath == null || !File(imagePath).existsSync())
                      ? Icon(Icons.person, size: 16, color: context.theme.primaryColor)
                      : null,
                ),
              ),
              // Proportional Online Active Dot Status Indicator
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent[700],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.isDarkMode ? Colors.black : Colors.white,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
        title: Obx(
              () => Text(
            '${'hi'.tr}, ${controller.userName.value.isNotEmpty ? controller.userName.value : "User"}',
            style: context.textTheme.titleMedium?.copyWith(
              color: context.isDarkMode ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        subtitle: Obx(
              () => Text(
            controller.userRole.value.isNotEmpty ? controller.userRole.value : "Role",
            style: context.textTheme.bodySmall?.copyWith(
              color: context.isDarkMode ? Colors.white60 : Colors.black54,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: context.isDarkMode ? Colors.white38 : Colors.black38,
          size: 16,
        ),
        onTap: () {
          ZoomDrawer.of(context)?.close();
          Get.toNamed(AppRoutes.profile);
        },
      ),
    );
  }
}
