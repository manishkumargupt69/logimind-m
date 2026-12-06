import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/drawer/drawer_main/flutter_zoom_drawer.dart';
import 'package:transportation/features/home/home_screen.dart';
import 'package:transportation/features/notification/notification_screen.dart';
import 'package:transportation/features/profile/controllers/profile_controller.dart';
import 'package:transportation/features/menu/controllers/menu_controller.dart'
    as app_menu;
import 'package:transportation/features/menu/models/menu_response.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/routes/app_routes.dart';
import 'package:transportation/features/home/widgets/quick_action_tile.dart';
import 'package:transportation/features/home/views/sub_menu_screen.dart';
import 'package:transportation/features/orderManagement/bookingRequest/repositories/booking_request_repository.dart';
import 'package:transportation/features/orderManagement/cnManagement/repositories/cn_repository.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/repositories/job_sheet_repository.dart';

class DashboardMetricsController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final totalTrips = 0.obs;
  final bookings = 0.obs;
  final totalCn = 0.obs;
  final jobSheets = 0.obs;
  final inTransit = 0.obs;
  final pending = 0.obs;
  final completed = 0.obs;


  final isLoading = false.obs;
  Worker? _menuWorker;
  bool _hasPendingRequest = false;

  @override
  void onInit() {
    super.onInit();
    _setupMenuListener();
    fetchMetrics();
  }

  void _setupMenuListener() {
    if (_menuWorker != null) return;
    if (Get.isRegistered<app_menu.MenuController>()) {
      final menuCtrl = Get.find<app_menu.MenuController>();
      _menuWorker = ever(menuCtrl.menuItems, (_) => fetchMetrics());
    }
  }

  @override
  void onClose() {
    _menuWorker?.dispose();
    super.onClose();
  }

  static bool hasTripsAccess(List<MenuComponent> menuItems) {
    for (final item in menuItems) {
      final name = (item.componentName ?? '').trim().toLowerCase();
      final route = (item.routeLink ?? '').trim().toLowerCase();
      final mobileRoute = (item.mobileRouteLink ?? '').trim().toLowerCase();

      final matchesTrips = name.contains('trip execution') ||
          name.contains('tripsheet') ||
          name == 'trip' ||
          name == 'trips' ||
          route.contains('tripexecution') ||
          route.contains('tripsheet') ||
          mobileRoute.contains('tripexecution') ||
          mobileRoute.contains('/trip') ||
          mobileRoute.contains('tripsheet');

      if (matchesTrips) return true;

      if (item.children != null && item.children!.isNotEmpty) {
        if (hasTripsAccess(item.children!)) return true;
      }
    }
    return false;
  }

  static bool hasBookingsAccess(List<MenuComponent> menuItems) {
    for (final item in menuItems) {
      final name = (item.componentName ?? '').trim().toLowerCase();
      final route = (item.routeLink ?? '').trim().toLowerCase();
      final mobileRoute = (item.mobileRouteLink ?? '').trim().toLowerCase();

      final matchesBooking = name.contains('booking') ||
          route.contains('bookingrequest') ||
          route.contains('/booking') ||
          mobileRoute.contains('bookingrequest') ||
          mobileRoute.contains('/booking');

      if (matchesBooking) return true;

      if (item.children != null && item.children!.isNotEmpty) {
        if (hasBookingsAccess(item.children!)) return true;
      }
    }
    return false;
  }

  static bool hasCnAccess(List<MenuComponent> menuItems) {
    for (final item in menuItems) {
      final name = (item.componentName ?? '').trim().toLowerCase();
      final route = (item.routeLink ?? '').trim().toLowerCase();
      final mobileRoute = (item.mobileRouteLink ?? '').trim().toLowerCase();

      final matchesCn = name.contains('cn management') ||
          name == 'cn' ||
          name.contains('consignment') ||
          route.contains('cnmanagement') ||
          route.contains('/cn') ||
          mobileRoute.contains('cnmanagement') ||
          mobileRoute.contains('/cn');

      if (matchesCn) return true;

      if (item.children != null && item.children!.isNotEmpty) {
        if (hasCnAccess(item.children!)) return true;
      }
    }
    return false;
  }

  static bool hasJobSheetAccess(List<MenuComponent> menuItems) {
    for (final item in menuItems) {
      final name = (item.componentName ?? '').trim().toLowerCase();
      final route = (item.routeLink ?? '').trim().toLowerCase();
      final mobileRoute = (item.mobileRouteLink ?? '').trim().toLowerCase();

      final isJobSheetName = name == 'jobsheet' ||
          name == 'job sheet' ||
          name == 'job-sheet' ||
          name.contains('jobsheet') ||
          name.contains('job sheet') ||
          name.contains('fleet maintenance');
      final isJobSheetRoute = route.contains('jobsheet') ||
          mobileRoute.contains('jobsheet');

      if (isJobSheetName || isJobSheetRoute) return true;

      if (item.children != null && item.children!.isNotEmpty) {
        if (hasJobSheetAccess(item.children!)) return true;
      }
    }
    return false;
  }

  static bool hasAccess(List<MenuComponent> menuItems, List<String> keywords) {
    for (final item in menuItems) {
      final name = (item.componentName ?? '').toLowerCase();
      final route = (item.routeLink ?? '').toLowerCase();
      final mobileRoute = (item.mobileRouteLink ?? '').toLowerCase();
      for (final kw in keywords) {
        final lowerKw = kw.toLowerCase();
        if (name.contains(lowerKw) || route.contains(lowerKw) || mobileRoute.contains(lowerKw)) {
          return true;
        }
      }
      if (item.children != null && item.children!.isNotEmpty) {
        if (hasAccess(item.children!, keywords)) {
          return true;
        }
      }
    }
    return false;
  }

  int _extractTotalRecords(dynamic res) {
    if (res is! Map) return 0;

    int? parseCount(dynamic val) {
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val.trim());
      return null;
    }

    // 1. Check top-level keys
    final rootTotal = parseCount(res['totalRecords']) ??
        parseCount(res['total']) ??
        parseCount(res['count']) ??
        parseCount(res['recordsTotal']);
    if (rootTotal != null) return rootTotal;

    // 2. Check data map keys
    final data = res['data'];
    if (data is Map) {
      final dataTotal = parseCount(data['totalRecords']) ??
          parseCount(data['total']) ??
          parseCount(data['count']) ??
          parseCount(data['recordsTotal']) ??
          parseCount(data['totalCount']);
      if (dataTotal != null) return dataTotal;

      if (data['data'] is List) {
        return (data['data'] as List).length;
      }
      if (data['records'] is List) {
        return (data['records'] as List).length;
      }
      if (data['items'] is List) {
        return (data['items'] as List).length;
      }
    } else if (data is List) {
      return data.length;
    }

    return 0;
  }

  Future<void> _fetchTrips() async {
    try {
      final res = await _api.postJson(Endpoints.searchTrip(), {
        'page': 1,
        'limit': 1,
      });
      int count = _extractTotalRecords(res);
      if (count == 0 && (res is! Map || res['status'] != 'success')) {
        final sheetRes = await _api.postJson(Endpoints.searchTripSheet(), {
          'page': 1,
          'limit': 1,
        });
        count = _extractTotalRecords(sheetRes);
      }
      totalTrips.value = count;
    } catch (e) {
      debugPrint('Error fetching trips count: $e');
    }
  }

  Future<void> _fetchBookings() async {
    try {
      // 1. First attempt: Direct API call to searchBooking with standard sorting
      final res = await _api.postJson(Endpoints.searchBooking(), {
        'page': 1,
        'limit': 1,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
      });
      int count = _extractTotalRecords(res);

      // 2. Fallback attempt: minimal payload without sortBy
      if (count == 0 && (res is! Map || res['status'] != 'success' || res['data'] == null)) {
        final resFallback = await _api.postJson(Endpoints.searchBooking(), {
          'page': 1,
          'limit': 1,
        });
        count = _extractTotalRecords(resFallback);
      }

      // 3. Fallback attempt: BookingRequestRepository
      if (count == 0) {
        final repoRes = await BookingRequestRepository().fetchBookingList(
          page: 1,
          limit: 1,
        );
        count = repoRes.totalRecords;
      }

      bookings.value = count;
    } catch (e) {
      debugPrint('Error fetching bookings count: $e');
      try {
        final repoRes = await BookingRequestRepository().fetchBookingList(
          page: 1,
          limit: 1,
        );
        if (repoRes.totalRecords > 0) {
          bookings.value = repoRes.totalRecords;
        }
      } catch (e2) {
        debugPrint('Secondary error fetching bookings count: $e2');
      }
    }
  }

  Future<void> _fetchTotalCn() async {
    try {
      // 1. Direct API call to searchGc
      final res = await _api.postJson(Endpoints.searchGc(), {
        'page': 1,
        'limit': 1,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
      });
      int count = _extractTotalRecords(res);

      // 2. Fallback attempt: minimal payload without sortBy
      if (count == 0 && (res is! Map || res['status'] != 'success' || res['data'] == null)) {
        final resFallback = await _api.postJson(Endpoints.searchGc(), {
          'page': 1,
          'limit': 1,
        });
        count = _extractTotalRecords(resFallback);
      }

      // 3. Fallback attempt: CnRepository
      if (count == 0) {
        final repoRes = await CnRepository().fetchCnList(
          page: 1,
          limit: 1,
        );
        count = repoRes.totalRecords;
      }

      totalCn.value = count;
    } catch (e) {
      debugPrint('Error fetching total CN count: $e');
      try {
        final repoRes = await CnRepository().fetchCnList(
          page: 1,
          limit: 1,
        );
        if (repoRes.totalRecords > 0) {
          totalCn.value = repoRes.totalRecords;
        }
      } catch (e2) {
        debugPrint('Secondary error fetching CN count: $e2');
      }
    }
  }

  Future<void> _fetchJobSheets() async {
    try {
      // 1. Direct API call to searchJobSheet
      final res = await _api.postJson(Endpoints.searchJobSheet(), {
        'page': 1,
        'limit': 1,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
      });
      int count = _extractTotalRecords(res);

      // 2. Fallback attempt: minimal payload without sortBy
      if (count == 0 && (res is! Map || res['status'] != 'success' || res['data'] == null)) {
        final resFallback = await _api.postJson(Endpoints.searchJobSheet(), {
          'page': 1,
          'limit': 1,
        });
        count = _extractTotalRecords(resFallback);
      }

      // 3. Fallback attempt: JobSheetRepository
      if (count == 0) {
        final repoRes = await JobSheetRepository().searchJobSheets(
          page: 1,
          limit: 1,
        );
        count = repoRes.totalRecords;
      }

      jobSheets.value = count;
    } catch (e) {
      debugPrint('Error fetching job sheets count: $e');
      try {
        final repoRes = await JobSheetRepository().searchJobSheets(
          page: 1,
          limit: 1,
        );
        if (repoRes.totalRecords > 0) {
          jobSheets.value = repoRes.totalRecords;
        }
      } catch (e2) {
        debugPrint('Secondary error fetching job sheets count: $e2');
      }
    }
  }

  Future<void> fetchMetrics() async {
    _setupMenuListener();

    final menuCtrl = Get.isRegistered<app_menu.MenuController>()
        ? Get.find<app_menu.MenuController>()
        : null;

    final items = menuCtrl?.menuItems ?? <MenuComponent>[];
    final isMenuLoading = menuCtrl?.isLoading.value ?? false;

    // If menu items are empty and not currently loading, reset to 0
    if (items.isEmpty && !isMenuLoading) {
      totalTrips.value = 0;
      bookings.value = 0;
      totalCn.value = 0;
      jobSheets.value = 0;
      return;
    }

    if (isLoading.value) {
      _hasPendingRequest = true;
      return;
    }

    try {
      isLoading.value = true;

      final futures = <Future<void>>[];
      if (items.isEmpty || hasTripsAccess(items)) {
        futures.add(_fetchTrips());
      } else {
        totalTrips.value = 0;
      }

      if (items.isEmpty || hasBookingsAccess(items)) {
        futures.add(_fetchBookings());
      } else {
        bookings.value = 0;
      }

      if (items.isEmpty || hasCnAccess(items)) {
        futures.add(_fetchTotalCn());
      } else {
        totalCn.value = 0;
      }

      if (items.isEmpty || hasJobSheetAccess(items)) {
        futures.add(_fetchJobSheets());
      } else {
        jobSheets.value = 0;
      }

      if (futures.isNotEmpty) {
        await Future.wait(futures);
      }
    } catch (e) {
      debugPrint('DashboardMetricsController error: $e');
    } finally {
      isLoading.value = false;
      if (_hasPendingRequest) {
        _hasPendingRequest = false;
        fetchMetrics();
      }
    }
  }
}

