import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../mixins/pagination_mixin.dart';

/// Standard, reusable paginated list view widget.
///
/// Designed to eliminate boilerplate across module listing screens by encapsulating:
/// - Reactive Obx observation of [PaginationMixin] state.
/// - Scroll threshold detection via [NotificationListener<ScrollNotification>] (auto loads next page).
/// - Pull-to-refresh integration via [RefreshIndicator].
/// - Initial loading spinner or custom [loadingWidget].
/// - Configurable empty and error state with retry action.
/// - Bottom loading-more spinner when requesting subsequent pages.
/// - End-of-list record count indicator (`Showing X of Y records`).
class CommonPagedListView<T> extends StatelessWidget {
  /// Optional controller implementing [PaginationMixin].
  /// When provided, reactive state ([items], [isLoading], [isLoadingMore],
  /// [hasMore], [totalRecords], [errorMessage]) and callbacks ([onRefresh], [onLoadMore])
  /// are automatically bound.
  final PaginationMixin<T>? controller;

  /// Custom list of items. If provided, overrides [controller.items].
  /// Useful when items are pre-filtered or transformed (e.g. `controller.filteredList`).
  final List<T>? items;

  /// Builder for each list item.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Separator between list items. Defaults to `const SizedBox(height: 12)`.
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  /// Padding around the list. Defaults to `EdgeInsets.fromLTRB(16, 8, 16, 80)`.
  final EdgeInsetsGeometry? padding;

  /// Callback for pull-to-refresh. Overrides [controller.refreshList] if provided.
  final Future<void> Function()? onRefresh;

  /// Callback to load the next page. Overrides [controller.loadMore] if provided.
  final VoidCallback? onLoadMore;

  /// Whether the initial page is loading. Overrides [controller.isLoading.value].
  final bool? isLoading;

  /// Whether subsequent page is loading. Overrides [controller.isLoadingMore.value].
  final bool? isLoadingMore;

  /// Whether more pages exist. Overrides [controller.hasMore].
  final bool? hasMore;

  /// Total record count. Overrides [controller.totalRecords.value].
  final int? totalRecords;

  /// Error message string. Overrides [controller.errorMessage.value].
  final String? errorMessage;

  /// Custom widget to display when list is empty and not loading.
  final Widget? emptyWidget;

  /// Title for default empty state. Defaults to `'No records found'`.
  final String? emptyTitle;

  /// Subtitle for default empty state. Defaults to `'Try searching another keyword or click refresh.'`.
  final String? emptySubtitle;

  /// Icon for default empty state. Defaults to `Icons.inbox_outlined`.
  final IconData? emptyIcon;

  /// Custom action widget inside default empty state (e.g. action buttons).
  final Widget? emptyAction;

  /// Custom widget for initial page loading state. Defaults to centered [CircularProgressIndicator].
  final Widget? loadingWidget;

  /// Custom widget for bottom load-more spinner. Defaults to centered [CircularProgressIndicator].
  final Widget? loadingMoreWidget;

  /// Optional header widget rendered as the first element in the list view.
  final Widget? header;

  /// Whether to display the total records count at the end of the list. Defaults to `true`.
  final bool showFooterCount;

  /// Custom builder for the footer count text/widget.
  final Widget Function(BuildContext context, int currentCount, int totalCount)? footerCountBuilder;

  /// Distance from the bottom of the scroll view (in pixels) that triggers [onLoadMore]. Defaults to `200.0`.
  final double scrollThreshold;

  /// Scroll physics for the list view. Defaults to [AlwaysScrollableScrollPhysics].
  final ScrollPhysics? physics;

  /// Whether the list view should shrink wrap its contents. Defaults to `false`.
  final bool shrinkWrap;

  /// Optional scroll controller.
  final ScrollController? scrollController;

  /// Whether pull-to-refresh is enabled. Defaults to `true`.
  final bool enableRefresh;

  const CommonPagedListView({
    super.key,
    this.controller,
    this.items,
    required this.itemBuilder,
    this.separatorBuilder,
    this.padding,
    this.onRefresh,
    this.onLoadMore,
    this.isLoading,
    this.isLoadingMore,
    this.hasMore,
    this.totalRecords,
    this.errorMessage,
    this.emptyWidget,
    this.emptyTitle,
    this.emptySubtitle,
    this.emptyIcon,
    this.emptyAction,
    this.loadingWidget,
    this.loadingMoreWidget,
    this.header,
    this.showFooterCount = true,
    this.footerCountBuilder,
    this.scrollThreshold = 200.0,
    this.physics,
    this.shrinkWrap = false,
    this.scrollController,
    this.enableRefresh = true,
  });

