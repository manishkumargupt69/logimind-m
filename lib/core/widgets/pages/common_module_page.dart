import 'package:flutter/material.dart';
import '../navigation/common_module_app_bar.dart';

/// Standardized Page Shell for module listing and overview screens.
///
/// Encapsulates:
/// 1. [CommonModuleAppBar] with brand gradient, dynamic title/subtitle, back navigation,
///    and standard action icons (Search, Filter/Sort, Refresh).
/// 2. Self-managed collapsible search bar section that expands when search is toggled,
///    with optional [searchTrailing] widget. Can also be controlled externally via [isSearchOpen].
/// 3. Standardized Floating Action Button (FAB) for adding/creating records.
/// 4. SafeArea-wrapped body with optional expansion.
class CommonModulePage extends StatefulWidget {
  /// App bar primary title (e.g. 'On-Road Maintenance').
  final String? title;

  /// Custom title widget override. If provided, overrides [title].
  final Widget? titleWidget;

  /// Subtitle text (e.g. 'Total 7 records').
  final String? subtitle;

  /// Custom subtitle widget (e.g. reactive Obx text widget).
  final Widget? subtitleWidget;

  /// Custom leading widget for the AppBar.
  final Widget? leading;

  /// Whether to show the back button. Defaults to true.
  final bool showBackButton;

  /// Callback when back button is pressed.
  final VoidCallback? onBackPressed;

  /// Whether to show the search toggle button in AppBar. Defaults to true.
  final bool showSearch;

  /// Explicit control of search open/collapsed state.
  /// If null, [CommonModulePage] manages search visibility internally in its own state.
  final bool? isSearchOpen;

  /// Initial search visibility when [isSearchOpen] is not externally controlled. Defaults to false.
  final bool initialSearchOpen;

  /// Explicit highlight state for the search button (e.g. if query has text).
  /// If null, defaults to whether the search bar is currently open.
  final bool? isSearchActive;

  /// Callback when search toggle button is pressed. If null, [CommonModulePage]
  /// automatically toggles internal search visibility.
  final VoidCallback? onSearchToggle;

  /// Callback invoked when the search bar is collapsed (e.g. to clear query).
  final VoidCallback? onSearchClosed;

  /// The search input widget to render when search is open (e.g., [CommonSearchBar]).
  final Widget? searchBar;

  /// Optional widget displayed to the right of the search bar (e.g., selection action button).
  final Widget? searchTrailing;

  /// Padding around the search bar area. Defaults to `EdgeInsets.fromLTRB(16, 12, 16, 8)`.
  final EdgeInsetsGeometry searchPadding;

  /// Whether to show the filter/sort action button in AppBar. Defaults to false.
  final bool showFilterSort;

  /// Whether filter or non-default sorting is active (illuminates icon in amber). Defaults to false.
  final bool isFilterSortActive;

  /// Callback when filter/sort button is pressed.
  final VoidCallback? onFilterSortPressed;

  /// Tooltip for filter/sort button. Defaults to 'Filter & Sort'.
  final String filterSortTooltip;

  /// Icon for filter/sort button. Defaults to `Icons.filter_alt_rounded`.
  final IconData filterSortIcon;

  /// Whether to show the refresh button in AppBar. Defaults to false.
  final bool showRefresh;

  /// Callback when refresh button is pressed.
  final VoidCallback? onRefresh;

  /// Tooltip for refresh button. Defaults to 'Refresh'.
  final String refreshTooltip;

  /// Extra custom action widgets displayed in the AppBar.
  final List<Widget>? customAppBarActions;

  /// Complete override for AppBar. If provided, [CommonModuleAppBar] is replaced.
  final PreferredSizeWidget? appBar;

  /// Main content body of the screen.
  final Widget body;

  /// Whether to wrap [body] in an [Expanded] inside the root column. Defaults to true.
  final bool isBodyExpanded;

  /// Custom FloatingActionButton override.
  final Widget? floatingActionButton;

  /// Callback when standard '+' Add/Create FloatingActionButton is tapped.
  final VoidCallback? onAddPressed;

  /// Tooltip for standard FloatingActionButton. Defaults to 'Add'.
  final String addTooltip;

  /// Background color of the scaffold. Defaults to `Color(0xFFF8FAFC)`.
  final Color backgroundColor;

  /// Optional bottom navigation bar.
  final Widget? bottomNavigationBar;

