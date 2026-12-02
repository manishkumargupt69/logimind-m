import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Reusable AppBar for module listing screens across the application.
/// Provides brand gradient background, dual-line title/subtitle, back navigation,
/// and standardized action buttons (Search Toggle, Filter & Sort, Refresh).
class CommonModuleAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// App bar primary title text (e.g. 'On-Road Maintenance').
  final String? title;

  /// Custom title widget override. If provided, overrides [title].
  final Widget? titleWidget;

  /// Subtitle text (e.g. 'Total 7 records').
  final String? subtitle;

  /// Custom subtitle widget (e.g. reactive Obx text widget).
  final Widget? subtitleWidget;

  /// Custom leading widget. If null and [showBackButton] is true, defaults to back arrow.
  final Widget? leading;

  /// Whether to show the back button if [leading] is null. Defaults to true.
  final bool showBackButton;

  /// Callback when back button is pressed. Defaults to `Get.back()`.
  final VoidCallback? onBackPressed;

  /// Whether to show the search toggle button. Defaults to false.
  final bool showSearch;

  /// Whether search is open or has active query (highlights button in amber). Defaults to false.
  final bool isSearchActive;

  /// Callback when search toggle button is pressed.
  final VoidCallback? onSearchToggle;

  /// Tooltip for search button. Defaults to 'Search'.
  final String searchTooltip;

  /// Whether to show the filter/sort action button. Defaults to false.
  final bool showFilterSort;

  /// Whether filter or non-default sorting is active (highlights button in amber). Defaults to false.
  final bool isFilterSortActive;

  /// Callback when filter/sort button is pressed.
  final VoidCallback? onFilterSortPressed;

  /// Tooltip for filter/sort button. Defaults to 'Filter & Sort'.
  final String filterSortTooltip;

  /// Icon for filter/sort button. Defaults to `Icons.filter_alt_rounded`.
  final IconData filterSortIcon;

  /// Whether to show the refresh button. Defaults to false.
  final bool showRefresh;

  /// Callback when refresh button is pressed.
  final VoidCallback? onRefresh;

  /// Tooltip for refresh button. Defaults to 'Refresh'.
  final String refreshTooltip;

  /// Optional extra action widgets to display before standard action buttons.
  final List<Widget>? customActions;

  /// Complete override for AppBar actions. If provided, standard action buttons are ignored.
  final List<Widget>? actions;

  /// Optional bottom widget for tabs, etc.
  final PreferredSizeWidget? bottom;

  /// Center the title. Defaults to false.
  final bool centerTitle;

  /// Spacing around title. Defaults to 0.
  final double titleSpacing;

  /// Custom height for the toolbar. Defaults to `kToolbarHeight`.
  final double? toolbarHeight;

  /// Optional custom gradient override.
  final Gradient? gradient;

  const CommonModuleAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.subtitleWidget,
    this.leading,
    this.showBackButton = true,
    this.onBackPressed,
    this.showSearch = false,
    this.isSearchActive = false,
    this.onSearchToggle,
    this.searchTooltip = 'Search',
    this.showFilterSort = false,
    this.isFilterSortActive = false,
    this.onFilterSortPressed,
    this.filterSortTooltip = 'Filter & Sort',
    this.filterSortIcon = Icons.filter_alt_rounded,
    this.showRefresh = false,
    this.onRefresh,
    this.refreshTooltip = 'Refresh',
    this.customActions,
    this.actions,
    this.bottom,
    this.centerTitle = false,
    this.titleSpacing = 0,
    this.toolbarHeight,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Leading button
    Widget? leadingWidget = leading;
    if (leadingWidget == null && showBackButton) {
      leadingWidget = IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: onBackPressed ?? () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Get.back();
          }
        },
      );
    }

    // Title & Subtitle column
    Widget? titleContent;
    if (titleWidget != null) {
      titleContent = titleWidget;
    } else if (title != null) {
      final hasSubtitle = (subtitle != null && subtitle!.isNotEmpty) || subtitleWidget != null;
      if (hasSubtitle) {
        titleContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 18,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 1),
            subtitleWidget ??
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400,
                  ),
                ),
          ],
        );
      } else {
        titleContent = Text(
          title!,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
            letterSpacing: 0.2,
          ),
        );
      }
    }

    // Actions
    List<Widget>? finalActions = actions;
    if (finalActions == null) {
      final list = <Widget>[];

      // Custom extra actions
      if (customActions != null && customActions!.isNotEmpty) {
        list.addAll(customActions!);
      }

      // Search toggle button
      if (showSearch && onSearchToggle != null) {
        list.add(
          IconButton(
            icon: Icon(
              Icons.search,
              color: isSearchActive ? Colors.amber : Colors.white,
            ),
            tooltip: searchTooltip,
            onPressed: onSearchToggle,
          ),
        );
      }

      // Filter & Sort button
      if (showFilterSort && onFilterSortPressed != null) {
        list.add(
          IconButton(
            icon: Icon(
              filterSortIcon,
              color: isFilterSortActive ? Colors.amber : Colors.white,
            ),
            tooltip: filterSortTooltip,
            onPressed: onFilterSortPressed,
          ),
        );
      }

      // Refresh button
      if (showRefresh && onRefresh != null) {
        list.add(
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: refreshTooltip,
            onPressed: onRefresh,
          ),
        );
      }

      list.add(const SizedBox(width: 8));
      finalActions = list;
    }

    // Gradient background
    final effectiveGradient = gradient ??
        LinearGradient(
          colors: [
            Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
            Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
            Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      toolbarHeight: toolbarHeight,
      leading: leadingWidget,
      title: titleContent,
      actions: finalActions,
      bottom: bottom,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: effectiveGradient,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        (toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0.0),
      );
}
