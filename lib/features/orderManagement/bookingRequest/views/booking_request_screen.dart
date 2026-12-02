import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/orderManagement/cnManagement/views/cn_form_screen.dart';
import '../controllers/booking_request_controller.dart';
import '../widgets/booking_card.dart';

class BookingRequestScreen extends StatelessWidget {
  const BookingRequestScreen({super.key});

  BookingRequestController _getController() {
    if (Get.isRegistered<BookingRequestController>()) {
      return Get.find<BookingRequestController>();
    }
    return Get.put(BookingRequestController());
  }

  @override
  Widget build(BuildContext context) {
    final c = _getController();

    return Obx(() {
      final isSorted = c.sortBy.value.isNotEmpty && c.sortBy.value != 'createdAt';
      final hasActiveFilters = c.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final totalRecords = c.totalRecords.value > 0 ? c.totalRecords.value : c.items.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Booking Request',
        subtitle: 'Total $totalRecords booking requests',
        showSearch: true,
        isSearchActive: c.searchQuery.value.isNotEmpty,
        onSearchClosed: () => c.clearSearch(),
        searchBar: CommonSearchBar(
          hintText: 'Search by Booking No, Customer, Consignor...',
          initialValue: c.searchQuery.value,
          onSearch: (val) => c.onSearch(val),
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, c),
        showRefresh: true,
        onRefresh: c.refreshList,
        floatingActionButton: GradientFloatingActionButton(
          label: 'Create',
          onTap: () => Get.to(
            () => const CnFormScreen(formType: FormType.bookingRequest),
            arguments: {'formType': FormType.bookingRequest},
          )?.then((_) => c.refreshList()),
        ),
        body: Obx(() {
          if (c.isLoading.value && c.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (c.errorMessage.value.isNotEmpty && c.items.isEmpty) {
            return _ErrorState(
              message: c.errorMessage.value,
              onRetry: c.refreshList,
            );
          }
          if (c.items.isEmpty) {
            return _EmptyState(onRefresh: c.refreshList);
          }

          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200 &&
                  !c.isLoadingMore.value &&
                  c.hasMore) {
                c.loadMore();
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: c.refreshList,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                itemCount: c.items.length + (c.isLoadingMore.value ? 1 : 0),
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == c.items.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return BookingCard(booking: c.items[index]);
                },
              ),
            ),
          );
        }),
      );
    });
  }

  Future<void> _showFilterSortSheet(
    BuildContext context,
    BookingRequestController c,
  ) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Booking Number',
          field: 'bookingNo',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Booking Date',
          field: 'brDateTime',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'brStatus.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Submitted', 'Confirmed', 'Draft', 'Cancelled'],
        ),
        FilterColumn(
          label: 'Customer Name',
          field: 'customer.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Consignor Name',
          field: 'consignorName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Consignee Name',
          field: 'consigneeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Associated GC (CN)',
          field: 'gcNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Origin Branch',
          field: 'servingBranch.branchName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Delivery Branch',
          field: 'deliveryBranch.branchName',
          type: ColumnDataType.text,
        ),
      ],
      initialFilters: c.activeFilters,
      sortOptions: const [
        SortOption(label: 'Booking Number', value: 'bookingNo'),
        SortOption(label: 'Booking Date', value: 'brDateTime'),
        SortOption(label: 'Status', value: 'brStatus.codeValue'),
        SortOption(label: 'Customer Name', value: 'customer.nameCode'),
        SortOption(label: 'Consignor Name', value: 'consignorName'),
        SortOption(label: 'Consignee Name', value: 'consigneeName'),
        SortOption(label: 'CN Number', value: 'gcNumber'),
        SortOption(label: 'Origin Branch', value: 'servingBranch.branchName'),
        SortOption(label: 'Delivery Branch', value: 'deliveryBranch.branchName'),
        SortOption(label: 'Created Date', value: 'createdAt'),
      ],
      initialSortBy: c.sortBy.value.isNotEmpty ? c.sortBy.value : 'createdAt',
      initialSortOrder: c.sortOrder.value.isNotEmpty ? c.sortOrder.value : 'desc',
    );

    if (result != null) {
      c.activeFilters.assignAll(result.filters);
      c.sortBy.value = result.sortBy;
      c.sortOrder.value = result.sortOrder;
      c.refreshList();
    }
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error, size: 48),
            const SizedBox(height: 16),
            Text(
              'Failed to load Booking Requests',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              color: colorScheme.onSurface.withValues(alpha: 0.4),
              size: 56,
            ),
            const SizedBox(height: 16),
            Text(
              'No Booking Requests found',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try modifying your search or click refresh.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRefresh, child: const Text('Refresh')),
          ],
        ),
      ),
    );
  }
}