  /// Optional drawer.
  final Widget? drawer;

  /// Optional bottom sheet.
  final Widget? bottomSheet;

  const CommonModulePage({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.subtitleWidget,
    this.leading,
    this.showBackButton = true,
    this.onBackPressed,
    this.showSearch = true,
    this.isSearchOpen,
    this.initialSearchOpen = false,
    this.isSearchActive,
    this.onSearchToggle,
    this.onSearchClosed,
    this.searchBar,
    this.searchTrailing,
    this.searchPadding = const EdgeInsets.fromLTRB(16, 12, 16, 8),
    this.showFilterSort = false,
    this.isFilterSortActive = false,
    this.onFilterSortPressed,
    this.filterSortTooltip = 'Filter & Sort',
    this.filterSortIcon = Icons.filter_alt_rounded,
    this.showRefresh = false,
    this.onRefresh,
    this.refreshTooltip = 'Refresh',
    this.customAppBarActions,
    this.appBar,
    required this.body,
    this.isBodyExpanded = true,
    this.floatingActionButton,
    this.onAddPressed,
    this.addTooltip = 'Add',
    this.backgroundColor = const Color(0xFFF8FAFC),
    this.bottomNavigationBar,
    this.drawer,
    this.bottomSheet,
  });

  @override
  State<CommonModulePage> createState() => _CommonModulePageState();
}

class _CommonModulePageState extends State<CommonModulePage> {
  late bool _internalSearchOpen;

  @override
  void initState() {
    super.initState();
    _internalSearchOpen = widget.initialSearchOpen;
  }

  bool get _isSearchOpen =>
      widget.isSearchOpen ?? (_internalSearchOpen || (widget.isSearchActive ?? false));

  void _handleSearchToggle() {
    if (widget.onSearchToggle != null) {
      widget.onSearchToggle!();
    } else {
      final wasOpen = _isSearchOpen;
      setState(() {
        _internalSearchOpen = !wasOpen;
      });
      if (wasOpen && widget.onSearchClosed != null) {
        widget.onSearchClosed!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOpen = _isSearchOpen;
    final isActive = widget.isSearchActive ?? isOpen;

    // Build AppBar
    final effectiveAppBar = widget.appBar ??
        CommonModuleAppBar(
          title: widget.title,
          titleWidget: widget.titleWidget,
          subtitle: widget.subtitle,
          subtitleWidget: widget.subtitleWidget,
          leading: widget.leading,
          showBackButton: widget.showBackButton,
          onBackPressed: widget.onBackPressed,
          showSearch: widget.showSearch,
          isSearchActive: isActive,
          onSearchToggle: _handleSearchToggle,
          showFilterSort: widget.showFilterSort,
          isFilterSortActive: widget.isFilterSortActive,
          onFilterSortPressed: widget.onFilterSortPressed,
          filterSortTooltip: widget.filterSortTooltip,
          filterSortIcon: widget.filterSortIcon,
          showRefresh: widget.showRefresh,
          onRefresh: widget.onRefresh,
          refreshTooltip: widget.refreshTooltip,
          customActions: widget.customAppBarActions,
        );

    // Build Floating Action Button
    Widget? effectiveFab = widget.floatingActionButton;
    if (effectiveFab == null && widget.onAddPressed != null) {
      effectiveFab = FloatingActionButton(
        onPressed: widget.onAddPressed,
        tooltip: widget.addTooltip,
        backgroundColor: theme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      );
    }

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: effectiveAppBar,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchArea(isOpen),
            if (widget.isBodyExpanded) Expanded(child: widget.body) else widget.body,
          ],
        ),
      ),
      floatingActionButton: effectiveFab,
      bottomNavigationBar: widget.bottomNavigationBar,
      drawer: widget.drawer,
      bottomSheet: widget.bottomSheet,
    );
  }

  Widget _buildSearchArea(bool isOpen) {
    final hasSearchBar = widget.searchBar != null && isOpen;
    final hasTrailing = widget.searchTrailing != null;

    if (!hasSearchBar && !hasTrailing) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: widget.searchPadding,
      child: Row(
        children: [
          if (hasSearchBar)
            Expanded(child: widget.searchBar!)
          else
            const Spacer(),
          if (hasTrailing) ...[
            if (hasSearchBar) const SizedBox(width: 12),
            widget.searchTrailing!,
          ],
        ],
      ),
    );
  }
}
