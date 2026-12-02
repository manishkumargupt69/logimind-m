import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:transportation/core/widgets/drawer/drawer_main/flutter_zoom_drawer.dart';
import 'package:transportation/features/gpsData/tracking/tracking_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../menu/menu_screen.dart';
import '../../home/home_screen.dart';
import '../../settings/setting_screen.dart';
import '../../settings/setting_controller.dart';
import 'package:transportation/features/aiModule/chatBot/views/chatbot_screen.dart';
import 'package:transportation/features/profile/views/profile_screen.dart';




class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> with SingleTickerProviderStateMixin {
  late int currentPage;
  late TabController tabController;
  final ZoomDrawerController _drawerController = ZoomDrawerController();
  late final SettingController settingController;
  final ScrollController settingsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    settingController = Get.find<SettingController>();

    currentPage = 0;
    tabController = TabController(length: 5, vsync: this); // <-- Changed from 3 to 5
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        setState(() {
          currentPage = tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    settingsScrollController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      currentPage = index;
    });
    tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;


    return ZoomDrawer(
        controller: _drawerController,
        menuScreen: const MenuScreen(),
        slideWidth: MediaQuery.of(context).size.width * 0.75, // Restricts width to standard 75%
        menuScreenWidth: MediaQuery.of(context).size.width * 0.75,

        // Custom Slide-Over Drawer Builder
        drawerStyleBuilder: (context, animationValue, slideWidth, menuScreen, mainScreen) {
          // Off-screen translation: Starts at -slideWidth (hidden to the left) and slides to 0.0
          final double menuTranslation = -slideWidth * (1.0 - animationValue);
          return Stack(
            children: [
              // 1. Stationary Main Screen (Background dashboard stays 100% still and centered!)
              mainScreen,
              // 2. Dim Overlay Scrim (Fades in over the background to dim it when drawer opens)
              if (animationValue > 0)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      _drawerController.close?.call(); // Closes drawer when clicking outside the menu
                    },
                    child: Container(
                      color: Colors.black.withValues(alpha: animationValue * 0.4), // Smooth dim overlay
                    ),
                  ),
                ),
              // 3. Slide-out Menu Screen Layer on top
              Transform.translate(
                offset: Offset(menuTranslation, 0.0),
                child: SizedBox(
                  width: slideWidth,
                  child: menuScreen,
                ),
              ),
            ],
          );
        },
        mainScreen: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          final bool? confirm = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Exit'),
                content: const Text('Are you sure you want to exit?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('cancel'.tr),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text('confirm'.tr),
                  ),
                ],
              );
            },
          );
          if (confirm == true) {
            await SystemNavigator.pop();
          }
        },
          child: Scaffold(
            extendBody: true,
            body: TabBarView(
              controller: tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                const HomeScreen(), // Index 0
                ChatBotScreen(
                  isInsideNavBar: true,
                  isParentKeyboardOpen: isKeyboardOpen,
                ), // Index 1
                const TrackingScreen(), // Index 2
                const ProfileScreen(), // Index 3
                SettingScreen(scrollController: settingsScrollController), // Index 4
              ],
            ),
            bottomNavigationBar: isKeyboardOpen
                ? const SizedBox.shrink()
                : SafeArea(
              child: Container(
                margin: const EdgeInsets.only(left: 24, right: 24, bottom: 20),
                height: 56, // <-- Reduced from 64 to 56
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E1E1E)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(28), // <-- Updated to 28
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.black.withValues(alpha: 0.08),
                    width: 1.0,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28), // <-- Updated to 28
                  child: NavigationBarTheme(
                    data: NavigationBarThemeData(
                      indicatorColor: Colors.transparent,
                      labelTextStyle: WidgetStateProperty.all(
                        const TextStyle(fontSize: 0, height: 0),
                      ),
                    ),
                    child: NavigationBar(
                      height: 56,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      selectedIndex: currentPage,
                      onDestinationSelected: _onItemTapped,
                      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                      destinations: [
                        // Index 0: Home
                        NavigationDestination(
                          icon: Icon(
                            Icons.grid_view_outlined,
                            color: isDark ? Colors.white70 : Colors.black54,
                            size: 24,
                          ),
                          selectedIcon: Icon(
                            Icons.grid_view_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          label: 'home'.tr,
                        ),
                        // Index 1: ChatBot
                        NavigationDestination(
                          icon: Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: isDark ? Colors.white70 : Colors.black54,
                            size: 24,
                          ),
                          selectedIcon: Icon(
                            Icons.chat_bubble_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          label: 'chat'.tr,
                        ),
                        // Index 2: Tracking
                        NavigationDestination(
                          icon: Icon(
                            Icons.track_changes_outlined,
                            color: isDark ? Colors.white70 : Colors.black54,
                            size: 24,
                          ),
                          selectedIcon: Icon(
                            Icons.track_changes,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          label: 'tracking'.tr,
                        ),
                        // Index 3: Profile
                        NavigationDestination(
                          icon: Icon(
                            Icons.person_outline_rounded,
                            color: isDark ? Colors.white70 : Colors.black54,
                            size: 24,
                          ),
                          selectedIcon: Icon(
                            Icons.person_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          label: 'profile'.tr,
                        ),
                        // Index 4: Setting
                        NavigationDestination(
                          icon: Icon(
                            Icons.settings_outlined,
                            color: isDark ? Colors.white70 : Colors.black54,
                            size: 24,
                          ),
                          selectedIcon: Icon(
                            Icons.settings_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          label: 'setting'.tr,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    );

  }
}