  @override
  Widget build(BuildContext context) {
    if (controller != null) {
      return Obx(() => _buildContent(context));
    }
    return _buildContent(context);
  }

  Widget _buildContent(BuildContext context) {
    final effectiveItems = items ?? controller?.items ?? <T>[];
    final effectiveIsLoading = isLoading ?? controller?.isLoading.value ?? false;
    final effectiveIsLoadingMore = isLoadingMore ?? controller?.isLoadingMore.value ?? false;
    final effectiveHasMore = hasMore ?? controller?.hasMore ?? false;
    final effectiveTotalRecords = totalRecords ?? controller?.totalRecords.value ?? 0;
    final effectiveErrorMessage = errorMessage ?? controller?.errorMessage.value ?? '';
    final effectiveOnRefresh = onRefresh ?? controller?.refreshList;
    final effectiveOnLoadMore = onLoadMore ?? controller?.loadMore;

    // 1. Initial Loading State
    if (effectiveIsLoading && effectiveItems.isEmpty) {
      return loadingWidget ?? const Center(child: CircularProgressIndicator());
    }

    // 2. Empty State
    if (effectiveItems.isEmpty) {
      return _buildEmptyState(context, effectiveErrorMessage, effectiveOnRefresh);
    }

    // 3. Paginated List Content
    final hasHeader = header != null;
    final itemCount = effectiveItems.length + (hasHeader ? 2 : 1);

    Widget listView = ListView.separated(
      controller: scrollController,
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      shrinkWrap: shrinkWrap,
      padding: padding ?? const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: itemCount,
      separatorBuilder: separatorBuilder ?? (context, index) => const SizedBox(height: 12),
      itemBuilder: (ctx, index) {
        if (hasHeader && index == 0) {
          return header!;
        }

        final isFooter = index == itemCount - 1;
        if (isFooter) {
          return _buildFooter(
            ctx,
            isLoadingMore: effectiveIsLoadingMore,
            hasMore: effectiveHasMore,
            itemsCount: effectiveItems.length,
            totalRecords: effectiveTotalRecords,
          );
        }

        final dataIndex = hasHeader ? index - 1 : index;
        return itemBuilder(ctx, effectiveItems[dataIndex], dataIndex);
      },
    );

    if (enableRefresh && effectiveOnRefresh != null) {
      listView = RefreshIndicator(
        onRefresh: effectiveOnRefresh,
        child: listView,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - scrollThreshold) {
          effectiveOnLoadMore?.call();
        }
        return false;
      },
      child: listView,
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String effectiveErrorMessage,
    Future<void> Function()? effectiveOnRefresh,
  ) {
    final emptyContent = emptyWidget ??
        _buildDefaultEmpty(context, effectiveErrorMessage, effectiveOnRefresh);

    Widget content;
    if (header != null) {
      content = SingleChildScrollView(
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            header!,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: emptyContent,
            ),
          ],
        ),
      );
    } else {
      content = LayoutBuilder(
        builder: (ctx, constraints) => SingleChildScrollView(
          physics: physics ?? const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: emptyContent),
          ),
        ),
      );
    }

    if (enableRefresh && effectiveOnRefresh != null) {
      content = RefreshIndicator(
        onRefresh: effectiveOnRefresh,
        child: content,
      );
    }

    return content;
  }

  Widget _buildDefaultEmpty(
    BuildContext context,
    String effectiveErrorMessage,
    Future<void> Function()? effectiveOnRefresh,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              emptyIcon ?? Icons.inbox_outlined,
              size: 64,
              color: colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              emptyTitle ?? 'No records found',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              effectiveErrorMessage.isNotEmpty
                  ? effectiveErrorMessage
                  : (emptySubtitle ?? 'Try searching another keyword or click refresh.'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (emptyAction != null)
              emptyAction!
            else if (effectiveOnRefresh != null)
              FilledButton.icon(
                onPressed: effectiveOnRefresh,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Refresh'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(
    BuildContext context, {
    required bool isLoadingMore,
    required bool hasMore,
    required int itemsCount,
    required int totalRecords,
  }) {
    if (isLoadingMore) {
      return loadingMoreWidget ??
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
    }

    if (!hasMore && showFooterCount && itemsCount > 0) {
      if (footerCountBuilder != null) {
        return footerCountBuilder!(context, itemsCount, totalRecords);
      }

      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      final countText = totalRecords > 0
          ? 'Showing $itemsCount of $totalRecords records'
          : 'Showing $itemsCount records';

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            countText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }

    return const SizedBox(height: 16);
  }
}
