import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/material_icon_lookup.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/menu/models/menu_response.dart';
import 'package:transportation/core/models/user_data.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/utils/language_refresh_actions.dart';

class RoleOption {
  final String roleName;
  final String roleId;
  final String companyName;
  final String companyId;
  final String? branchName;
  final String? branchId;

  RoleOption({
    required this.roleName,
    required this.roleId,
    required this.companyName,
    required this.companyId,
    this.branchName,
    this.branchId,
  });
}



class MenuController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // 1. ADD THIS MAP HERE (Inside MenuController class, at the top)
  static const Map<String, IconData> _legacyIconsMap = {
    'pi pi-cog': Icons.settings,
    'pi pi-bolt': Icons.flash_on,
    'pi pi-user': Icons.person,
    'pi pi-key': Icons.vpn_key,
    'pi pi-id-card': Icons.badge,
    'pi pi-list': Icons.list,
    'pi pi-ticket': Icons.confirmation_number,
    'pi pi-home': Icons.home,
    'pi pi-search': Icons.search,
    'pi pi-calendar': Icons.calendar_today,
    'pi pi-database': Icons.storage,
    'pi pi-server': Icons.dns,
    'pi pi-folder': Icons.folder,
    'pi pi-sitemap': Icons.alt_route,
    'pi pi-map-marker': Icons.location_on,
    'pi pi-compass': Icons.explore,
    'pi pi-sliders-h': Icons.tune,
    'pi pi-wrench': Icons.build,
    'pi pi-box': Icons.inventory_2,
    'pi pi-shopping-bag': Icons.shopping_bag,
    'pi pi-clone': Icons.copy_all,
    'pi pi-building': Icons.business,
    'pi pi-briefcase': Icons.work,
    'pi pi-users': Icons.people,
    'pi pi-history': Icons.history,
    'pi pi-check': Icons.transform,
    'pi pi-file-edit': Icons.rate_review,
    'pi pi-bell': Icons.notifications,
    'pi pi-truck': Icons.local_shipping,
    'pi pi-car': Icons.directions_car,
    'pi pi-money-bill': Icons.attach_money,
    'pi pi-dollar': Icons.monetization_on,
    'pi pi-credit-card': Icons.credit_card,
    'pi pi-wallet': Icons.account_balance_wallet,
    'pi pi-calculator': Icons.calculate,
    'pi pi-book': Icons.book,
    'pi pi-pencil': Icons.edit,
    'pi pi-file': Icons.description,
    'pi pi-map': Icons.map,
    'pi pi-refresh': Icons.refresh,
    'pi pi-envelope': Icons.mail,
    'pi pi-download': Icons.download,
    'pi pi-arrow-down-left': Icons.call_received,
    'pi pi-upload': Icons.upload,
    'pi pi-arrow-up-right': Icons.call_made,
    'pi-id-card': Icons.card_travel,
  };

  // Observable list of menu items
  final RxList<MenuComponent> menuItems = <MenuComponent>[].obs;
  // Localized menu display names keyed by component id ({id: translatedName})
  final RxMap<String, String> localizedNames = <String, String>{}.obs;

  /// Returns the localized display label for [item] from backend localizedNames,
  /// falling back to its [MenuComponent.componentName].
  String getDisplayName(MenuComponent item) {
    final id = item.id;
    if (id != null && id.isNotEmpty) {
      final translated = localizedNames[id];
      if (translated != null && translated.trim().isNotEmpty) {
        return translated;
      }
    }
    return item.componentName ?? '';
  }
  final RxBool isLoading = false.obs;
  // Search controller and query state
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString userRole = ''.obs;
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final Rx<String?> profileImagePath = Rx<String?>(null);
  final RxList<RoleOption> availableRoles = <RoleOption>[].obs;

  UserData? _userData; // Keep reference to full user data

  @override
  void onInit() {
    super.onInit();
    _loadFromStorage();
    _loadInitialMenu();
    loadProfileImage();
    // Listen to changes in the search input and update search query
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // Filtered menu items recursively (returns only leaf nodes with valid routes matching the query)
  List<MenuComponent> get filteredMenuItems {
    if (searchQuery.value.isEmpty) {
      return menuItems;
    }
    final results = <MenuComponent>[];
    _searchRecursive(menuItems, searchQuery.value.toLowerCase(), results);
    return results;
  }

  void _searchRecursive(List<MenuComponent> items, String query, List<MenuComponent> results) {
    for (var item in items) {
      final name = item.componentName?.toLowerCase() ?? '';
      final localized = getDisplayName(item).toLowerCase();
      final hasRoute = (item.mobileRouteLink != null && item.mobileRouteLink!.isNotEmpty) ||
          (item.routeLink != null && item.routeLink!.isNotEmpty);
      final hasChildren = item.children != null && item.children!.isNotEmpty;

      // Only add to search results if it is a clickable leaf page (has route and NO children)
      if ((name.contains(query) || localized.contains(query)) && hasRoute && !hasChildren) {
        results.add(item);
      }

      // Continue searching inside sub-menus recursively
      if (hasChildren) {
        _searchRecursive(item.children!, query, results);
      }
    }
  }

  Future<void> loadProfileImage() async {
    final path = await StorageHelper.getProfileImage();
    profileImagePath.value = path;
  }

  Future<void> _loadFromStorage() async {
    final savedLang = await StorageHelper.getLanguage() ?? 'en';
    final cachedNames = await StorageHelper.getLocalizedMenuNames(savedLang);
    if (cachedNames.isNotEmpty) {
      localizedNames.assignAll(cachedNames);
    } else if (savedLang == 'en') {
      localizedNames.clear();
    }

    final savedMenu = await StorageHelper.getRoleComponent();
    if (savedMenu.isNotEmpty) {
      menuItems.assignAll(savedMenu);
    }
  }

  Future<void> fetchMenu() async {
    await _loadInitialMenu();
  }

  Future<void> _loadInitialMenu() async {
    _userData = await StorageHelper.getUserData();
    if (_userData != null) {
      userName.value = _userData!.name ?? 'User';
      userEmail.value = _userData!.email ?? '';

      // Populate available roles with company context
      if (_userData!.userCompany != null) {
        final options = <RoleOption>[];
        for (var company in _userData!.userCompany!) {
          if (company.userRole != null) {
            for (var role in company.userRole!) {
              // Use default branch or fallback to first branch as default if available
              String? bName;
              String? bId;
              if (company.userBranch != null && company.userBranch!.isNotEmpty) {
                final defBranchId = _userData!.defaultBranchId ?? company.defaultBranchId;
                final selectedBranchObj = company.userBranch!.firstWhereOrNull(
                      (b) => b.branchId == defBranchId,
                ) ?? company.userBranch!.first;

                bName = selectedBranchObj.branch?.branchName;
                bId = selectedBranchObj.branchId;
              }

              options.add(RoleOption(
                roleName: role.role?.roleName ?? 'Unknown',
                roleId: role.roleId ?? '',
                companyName: company.company?.name ?? 'Unknown Company',
                companyId: company.companyId ?? '',
                branchName: bName,
                branchId: bId,
              ));
            }
          }
        }
        availableRoles.assignAll(options);
      }
    }

    final roleId = await StorageHelper.getSelectedRoleId();
    if (roleId != null && roleId.isNotEmpty) {
      await switchRole(roleId);
    } else {
      // Try to select the first available role if any
      if (availableRoles.isNotEmpty) {
        await switchRole(availableRoles.first.roleId);
      } else {
        showCommonDialog(
          title: 'Notice',
          message: 'No role selected. Please login again.',
          isError: true,
        );
      }
    }
  }

  // Method to switch role and update menu
  Future<void> switchRole(String roleId) async {
    try {
      isLoading.value = true;

      // Find the selected role option to update context
      final selectedOption = availableRoles.firstWhereOrNull((r) => r.roleId == roleId);

      if (selectedOption != null) {
        // Update local storage with new selection
        await StorageHelper.saveSelectedRoleId(roleId);
        await StorageHelper.saveSelectedRole(selectedOption.roleName);
        await StorageHelper.saveSelectedCompany(selectedOption.companyName);
        await StorageHelper.saveSelectedCompanyId(selectedOption.companyId);
        // Check if the currently selected branch is valid for this company
        final currentBranchId = await StorageHelper.getSelectedBranchId();
        final currentBranchName = await StorageHelper.getSelectedBranch();

        bool isCurrentBranchValid = false;
        if (currentBranchId != null && currentBranchId.isNotEmpty && _userData?.userCompany != null) {
          final targetCompany = _userData!.userCompany!.firstWhereOrNull(
                (c) => c.companyId == selectedOption.companyId,
          );
          if (targetCompany?.userBranch != null) {
            isCurrentBranchValid = targetCompany!.userBranch!.any(
                  (b) => b.branchId == currentBranchId,
            );
          }
        }

        if (isCurrentBranchValid) {
          // Keep current branch selection
          if (currentBranchName != null) {
            await StorageHelper.saveSelectedBranch(currentBranchName);
          }
          await StorageHelper.saveSelectedBranchId(currentBranchId!);
        } else {
          // Otherwise fallback to default / first branch of the selected role
          if (selectedOption.branchName != null) {
            await StorageHelper.saveSelectedBranch(selectedOption.branchName!);
            await StorageHelper.saveSelectedBranchId(selectedOption.branchId ?? '');
          }
        }
      }

      final response = await _apiService.postJson(
        Endpoints.switchRole(),
        {'roleId': roleId},
      );
      log('Switch Role Response: $response');

      if (response['status'] == 'success') {
        final menuResponse = MenuResponse.fromJson(response);
        if (menuResponse.data?.roleComponent != null) {
          // Sort items by orderNo
          final items = menuResponse.data!.roleComponent!;
          items.sort((a, b) => (a.orderNo ?? 0).compareTo(b.orderNo ?? 0));

          await StorageHelper.saveRoleComponent(items);
          menuItems.assignAll(items);
          userRole.value = menuResponse.data?.roleName ?? '';

          // Ensure role name is synced if API returns something different
          if (userRole.value.isNotEmpty) {
            await StorageHelper.saveSelectedRole(userRole.value);
          }

          // Sync localized menu labels & uiLabels for active language without blocking role switch
          final savedLang = await StorageHelper.getLanguage() ?? 'en';
          LanguageRefreshActions.refresh(savedLang);
        }
      } else {
        showCommonDialog(
          title: 'Error',
          message: response['message'] ?? 'Failed to switch role',
          isError: true,
        );
      }
    } catch (e) {
      print('Error switching role: $e');
      // Fallback (omitted for brevity, keeping existing logic if needed)
    } finally {
      isLoading.value = false;
    }
  }


  IconData getIcon(String? iconString) {
    if (iconString == null || iconString.isEmpty) return Icons.circle_outlined;

    // 1. Check our Material Icons Map (Handles names like 'how_to_reg', 'pending')
    final mappedIcon = MaterialIconLookup.lookup(iconString);
    if (mappedIcon != Icons.circle_outlined) return mappedIcon;

    // 2. Check Legacy PrimeIcons Map (for backward compatibility)
    if (_legacyIconsMap.containsKey(iconString)) {
      return _legacyIconsMap[iconString]!;
    }

    // 3. Simple text-matching fallback
    final lowerCaseString = iconString.toLowerCase();
    if (lowerCaseString.contains('user')) return Icons.person;
    if (lowerCaseString.contains('cog') || lowerCaseString.contains('setting')) return Icons.settings;
    if (lowerCaseString.contains('home')) return Icons.home;

    return Icons.circle_outlined;
  }


}


