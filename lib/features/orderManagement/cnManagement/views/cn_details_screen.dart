import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/cn_details_controller.dart';
import '../widgets/cn_card.dart';
import 'cn_form_screen.dart';

class CnDetailsScreen extends StatelessWidget {
  const CnDetailsScreen({super.key});

  CnDetailsController _getController() {
    if (Get.isRegistered<CnDetailsController>()) {
      return Get.find<CnDetailsController>();
    }
    return Get.put(CnDetailsController());
  }

  @override
  Widget build(BuildContext context) {
    final c = _getController();

    return Obx(() {
      final isSorted = c.sortBy.value.isNotEmpty && c.sortBy.value != 'createdAt';
      final hasActiveFilters = c.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final totalRecords = c.totalRecords.value > 0 ? c.totalRecords.value : c.gcs.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'CN Management',
        subtitle: 'Total $totalRecords consignment notes',
        showSearch: true,
        isSearchActive: c.searchQuery.value.isNotEmpty,
        onSearchClosed: () => c.clearSearch(),
        searchBar: CommonSearchBar(
          hintText: 'Search consignment notes...',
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
            () => const CnFormScreen(formType: FormType.cn),
            arguments: {'formType': FormType.cn},
          )?.then((_) => c.refreshList()),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Obx(() {
                final isActive = c.isDueTripFilterActive.value;
                return InkWell(
                  onTap: c.toggleDueTripFilter,
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFFEF3C7) : (Get.isDarkMode ? const Color(0xFF1E293B) : Colors.white),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isActive ? const Color(0xFFF59E0B) : (Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                        width: isActive ? 1.2 : 1.0,
                      ),
                      boxShadow: [
                        if (isActive)
                          BoxShadow(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        else
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_alt_rounded,
                          size: 14,
                          color: isActive ? const Color(0xFFD97706) : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Due Trip',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                            color: isActive ? const Color(0xFFB45309) : (Get.isDarkMode ? Colors.white : const Color(0xFF334155)),
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: Color(0xFFB45309),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
            Expanded(
              child: Obx(() {
                if (c.isLoading.value && c.gcs.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (c.errorMessage.value.isNotEmpty && c.gcs.isEmpty) {
                  return _ErrorState(
                    message: c.errorMessage.value,
                    onRetry: c.refreshList,
                  );
                }
                if (c.gcs.isEmpty) {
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
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                      itemCount: c.gcs.length + (c.isLoadingMore.value ? 1 : 0),
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == c.gcs.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return CnCard(model: c.gcs[index]);
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(
    BuildContext context,
    CnDetailsController c,
  ) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'CN Number',
          field: 'gcNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'CN Date',
          field: 'gcDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'gcStatus.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Draft', 'Submitted', 'Confirmed', 'Cancelled'],
        ),
        FilterColumn(
          label: 'Customer Name',
          field: 'customer.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Consignee Name',
          field: 'consigneeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'CN Type',
          field: 'gcType.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Commercial', 'HHG'],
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
      sortOptions: const [
        SortOption(label: 'CN Number', value: 'gcNumber'),
        SortOption(label: 'CN Date', value: 'gcDate'),
        SortOption(label: 'Status', value: 'gcStatus.codeValue'),
        SortOption(label: 'Customer Name', value: 'customer.nameCode'),
        SortOption(label: 'Consignee Name', value: 'consigneeName'),
        SortOption(label: 'CN Type', value: 'gcType.codeValue'),
        SortOption(label: 'Origin Branch', value: 'servingBranch.branchName'),
        SortOption(label: 'Delivery Branch', value: 'deliveryBranch.branchName'),
      ],
      initialFilters: c.activeFilters,
      initialSortBy: c.sortBy.value.isNotEmpty ? c.sortBy.value : 'createdAt',
      initialSortOrder: c.sortOrder.value.isNotEmpty ? c.sortOrder.value : 'desc',
    );

    if (result != null) {
      if (result.sortBy.isNotEmpty) {
        c.sortBy.value = result.sortBy;
        c.sortOrder.value = result.sortOrder.isNotEmpty ? result.sortOrder : 'desc';
      } else {
        c.sortBy.value = 'createdAt';
        c.sortOrder.value = 'desc';
      }

      final filters = Map<String, dynamic>.from(result.filters);
      if (c.isDueTripFilterActive.value) {
        filters['booking'] = CnDetailsController.dueTripFilterPayload['booking'];
      }
      c.activeFilters.assignAll(filters);
      c.refreshList();
    }
  }
}

class _EmptyState extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.assignment_outlined,
                size: 56,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Consignment Notes Found',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adjusting your search query or filters to find what you are looking for.',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Color(0xFFEF4444),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Consignment Notes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
