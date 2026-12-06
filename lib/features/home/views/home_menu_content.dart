import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/home/widgets/home_simmer.dart';
import 'package:transportation/features/notification/notification_screen.dart';
import 'package:transportation/features/profile/controllers/profile_controller.dart';
import 'package:transportation/features/menu/controllers/menu_controller.dart'
as app_menu;
import 'package:transportation/features/menu/models/menu_response.dart';
import 'package:transportation/routes/app_routes.dart';
import 'package:transportation/core/widgets/widgets.dart';

class PushNotifCountController extends GetxController {
  final ApiService _api = Get.find<ApiService>();
  final unread = 0.obs;
  final total = 0.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCount();
  }

  Future<void> fetchCount() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final res = await _api.postJson(Endpoints.countPushNotification(), {});
      if (res is Map && res['status'] == 'success') {
        final data = res['data'];
        if (data is Map) {
          total.value = (data['total'] as num?)?.toInt() ?? 0;
          unread.value = (data['unread'] as num?)?.toInt() ?? 0;
        }
      }
    } catch (_) {
      // ignore
    } finally {
      isLoading.value = false;
    }
  }
}

class HomeScreenController extends GetxController {
  final expandedCategories = <String>{}.obs;
  final activeParentItem = Rxn<MenuComponent>(); // Tracks which menu card is expanded
}


class HomeMenuContent extends StatelessWidget {
  const HomeMenuContent({super.key});



