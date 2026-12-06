import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:transportation/features/home/widgets/quick_action_tile.dart';
import 'package:transportation/features/menu/controllers/menu_controller.dart' as app_menu;
import 'package:transportation/features/menu/models/menu_response.dart';

/// Screen displaying sub-menu items (and their sub-sub-items) for a selected module.
/// All items are presented using the Quick Actions circular icon + label UI.
class SubMenuScreen extends StatefulWidget {
  final MenuComponent parentItem;

  const SubMenuScreen({
    super.key,
    required this.parentItem,
  });

  @override
  State<SubMenuScreen> createState() => _SubMenuScreenState();
}

class _SubMenuScreenState extends State<SubMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final RxString _searchQuery = ''.obs;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _searchQuery.value = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Flattens the hierarchy:
  /// - Directly includes sub-menus that do NOT have sub-sub-menus.
  /// - In case of a sub-menu that HAS sub-sub-menus, unpacks and shows its sub-sub-menu items directly.
  List<MenuComponent> _resolveDisplayItems(List<MenuComponent> rawChildren) {
    final List<MenuComponent> result = [];
    for (final item in rawChildren) {
      final hasSubSub = item.children != null && item.children!.isNotEmpty;
      if (!hasSubSub) {
        result.add(item);
      } else {
        for (final subSubItem in item.children!) {
          if (subSubItem.children != null && subSubItem.children!.isNotEmpty) {
            result.addAll(subSubItem.children!);
          } else {
            result.add(subSubItem);
          }
        }
      }
    }

    // Sort all items alphabetically (A-Z) by componentName
    result.sort((a, b) => (a.componentName ?? '')
        .trim()
        .toLowerCase()
        .compareTo((b.componentName ?? '').trim().toLowerCase()));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final menuController = Get.find<app_menu.MenuController>();
    final isDark = context.isDarkMode;
    final themePrimary = context.theme.primaryColor;
    final bgColor = isDark ? const Color(0xFF0F1218) : const Color(0xFFF4F6F9);

    final allSubItems = _resolveDisplayItems(widget.parentItem.children ?? []);
    final parentName = widget.parentItem.componentName ?? 'Menu';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: 64.0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleSpacing: 0,
        centerTitle: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), themePrimary),
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), themePrimary),
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), themePrimary),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              final _ = menuController.localizedNames.length;
              final displayParent = menuController.getDisplayName(widget.parentItem);
              return Text(
                displayParent.isNotEmpty ? displayParent : parentName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            }),
            const SizedBox(height: 1),
            Text(
              'options_count'.trParams({'count': '${allSubItems.length}'}),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // Optional Search Bar (if module has more than 4 items)
          if (allSubItems.length > 4)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B202B) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: isDark
                        ? []
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: Colors.grey.shade500,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: 'search_in_module'.trParams({
                              'name': menuController.getDisplayName(widget.parentItem).isNotEmpty
                                  ? menuController.getDisplayName(widget.parentItem)
                                  : parentName,
                            }),
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12.5,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      Obx(() {
                        if (_searchQuery.value.isNotEmpty) {
                          return GestureDetector(
                            onTap: () => _searchController.clear(),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(
                                Icons.close_rounded,
                                color: Colors.grey.shade600,
                                size: 18,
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
            ),

          // Sub-Menu Items Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, allSubItems.length > 4 ? 6 : 14, 16, 32),
              child: Obx(() {
                final _ = menuController.localizedNames.length;
                final query = _searchQuery.value;
                final filteredItems = query.isEmpty
                    ? allSubItems
                    : allSubItems
                        .where((item) =>
                            (item.componentName?.toLowerCase() ?? '').contains(query) ||
                            menuController.getDisplayName(item).toLowerCase().contains(query))
                        .toList();

                if (filteredItems.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.layers_clear_outlined,
                            size: 48,
                            color: isDark ? Colors.white30 : Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            query.isEmpty
                                ? 'no_sub_menu_items'.tr
                                : 'no_items_matching_query'.trParams({'query': query}),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF161B26) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF1F5F9),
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
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: filteredItems.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 104,
                    ),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      final itemName = item.componentName ?? '';
                      final displayName = menuController.getDisplayName(item);
                      final itemColor = MenuNavigationHelper.getDynamicColor(itemName, context);
                      final iconData = MenuNavigationHelper.getItemIcon(item, menuController);
                      final hasChildren = item.children != null && item.children!.isNotEmpty;

                      return QuickActionTile(
                        label: displayName.replaceAll('-', ' '),
                        icon: iconData,
                        color: itemColor,
                        onTap: () {
                          if (hasChildren) {
                            // Opens sub-sub menu items in another SubMenuScreen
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
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
