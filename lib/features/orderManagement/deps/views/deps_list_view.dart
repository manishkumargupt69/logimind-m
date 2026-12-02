import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cards/common_card.dart';
import '../../../../core/widgets/inputs/common_search_bar.dart';
import '../../../../core/widgets/lists/common_paged_list_view.dart';
import '../../../../core/widgets/pages/common_module_page.dart';
import '../../../../core/widgets/sheets/common_filter_sort_sheet.dart';
import '../../../../routes/app_routes.dart';
import '../controllers/deps_controller.dart';
import '../models/deps_model.dart';

class DepsListView extends GetView<DepsController> {
  const DepsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DepsController>();
    final theme = Theme.of(context);

    return Obx(() {
      final totalRecords = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.items.length;

      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'deps_management'.tr,
        subtitle: 'Total $totalRecords records',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.onSearchChanged('');
        },
        searchBar: CommonSearchBar(
          hintText: 'search_deps_hint'.tr,
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.onSearchChanged(val);
          },
          onClear: () {
            controller.onSearchChanged('');
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: FloatingActionButton(
          heroTag: 'deps_add_fab',
          onPressed: () {
            controller.clearForm();
            Get.toNamed(AppRoutes.depsForm);
          },
          backgroundColor: theme.primaryColor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<DepsModel>(
          controller: controller,
          emptyTitle: 'no_deps_records_found'.tr,
          emptyIcon: Icons.assignment_outlined,
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'empty_search_subtitle'.tr
              : controller.errorMessage.value,
          emptyAction: isFilterSortActive
              ? OutlinedButton(
                  onPressed: () {
                    controller.activeFilters.clear();
                    controller.sortBy.value = 'createdAt';
                    controller.sortOrder.value = 'desc';
                    controller.searchQuery.value = '';
                    controller.refreshList();
                  },
                  child: Text('clear_filters'.tr),
                )
              : null,
          itemBuilder: (context, item, index) {
            return DepsCard(
              item: item,
              onTap: () => Get.toNamed(AppRoutes.depsDetail, arguments: item.id),
              onViewDetails: () => Get.toNamed(AppRoutes.depsDetail, arguments: item.id),
              onEdit: () => controller.openEditForm(item.id)
            );
          },
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(
    BuildContext context,
    DepsController controller,
  ) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'DEPS Case Number',
          field: 'depsCaseNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'GC Number',
          field: 'gcNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Booking No',
          field: 'bookingNo',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Customer',
          field: 'customer.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'depsCaseStatus.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Open', 'In Progress', 'Closed', 'Resolved'],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'DEPS Case Number', value: 'depsCaseNumber'),
        SortOption(label: 'Created Date', value: 'createdAt'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.refreshList();
    }
  }
}

/// DEPS List Item Card widget built with CommonCard
class DepsCard extends StatelessWidget {
  final DepsModel item;
  final VoidCallback? onTap;
  final VoidCallback? onViewDetails;
  final VoidCallback? onEdit;

  const DepsCard({
    super.key,
    required this.item,
    this.onTap,
    this.onViewDetails,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cnNumber = item.gcNumber ?? '—';
    final brNumber = item.bookingNo ?? '—';
    final status = item.status ?? 'Open';

    return CommonCard(
      onTap: onTap ?? onViewDetails ?? () {
        Get.toNamed(AppRoutes.depsDetail, arguments: item.id);
      },
      header: CommonCardHeader(
        title: item.depsCaseNumber,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    item.depsCaseNumber,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : theme.primaryColor,
                      fontSize: 18.0,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                CommonCardBadge.status(status),
              ],
            ),
            const SizedBox(height: 1),
            Text(
              'CN: $cnNumber  •  BR: $brNumber',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (value) {
              if (value == 'view') {
                if (onViewDetails != null) {
                  onViewDetails!();
                } else {
                  Get.toNamed(AppRoutes.depsDetail, arguments: item.id);
                }
              } else if (value == 'edit') {
                if (onEdit != null) {
                  onEdit!();
                } else {
                  final ctrl = Get.find<DepsController>();
                  ctrl.openEditForm(item.id);
                }
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'view',
                child: Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 18, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('View Details', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Edit', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Booking Branch -> Delivery Branch with arrow
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'booking_branch'.tr,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.bookingBranch ?? '—',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.east_rounded,
                  size: 16,
                  color: Color(0xFF94A3B8),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'delivery_branch'.tr,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.deliveryBranch ?? '—',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      softWrap: true,
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Total Claimed Amount, Total Settled Amount (Centered), Total Incidents
          CommonCardStatsRow(
            items: [
              CommonCardStatItem(
                label: 'claim_amount'.tr,
                value: '₹${item.totalClaimAmount}',
                alignment: CrossAxisAlignment.start,
              ),
              CommonCardStatItem(
                label: 'settled_amount'.tr,
                value: '₹${item.totalSettledAmount}',
                alignment: CrossAxisAlignment.center,
              ),
              CommonCardStatItem(
                label: 'incidents'.tr,
                value: '${item.totalIncidents}',
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Customer
          CommonCardMetaText(
            label: 'customer_label'.tr,
            value: item.customer ?? '—',
          ),
        ],
      ),
    );
  }
}