class _MetricItem {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String value;
  final String title;
  final VoidCallback? onTap;

  const _MetricItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    required this.title,
    this.onTap,
  });
}

class HomeDashboardContent extends StatefulWidget {
  const HomeDashboardContent({super.key});

  @override
  State<HomeDashboardContent> createState() => _HomeDashboardContentState();
}

class _HomeDashboardContentState extends State<HomeDashboardContent> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final RxString _searchQuery = ''.obs;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _searchQuery.value = _searchController.text;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  String _getUserDisplayName(
    ProfileController profileController,
    app_menu.MenuController menuController,
  ) {
    final name = profileController.userName.value.trim();
    if (name.isNotEmpty) {
      return name.split(' ')[0];
    }
    if (menuController.userName.value.trim().isNotEmpty) {
      return menuController.userName.value.trim().split(' ')[0];
    }
    return 'INNOLABS';
  }




  // Exact recursive search logic from MenuController for the Search Bar
  List<MenuComponent> _getSearchResults(
    String query,
    List<MenuComponent> menuItems,
    app_menu.MenuController menuController,
  ) {
    if (query.trim().isEmpty) return [];
    final results = <MenuComponent>[];
    _searchRecursive(menuItems, query.trim().toLowerCase(), results, menuController);
    return results;
  }

  void _searchRecursive(
    List<MenuComponent> items,
    String query,
    List<MenuComponent> results,
    app_menu.MenuController menuController,
  ) {
    for (var item in items) {
      final name = item.componentName?.toLowerCase() ?? '';
      final localized = menuController.getDisplayName(item).toLowerCase();
      final hasRoute = (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty) ||
          (item.routeLink != null && item.routeLink!.isNotEmpty);
      final hasChildren = item.children != null && item.children!.isNotEmpty;

      if ((name.contains(query) || localized.contains(query)) && hasRoute && !hasChildren) {
        results.add(item);
      }

      if (hasChildren) {
        _searchRecursive(item.children!, query, results, menuController);
      }
    }
  }

  bool _hasAnyMetricAccess(List<MenuComponent> items) {
    return DashboardMetricsController.hasTripsAccess(items) ||
        DashboardMetricsController.hasBookingsAccess(items) ||
        DashboardMetricsController.hasCnAccess(items) ||
        DashboardMetricsController.hasJobSheetAccess(items);
  }

  List<MenuComponent> _extractDynamicQuickActions(List<MenuComponent> items) {
    final List<MenuComponent> leaves = [];

    void collectLeaves(List<MenuComponent> list) {
      for (final item in list) {
        final name = (item.componentName ?? '').trim();
        if (name.isEmpty || name.toLowerCase() == 'dashboard') continue;

        final hasChildren = item.children != null && item.children!.isNotEmpty;
        if (hasChildren) {
          collectLeaves(item.children!);
        } else {
          leaves.add(item);
        }
      }
    }

    collectLeaves(items);
    return leaves;
  }

  Widget _buildNoModulesEmptyState(
    BuildContext context,
    bool isDark,
    app_menu.MenuController menuController,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B26) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F5F9),
          width: 1,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2563EB).withValues(alpha: 0.15)
                  : const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.dashboard_customize_outlined,
                color: Color(0xFF2563EB),
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'no_modules_assigned'.tr,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'no_modules_assigned_desc'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white54 : const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () {
              menuController.fetchMenu();
            },
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text('refresh'.tr),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              side: const BorderSide(color: Color(0xFF2563EB)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainMenuCategories(
    BuildContext context,
    bool isDark,
    List<MenuComponent> categories,
    app_menu.MenuController menuController,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B26) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F5F9),
          width: 1,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.grid_view_rounded,
                    color: Color(0xFF2563EB),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'menu_items'.tr,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              Text(
                'modules_count'.trParams({'count': '${categories.length}'}),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 104,
            ),
            itemBuilder: (context, index) {
              final item = categories[index];
              final itemName = item.componentName ?? '';
              final displayName = menuController.getDisplayName(item);
              final itemColor = MenuNavigationHelper.getDynamicColor(itemName, context);
              final iconData = MenuNavigationHelper.getItemIcon(item, menuController);
              final hasChildren = item.children != null && item.children!.isNotEmpty;

              return QuickActionTile(
                label: displayName,
                icon: iconData,
                color: itemColor,
                onTap: () {
                  if (hasChildren) {
                    Get.to(() => SubMenuScreen(parentItem: item));
                  } else {
                    MenuNavigationHelper.handleNavigation(
                      item.mobileRouteLink ?? item.routeLink,
                      itemName,
                      context,
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileController>();
    final menuController = Get.find<app_menu.MenuController>();
    final notifCountController = Get.isRegistered<PushNotifCountController>()
        ? Get.find<PushNotifCountController>()
        : Get.put(PushNotifCountController());
    final metricsController = Get.isRegistered<DashboardMetricsController>()
        ? Get.find<DashboardMetricsController>()
        : Get.put(DashboardMetricsController());

    final isDark = context.isDarkMode;
    final bgColor = isDark ? const Color(0xFF0F1218) : const Color(0xFFF4F6F9);

    return Scaffold(
      backgroundColor: bgColor,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            notifCountController.fetchCount(),
            menuController.fetchMenu(),
            metricsController.fetchMetrics(),
          ]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: _buildThemedHeader(
                context,
                profileController,
                menuController,
                notifCountController,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Obx(() {
                  final _ = menuController.localizedNames.length;
                  if (menuController.isLoading.value && menuController.menuItems.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 60),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  // Filter out 'Dashboard' item and sort alphabetically (A-Z)
                  final categories = menuController.menuItems
                      .where((item) => (item.componentName?.toLowerCase() != 'dashboard'))
                      .toList()
                    ..sort((a, b) => (a.componentName ?? '')
                        .toLowerCase()
                        .compareTo((b.componentName ?? '').toLowerCase()));

                  if (categories.isEmpty) {
                    return _buildNoModulesEmptyState(context, isDark, menuController);
                  }

                  final dynamicQuickActions = _extractDynamicQuickActions(menuController.menuItems);
                  final hasMetrics = _hasAnyMetricAccess(menuController.menuItems);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasMetrics) ...[
                        const SizedBox(height: 14),
                        _buildMetricCardsRow(context, metricsController, menuController),
                        if (dynamicQuickActions.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _buildQuickActions(context, menuController),
                        ],
                      ],
                      const SizedBox(height: 14),
                      _buildMainMenuCategories(context, isDark, categories, menuController),
                      const SizedBox(height: 110),
                    ],
                  );
                }),
              ),
            ),
          ],
      ),
    ),
  );
}

  Widget _buildThemedHeader(
    BuildContext context,
    ProfileController profileController,
    app_menu.MenuController menuController,
    PushNotifCountController notifCountController,
  ) {
    final themePrimary = context.theme.primaryColor;
    final topPadding = MediaQuery.of(context).padding.top;
    final isDark = context.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(Colors.black.withValues(alpha: 0.15), themePrimary),
            themePrimary,
            Color.alphaBlend(Colors.black.withValues(alpha: 0.25), themePrimary),
          ],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(26),
        ),
        boxShadow: [
          BoxShadow(
            color: themePrimary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: topPadding + 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => ZoomDrawer.of(context)?.toggle(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        final displayName = _getUserDisplayName(profileController, menuController);
                        return Text(
                          '${'hi'.tr}, $displayName!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      }),
                      const SizedBox(height: 2),
                      Text(
                        'welcome_back'.tr,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                // Notification Bell with Red Badge
                GestureDetector(
                  onTap: () async {
                    await Get.to(() => const NotificationScreen());
                    await notifCountController.fetchCount();
                  },
                  child: Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Obx(() {
                        final count = notifCountController.unread.value;
                        return Badge(
                          isLabelVisible: count > 0,
                          label: Text(
                            '$count',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: const Color(0xFFEF4444),
                          child: const Icon(
                            Icons.notifications_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Avatar with Green Online Indicator
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.profile),
                  child: Obx(() {
                    final hasImage = profileController.profileImage.value != null;
                    final imagePath = menuController.profileImagePath.value;
                    final hasStoredImage = imagePath != null && File(imagePath).existsSync();

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 44,
                          width: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            color: Colors.white.withValues(alpha: 0.2),
                            image: hasImage
                                ? DecorationImage(
                                    image: FileImage(profileController.profileImage.value!),
                                    fit: BoxFit.cover,
                                  )
                                : (hasStoredImage
                                    ? DecorationImage(
                                        image: FileImage(File(imagePath)),
                                        fit: BoxFit.cover,
                                      )
                                    : null),
                          ),
                          child: (hasImage || hasStoredImage)
                              ? null
                              : const Center(
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                        ),
                        // Online indicator dot
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 11,
                            width: 11,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ─── SEARCH BAR CONTAINER (Kept as requested) ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade500,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'search_home_hint'.tr,
                        hintStyle: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  Obx(() {
                    if (_searchQuery.value.isNotEmpty) {
                      return GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _searchFocusNode.unfocus();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            Icons.close_rounded,
                            color: Colors.grey.shade600,
                            size: 20,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),
          ),

          // ─── SEARCH RESULTS DROPDOWN ───
          Obx(() {
            final _ = menuController.localizedNames.length;
            if (_searchQuery.value.trim().isEmpty) {
              return const SizedBox(height: 18);
            }

            final results = _getSearchResults(_searchQuery.value, menuController.menuItems, menuController);

            return Container(
              margin: const EdgeInsets.only(top: 10, left: 16, right: 16, bottom: 16),
              constraints: const BoxConstraints(maxHeight: 280),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B202B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: results.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 22, color: Colors.grey.shade400),
                            const SizedBox(width: 8),
                            Text(
                              'no_matching_menu_items'.tr,
                              style: TextStyle(
                                color: isDark ? Colors.white60 : Colors.grey.shade600,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        itemCount: results.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF1F5F9),
                        ),
                        itemBuilder: (context, index) {
                          final item = results[index];
                          final iconData = menuController.getIcon(item.mobileIcon ?? item.icon);

                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                            leading: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: themePrimary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                iconData,
                                size: 18,
                                color: themePrimary,
                              ),
                            ),
                            title: Text(
                              menuController.getDisplayName(item),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: isDark ? Colors.white38 : Colors.grey.shade400,
                            ),
                            onTap: () {
                              final targetRoute = (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty)
                                  ? item.mobileRouteLink!
                                  : (item.routeLink ?? '');

                              if (targetRoute.isNotEmpty) {
                                _searchController.clear();
                                _searchQuery.value = '';
                                _searchFocusNode.unfocus();
                                Get.toNamed(targetRoute);
                              }
                            },
                          );
                        },
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── TOP KPI METRICS (Dynamically filtered by user permissions) ───
  Widget _buildMetricCardsRow(
    BuildContext context,
    DashboardMetricsController metricsController,
    app_menu.MenuController menuController,
  ) {
    final isDark = context.isDarkMode;
    final cardBg = isDark ? const Color(0xFF1B202B) : Colors.white;

    return Obx(() {
      final items = menuController.menuItems;
      if (items.isEmpty) {
        return const SizedBox.shrink();
      }

      final isLoading = metricsController.isLoading.value;
      final total = isLoading ? '-' : '${metricsController.totalTrips.value}';
      final bookings = isLoading ? '-' : '${metricsController.bookings.value}';
      final totalCn = isLoading ? '-' : '${metricsController.totalCn.value}';
      final jobSheets = isLoading ? '-' : '${metricsController.jobSheets.value}';

      final metrics = <_MetricItem>[];

      if (DashboardMetricsController.hasTripsAccess(items)) {
        metrics.add(
          _MetricItem(
            icon: Icons.local_shipping_rounded,
            iconColor: const Color(0xFF2563EB),
            iconBg: const Color(0xFFEBF3FF),
            value: total,
            title: 'trips'.tr,
            onTap: () async {
              try {
                await Get.toNamed(AppRoutes.tripExecution);
              } catch (_) {
                try {
                  await Get.toNamed(AppRoutes.tripSheet);
                } catch (_) {}
              }
              metricsController.fetchMetrics();
            },
          ),
        );
      }

      if (DashboardMetricsController.hasBookingsAccess(items)) {
        metrics.add(
          _MetricItem(
            icon: Icons.assignment_outlined,
            iconColor: const Color(0xFFF97316),
            iconBg: const Color(0xFFFFF4E8),
            value: bookings,
            title: 'bookings'.tr,
            onTap: () async {
              try {
                await Get.toNamed(AppRoutes.bookingRequest);
              } catch (_) {}
              metricsController.fetchMetrics();
            },
          ),
        );
      }

      if (DashboardMetricsController.hasCnAccess(items)) {
        metrics.add(
          _MetricItem(
            icon: Icons.receipt_long_outlined,
            iconColor: const Color(0xFFEF4444),
            iconBg: const Color(0xFFFFECEB),
            value: totalCn,
            title: 'cns'.tr,
            onTap: () async {
              try {
                await Get.toNamed(AppRoutes.cnManagement);
              } catch (_) {}
              metricsController.fetchMetrics();
            },
          ),
        );
      }

      if (DashboardMetricsController.hasJobSheetAccess(items)) {
        metrics.add(
          _MetricItem(
            icon: Icons.build_circle_outlined,
            iconColor: const Color(0xFF10B981),
            iconBg: const Color(0xFFEAF8F0),
            value: jobSheets,
            title: 'job_sheets'.tr,
            onTap: () async {
              try {
                await Get.toNamed(AppRoutes.jobSheet);
              } catch (_) {}
              metricsController.fetchMetrics();
            },
          ),
        );
      }

      if (metrics.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE2E8F0),
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: List.generate(metrics.length * 2 - 1, (index) {
            if (index.isOdd) {
              return Container(
                width: 1,
                height: 48,
                color: isDark ? Colors.white.withValues(alpha: 0.07) : const Color(0xFFF1F5F9),
              );
            }

            final m = metrics[index ~/ 2];
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: m.onTap,
                child: Column(
                  children: [
                    Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        color: m.iconBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Icon(
                          m.icon,
                          color: m.iconColor,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      m.value,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      m.title,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );
    });
  }

  // ─── QUICK ACTIONS (Dynamically extracted from accessible menu items) ───
  Widget _buildQuickActions(BuildContext context, app_menu.MenuController menuController) {
    final isDark = context.isDarkMode;

    return Obx(() {
      final _ = menuController.localizedNames.length;
      final dynamicActions = _extractDynamicQuickActions(menuController.menuItems)
          .take(4)
          .toList();

      if (dynamicActions.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161B26) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F5F9),
            width: 1,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'quick_actions'.tr,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                Text(
                  'actions_count'.trParams({'count': '${dynamicActions.length}'}),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: dynamicActions.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final itemName = item.componentName ?? '';
                final displayName = menuController.getDisplayName(item);
                final itemColor = MenuNavigationHelper.getDynamicColor(itemName, context);
                final itemIcon = MenuNavigationHelper.getItemIcon(item, menuController);

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: idx == 0 ? 0 : 5,
                      right: idx == dynamicActions.length - 1 ? 0 : 5,
                    ),
                    child: SizedBox(
                      height: 104,
                      child: QuickActionTile(
                        label: displayName,
                        icon: itemIcon,
                        color: itemColor,
                        onTap: () {
                          if (item.children != null && item.children!.isNotEmpty) {
                            Get.to(() => SubMenuScreen(parentItem: item));
                          } else {
                            MenuNavigationHelper.handleNavigation(
                              item.mobileRouteLink ?? item.routeLink,
                              itemName,
                              context,
                            );
                          }
                        },
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }

}
