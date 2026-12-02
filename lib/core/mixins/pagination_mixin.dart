import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Standard result holder returned by [PaginationMixin.fetchPage].
class PaginationResult<T> {
  final List<T> items;
  final int totalPages;
  final int totalRecords;

  const PaginationResult({
    required this.items,
    required this.totalPages,
    required this.totalRecords,
  });
}

/// Reusable pagination mixin for GetxControllers.
///
/// Automatically handles:
/// - Reactive state: [items], [isLoading], [isLoadingMore], [errorMessage],
///   [page], [limit], [totalPages], [totalRecords], and [hasMore].
/// - Concurrency protection: Locks [loadMore] and [refreshList] against
///   duplicate/concurrent API requests.
/// - Network error safety: Only commits [page] increment after a successful API
///   response, preventing skipped pages on poor connectivity.
mixin PaginationMixin<T> on GetxController {
  final RxList<T> items = <T>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt page = 1.obs;
  final RxInt limit = 25.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalRecords = 0.obs;

  bool get hasMore => page.value < totalPages.value;

  /// Feature-specific implementation to fetch a single page from the API.
  @protected
  Future<PaginationResult<T>> fetchPage({
    required int page,
    required int limit,
  });

  /// Refreshes the list starting from page 1.
  /// Used for pull-to-refresh, initial load, or when filters/sorting change.
  Future<void> refreshList() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await fetchPage(page: 1, limit: limit.value);
      page.value = 1;
      totalPages.value = result.totalPages;
      totalRecords.value = result.totalRecords;
      items.assignAll(result.items);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// Loads the next page with ironclad concurrency guards and error rollback.
  Future<void> loadMore() async {
    // 🛡️ Concurrency guard: Do not load more if currently loading, already
    // loading more, or there are no additional pages.
    if (isLoading.value || isLoadingMore.value || !hasMore) return;

    isLoadingMore.value = true;
    final nextPage = page.value + 1;

    try {
      final result = await fetchPage(page: nextPage, limit: limit.value);
      // Only commit the page increment on success
      page.value = nextPage;
      totalPages.value = result.totalPages;
      totalRecords.value = result.totalRecords;
      items.addAll(result.items);
    } catch (e) {
      // On failure, page.value was NEVER incremented, so subsequent retries
      // will not skip records.
      errorMessage.value = e.toString();
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Resets pagination state to initial values.
  void resetPaginationState() {
    page.value = 1;
    totalPages.value = 1;
    totalRecords.value = 0;
    items.clear();
    errorMessage.value = '';
  }
}