  @override
  Widget build(BuildContext context) {
    // Get controllers
    final profileController = Get.find<ProfileController>();
    final menuController = Get.find<app_menu.MenuController>();
    final homeController = Get.put(HomeScreenController());
    final notifCountController = Get.isRegistered<PushNotifCountController>()
        ? Get.find<PushNotifCountController>()
        : Get.put(PushNotifCountController());

    return Scaffold(
      //backgroundColor: AppColors.darkBackground,
      backgroundColor: Get.isDarkMode
          ? AppColors.black
          : const Color(0xFFF9FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            toolbarHeight: 72.0,                 // Lock the toolbar height so the gradient is always visible
            backgroundColor: Colors.transparent, // Make solid background transparent
            elevation: 0,                        // Remove default shadow
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: 0.35), // Glowing top-left (No deprecation warning!)
                      context.theme.primaryColor,
                    ),
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: 0.10), // Smooth transitional middle
                      context.theme.primaryColor,
                    ),
                    Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.18), // Deep rich bottom-right (No deprecation warning!)
                      context.theme.primaryColor,
                    ),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            leading: Center( // Center horizontally and vertically inside the leading slot
              child: GestureDetector(
                onTap: () => ZoomDrawer.of(context)?.toggle(),
                child: Container(
                  height: 42, // Exactly matching the bell outer dimensions
                  width: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35), // Glowing glass-edge border
                      width: 1.0, // Ultra-thin outline
                    ),
                    color: Colors.white.withValues(alpha: 0.15), // Translucent backing
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.menu, // Always show the white hamburger menu icon
                      size: 20,    // Compact matching size
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                      () => Text(
                    '${'hi'.tr}, ${profileController.userName.value.split(' ')[0]}!',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.profile),
                  child: Text(
                    'view_profile'.tr,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0), // Elegant right margin
                child: Center( // Centers the circular button vertically in the AppBar
                  child: GestureDetector(
                    onTap: () async {
                      await Get.to(() => const NotificationScreen());
                      await notifCountController.fetchCount();
                    },
                    child: Container(
                      height: 42, // Perfect, compact outer dimensions
                      width: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35), // The delicate "glass-edge" reflection (35% opacity)
                          width: 1.0, // Ultra-thin, crisp outline
                        ),
                        color: Colors.white.withValues(alpha: 0.15), // Soft translucent white backing (15% opacity)
                      ),
                      child: Center(
                        child: Obx(() {
                          final count = notifCountController.unread.value;
                          final icon = const Icon(
                            Icons.notifications, // Solid, clean bell icon
                            size: 20,            // Compact premium size
                            color: AppColors.white,
                          );
                          if (count <= 0) return icon;
                          return Badge.count(
                            count: count,
                            backgroundColor: AppColors.accentOrange, // Standout, premium badge color
                            child: icon,
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Get.isDarkMode
                    ? context.theme.scaffoldBackgroundColor
                    : const Color(0xFFF9FAFC),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Menu Grid
                  _buildMenuGrid(context, menuController, homeController),
                  const SizedBox(height: 86),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(
      BuildContext context,
      app_menu.MenuController controller,
      HomeScreenController homeController,
      ) {
    return Obx(() {
      final _ = controller.localizedNames.length;
      if (controller.isLoading.value && controller.menuItems.isEmpty) {
        return HomeSimmerWidget();
      }

      // Filter out Dashboard
      final visibleItems = controller.menuItems
          .where((item) => item.componentName?.toLowerCase() != 'dashboard')
          .toList();

      if (visibleItems.isEmpty) {
        return SizedBox();
      }

      final List<Widget> groupWidgets = [];

      for (var item in visibleItems) {
        if (item.children == null || item.children!.isEmpty) {
          // Render standalone item individually under its own name
          final title = controller.getDisplayName(item);
          groupWidgets.add(_buildStandaloneGrid(context, [item], controller, title));
          // Add a line divider between category sections
          groupWidgets.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Divider(
                height: 1,
                thickness: 1,
                color: context.isDarkMode
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.grey.withValues(alpha: 0.15),
              ),
            ),
          );
        } else {
          final categoryName = item.componentName ?? '';
          final children = item.children!;
          final isExpanded = homeController.expandedCategories.contains(categoryName);

          List<MenuComponent> itemsToDisplay;
          bool showMoreButton = false;
          bool showLessButton = false;

          // If a section has more than 8 items, apply the 2-row grid limit (max 8 tiles)
          if (children.length > 8) {
            if (isExpanded) {
              itemsToDisplay = children;
              showLessButton = true;
            } else {
              itemsToDisplay = children.sublist(0, 7);
              showMoreButton = true;
            }
          } else {
            itemsToDisplay = children;
          }

          groupWidgets.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: context.theme.primaryColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          controller.getDisplayName(item),
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: context.isDarkMode ? AppColors.white : AppColors.grey900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Find the GridView.builder in _buildMenuGrid:
                  GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: (0.90 / (MediaQuery.maybeOf(context)?.textScaleFactor ?? 1.0)).clamp(0.6, 1.1),
                    ),
                    itemCount: itemsToDisplay.length + (showMoreButton || showLessButton ? 1 : 0),
                    itemBuilder: (context, childIndex) {
                      if (showMoreButton && childIndex == 7) {
                        return _buildExpandButton(
                          context: context,
                          label: 'more'.tr,
                          icon: Icons.keyboard_arrow_down,
                          onTap: () => homeController.expandedCategories.add(categoryName),
                        );
                      } else if (showLessButton && childIndex == itemsToDisplay.length) {
                        return _buildExpandButton(
                          context: context,
                          label: 'less'.tr,
                          icon: Icons.keyboard_arrow_up,
                          onTap: () => homeController.expandedCategories.remove(categoryName),
                        );
                      }

                      final child = itemsToDisplay[childIndex];
                      return _buildMenuCard(
                        context,
                        child,
                        controller,
                      );
                    },
                  ),

                  // Smoothly expanded inline sub-menu grid panel
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: (homeController.activeParentItem.value != null &&
                        children.any((c) => c.id == homeController.activeParentItem.value?.id))
                        ? Container(
                      width: double.infinity, // Forces the container to take the full width of the card
                      margin: const EdgeInsets.only(top: 16), // <--- ADD THIS LINE FOR SPACE
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      decoration: BoxDecoration(
                        color: context.theme.primaryColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.theme.primaryColor.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Dynamically calculate the exact width for 4 equal columns (with 8dp spacing in between)
                          final itemWidth = (constraints.maxWidth - 24) / 4;
                          return Wrap(
                            spacing: 8,       // Horizontal space between items
                            runSpacing: 12,   // Tight vertical space between rows (exactly 12dp)
                            children: homeController.activeParentItem.value!.children!.map((subItem) {
                              return SizedBox(
                                width: itemWidth,
                                child: _buildSubMenuCard(context, subItem, controller),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
          groupWidgets.add(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(
                height: 1,
                thickness: 1,
                color: context.isDarkMode
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.withValues(alpha: 0.15),
              ),
            ),
          );
        }
      }

      return ListView(
        padding: const EdgeInsets.only(top: 8),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: groupWidgets,
      );
    });
  }

  Color _getDynamicColor(String name, BuildContext context) {
    if (name.isEmpty) return context.theme.primaryColor;

    final List<Color> palette = [
      Colors.blue,
      Colors.teal,
      Colors.orange,
      Colors.indigo,
      Colors.pink,
      Colors.deepPurple,
      Colors.cyan,
      Colors.green,
      Colors.amber[700]!,
      Colors.redAccent,
    ];

    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash = name.codeUnitAt(i) + ((hash << 5) - hash);
    }

    final index = hash.abs() % palette.length;
    return palette[index];
  }

  Widget _buildSubMenuCard(
      BuildContext context,
      MenuComponent item,
      app_menu.MenuController controller,
      ) {
    final isDark = context.isDarkMode;
    final vibrantColor = _getDynamicColor(item.componentName ?? '', context);

    return InkWell(
      onTap: () => _handleMenuNavigation(
        (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty)
            ? item.mobileRouteLink
            : item.routeLink,
        context,
      ),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.grey.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Center(
              child: Icon(
                controller.getIcon(item.mobileIcon),
                size: 24,
                color: isDark ? Colors.white : vibrantColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            controller.getDisplayName(item),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 11,
              color: isDark ? AppColors.white : AppColors.grey700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandaloneGrid(
      BuildContext context,
      List<MenuComponent> items,
      app_menu.MenuController controller,
      String title, // <-- Added this parameter
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title shifted beautifully inward
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: context.theme.primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title, // <-- Changed from 'quick_actions'.tr to title
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: context.isDarkMode ? AppColors.white : AppColors.grey900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12, // Compact row-to-row spacing
              // Dynamically adjust height based on system font scale
              childAspectRatio: (0.82 / (MediaQuery.maybeOf(context)?.textScaleFactor ?? 1.0)).clamp(0.5, 1.0),
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return _buildMenuCard(
                context,
                items[index],
                controller,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
      BuildContext context,
      MenuComponent item,
      app_menu.MenuController controller,
      ) {
    final isDark = context.isDarkMode;
    final homeController = Get.find<HomeScreenController>();
    final isSelected = homeController.activeParentItem.value?.id == item.id;

    // 1. Dynamic category color
    final vibrantColor = _getDynamicColor(item.componentName ?? '', context);

    // 2. Select the base color: Global Theme color if open/selected, otherwise Category color
    final baseColor = isSelected ? context.theme.primaryColor : vibrantColor;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.grey.withValues(alpha: 0.15),
          width: 1.2,
        ),
        boxShadow: isDark
            ? []
            : const [
          BoxShadow(
            color: Color.fromRGBO(14, 30, 37, 0.12),
            offset: Offset(0, 2),
            blurRadius: 4,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Color.fromRGBO(14, 30, 37, 0.32),
            offset: Offset(0, 2),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (item.children != null && item.children!.isNotEmpty) {
              if (homeController.activeParentItem.value?.id == item.id) {
                homeController.activeParentItem.value = null;
              } else {
                homeController.activeParentItem.value = item;
              }
            } else {
              _handleMenuNavigation(
                (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty)
                    ? item.mobileRouteLink
                    : item.routeLink,
                context,
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: isDark
                        ? baseColor.withValues(alpha: 0.12)
                        : baseColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      controller.getIcon(item.mobileIcon),
                      size: 24,
                      color: isDark ? Colors.white : baseColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  controller.getDisplayName(item).isNotEmpty
                      ? controller.getDisplayName(item)
                      : 'unknown_menu'.tr,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 11,
                    color: isDark
                        ? AppColors.white
                        : (isSelected ? baseColor : AppColors.grey800),
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  void _handleMenuNavigation(
      String? routeLink,
      BuildContext context,
      ) {
    if (routeLink == null || routeLink.isEmpty) return;

    // 1. Navigate directly using the route from the backend database!
    Get.toNamed(routeLink);
  }
}





// UI Builder for the Main Action
Widget buildPrimaryButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
    ) {
  return Container(
    decoration: BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.35),
          blurRadius: 16,
          offset: const Offset(0, 8), // Soft bottom shadow
        ),
      ],
    ),
    child: ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 20),
        elevation: 0, // Disable default harsh elevation
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(icon, size: 26),
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

// ─── Auto-scrolling info banner ───────────────────────────────────────────────

class _BannerCarousel extends StatefulWidget {
  final List<({String hint, String title, IconData icon, Color color})> banners;

  const _BannerCarousel({required this.banners});

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  late final PageController _pageController;
  late final Timer _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_currentPage + 1) % widget.banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          // Slides
          PageView.builder(
            controller: _pageController,
            itemCount: widget.banners.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              final b = widget.banners[index];
              return _BannerSlide(
                hint: b.hint,
                title: b.title,
                icon: b.icon,
                accentColor: b.color,
              );
            },
          ),
          // Dot indicators at bottom-left
          Positioned(
            bottom: 10,
            left: 20,
            child: Row(
              children: List.generate(widget.banners.length, (i) {
                final active = i == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 6),
                  width: active ? 24 : 8,
                  height: 4,
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.white
                        : Colors.white.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerSlide extends StatelessWidget {
  final String hint;
  final String title;
  final IconData icon;
  final Color accentColor;

  const _BannerSlide({
    required this.hint,
    required this.title,
    required this.icon,
    required this.accentColor,
  });



  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(0),
      ),
      child: Stack(
        children: [
          // Decorative blurred circle on the right
          Positioned(
            right: -20,
            top: -8,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withOpacity(0.18),
              ),
            ),
          ),
          // Icon illustration on the right
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Icon(icon, size: 25, color: accentColor.withOpacity(0.85)),
          ),
          // Text content
          Padding(
            padding: const EdgeInsets.only(
              left: 20,
              top: 0,
              right: 90,
              bottom: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Text(
                //   hint,
                //   style: TextStyle(
                //     color: Colors.white.withOpacity(0.55),
                //     fontSize: 12,
                //     fontWeight: FontWeight.w400,
                //     letterSpacing: 0.3,
                //   ),
                // ),
                // const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class _DynamicNavigationBottomSheet extends StatefulWidget {
  final MenuComponent initialParent;
  final app_menu.MenuController controller;
  final Function(String?) onNavigate;
  const _DynamicNavigationBottomSheet({
    required this.initialParent,
    required this.controller,
    required this.onNavigate,
  });
  @override
  State<_DynamicNavigationBottomSheet> createState() =>
      _DynamicNavigationBottomSheetState();
}
class _DynamicNavigationBottomSheetState
    extends State<_DynamicNavigationBottomSheet> {
  // Keeps track of the nested levels the user navigates into
  late List<MenuComponent> _navigationStack;
  @override
  void initState() {
    super.initState();
    _navigationStack = [widget.initialParent];
  }
  void _push(MenuComponent item) {
    setState(() {
      _navigationStack.add(item);
    });
  }
  void _pop() {
    if (_navigationStack.length > 1) {
      setState(() {
        _navigationStack.removeLast();
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final currentItem = _navigationStack.last;
    final children = currentItem.children ?? [];
    final canGoBack = _navigationStack.length > 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? Colors.white.withValues(alpha: 0.15)
                    : AppColors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Dynamic Header with back arrow and title
          Row(
            children: [
              if (canGoBack)
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new,
                      color: context.theme.primaryColor, size: 20),
                  onPressed: _pop,
                )
              else
                const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.controller.getDisplayName(currentItem).isNotEmpty
                      ? widget.controller.getDisplayName(currentItem)
                      : 'menu'.tr,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 22, color: AppColors.grey),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          // Scrollable sub-items with animated transition on slide-in
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.15, 0.0), // Horizontal slide-in effect
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: ListView.separated(
                key: ValueKey<int>(_navigationStack.length), // Animates when navigation depth changes
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: children.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final child = children[index];
                  final hasSubItems = child.children != null && child.children!.isNotEmpty;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.theme.primaryColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        // Reads only mobileIcon, falls back to a single default circle if empty or unrecognized
                        widget.controller.getIcon(child.mobileIcon),
                        color: context.theme.primaryColor,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      widget.controller.getDisplayName(child),
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    trailing: Icon(
                      hasSubItems ? Icons.chevron_right : Icons.arrow_forward_rounded,
                      size: 20,
                      color: hasSubItems ? context.theme.primaryColor : AppColors.grey,
                    ),
                    onTap: () {
                      if (hasSubItems) {
                        _push(child); // Drill down to the next level
                      } else {
                        Get.back(); // Close bottom sheet
                        widget.onNavigate(
                          (child.mobileRouteLink != null && child.mobileRouteLink!.isNotEmpty)
                              ? child.mobileRouteLink
                              : child.routeLink,
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }


}

Widget _buildExpandButton({
  required BuildContext context,
  required String label,
  required IconData icon,
  required VoidCallback onTap,
}) {
  final isDark = context.isDarkMode;

  return Container(
    decoration: BoxDecoration(
      color: isDark
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : AppColors.grey.withValues(alpha: 0.15),
        width: 1.2,
      ),
      boxShadow: isDark
          ? []
          : [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? context.theme.primaryColor.withValues(alpha: 0.12)
                      : context.theme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 24,
                    color: isDark ? Colors.white : context.theme.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: isDark ? AppColors.white : AppColors.grey700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}