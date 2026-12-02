import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/inputs/common_search_bar.dart';
import 'package:transportation/core/widgets/lists/common_paged_list_view.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/core/widgets/sheets/common_filter_sort_sheet.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/gsrn_controller.dart';
import '../models/gsrn_model.dart';
import 'gsrn_detail_sheet.dart';

class GsRnScreen extends StatelessWidget {
  const GsRnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GsRnController>();
    final theme = Theme.of(context);

    return Obx(() {
      final isSelectedMode = controller.selectedGsrnId.value.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: isSelectedMode ? '1 Selected' : 'GSRN',
        subtitle: isSelectedMode ? null : 'Total ${controller.totalRecords.value} records',
        onBackPressed: isSelectedMode
            ? () => controller.selectedGsrnId.value = ''
            : null,
        showSearch: !isSelectedMode,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.fetchGsrn(resetPage: true);
        },
        searchBar: CommonSearchBar(
          hintText: 'Search GSRN No, Vendor...',
          initialValue: controller.searchQuery.value,
          onSearch: (value) {
            controller.searchQuery.value = value;
            controller.fetchGsrn(resetPage: true);
          },
          onClear: () {
            controller.searchQuery.value = '';
            controller.fetchGsrn(resetPage: true);
          },
        ),
        showFilterSort: !isSelectedMode,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: !isSelectedMode,
        onRefresh: controller.refreshList,
        customAppBarActions: isSelectedMode
            ? [
          IconButton(
            icon: const Icon(Icons.visibility_outlined, color: Colors.white),
            tooltip: 'View Details',
            onPressed: () {
              final selected = controller.items.firstWhereOrNull(
                    (o) => o.id == controller.selectedGsrnId.value,
              );
              if (selected != null) {
                openGsRnDetailSheet(context, selected);
              }
            },
          ),
        ]
            : null,
        floatingActionButton: FloatingActionButton(
          heroTag: 'gsrn_add_fab',
          onPressed: () {
            controller.resetForm();
            Get.toNamed(AppRoutes.gsRnForm);
          },
          backgroundColor: theme.primaryColor,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<GSRNHeader>(
          controller: controller,
          emptyTitle: 'No GSRN data found',
          emptyIcon: Icons.receipt_long_outlined,
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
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
                  child: const Text('Clear Filters'),
                )
              : null,
          itemBuilder: (context, item, index) {
            return _GsRnCard(gsrnItem: item);
          },
        ),
      );
    });
  }

  void _showFilterSortSheet(BuildContext context, GsRnController controller, {FilterSortTab initialTab = FilterSortTab.filter}) async {
    final result = await CommonFilterSortSheet.show(
      context,
      initialTab: initialTab,
      columns: const [
        FilterColumn(
          label: 'GSRN Number',
          field: 'gsrnNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vendor',
          field: 'vendor.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Branch',
          field: 'branch.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Store',
          field: 'store.storeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'GSRN Type',
          field: 'gsrnType.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Direct', 'PO', 'RepairOrder', 'TyreOrder', 'Remould', 'Claim'],
        ),
        FilterColumn(
          label: 'GSRN Basis',
          field: 'gsrnBasis.codeValue',
          type: ColumnDataType.dropdown,
          options: ['Invoice', 'DeliveryChallan'],
        ),
        FilterColumn(
          label: 'GSRN Date',
          field: 'gsrnDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['DRAFT', 'SUBMITTED', 'APPROVED', 'REJECTED'],
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'GSRN Number', value: 'gsrnNumber'),
        SortOption(label: 'GSRN Date', value: 'gsrnDate'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Vendor', value: 'vendor.nameCode'),
        SortOption(label: 'Branch', value: 'branch.nameCode'),
        SortOption(label: 'Store', value: 'store.storeName'),
        SortOption(label: 'Status', value: 'status.codeValue'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.fetchGsrn(resetPage: true);
    }
  }
}

class _GsRnCard extends StatelessWidget {
  final GSRNHeader gsrnItem;
  const _GsRnCard({required this.gsrnItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<GsRnController>();
    final status = gsrnItem.status.trim().toLowerCase();
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final isSelected = controller.selectedGsrnId.value == gsrnItem.id;

      return CommonCard(
        isSelected: isSelected,
        onLongPress: () {
          if (controller.selectedGsrnId.value == gsrnItem.id) {
            controller.selectedGsrnId.value = '';
          } else {
            controller.selectedGsrnId.value = gsrnItem.id;
          }
        },
        onTap: () {
          if (controller.selectedGsrnId.value.isNotEmpty) {
            if (controller.selectedGsrnId.value == gsrnItem.id) {
              controller.selectedGsrnId.value = '';
            } else {
              controller.selectedGsrnId.value = gsrnItem.id;
            }
          } else {
            openGsRnDetailSheet(context, gsrnItem);
          }
        },
        header: CommonCardHeader(
          title: gsrnItem.gsrnNumber,
          leading: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      gsrnItem.gsrnNumber,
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
                ],
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      _fmtDate(gsrnItem.gsrnDate),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                        fontSize: 10.5,
                      ),
                    ),
                    if (gsrnItem.gsrnBasis.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _buildBadge(
                        icon: Icons.info_outline,
                        label: gsrnItem.gsrnBasis,
                        color: Colors.blue.withValues(alpha: 0.08),
                        textColor: Colors.blue,
                      ),
                    ],
                    if (gsrnItem.gsrnType.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      CommonCardBadge.type(gsrnItem.gsrnType),
                    ],
                  ],
                ),
              ),
            ],
          ),
          actions: [
            CommonCardMenuButton<String>(
              onSelected: (value) {
                if (value == 'view_details') {
                  openGsRnDetailSheet(context, gsrnItem);
                } else if (value == 'edit') {
                  Get.find<GsRnController>().initEdit(gsrnItem);
                  Get.toNamed(AppRoutes.gsRnForm);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'view_details',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                if (status == 'draft' && controller.selectedGsrnId.value.isEmpty)
                  const PopupMenuItem<String>(
                    value: 'edit',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                        SizedBox(width: 8),
                        Text('Edit GSRN', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Vendor Name & Status Badge (bold Vendor like Driver in JobSheet)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    gsrnItem.vendorNameCode.isNotEmpty ? gsrnItem.vendorNameCode : '—',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (gsrnItem.status.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  CommonCardBadge.status(gsrnItem.status),
                ],
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: BRANCH & STORE
            CommonCardRow(
              leftLabel: 'BRANCH',
              leftValue: gsrnItem.branchNameCode.isNotEmpty ? gsrnItem.branchNameCode : '—',
              rightLabel: 'STORE',
              rightValue: gsrnItem.storeName.isNotEmpty ? gsrnItem.storeName : '—',
              rightAlignRightColumn: true,
              valueFontSize: 12,
            ),
            const SizedBox(height: 10),

            // Row 3: PO NUMBER (if available)
            if (gsrnItem.poNumber != null && gsrnItem.poNumber!.isNotEmpty) ...[
              CommonCardMetaText(
                label: 'PO NUMBER',
                value: gsrnItem.poNumber!,
                labelFontSize: 9.0,
                valueFontSize: 12.0,
              ),
              const SizedBox(height: 10),
            ],

            // Row 4: ITEM GROUP & TOTAL QTY
            CommonCardRow(
              leftLabel: 'ITEM GROUP',
              leftValue: gsrnItem.itemGroupNameCode.isNotEmpty ? gsrnItem.itemGroupNameCode : '—',
              rightLabel: 'TOTAL QTY',
              rightValue: '${gsrnItem.totalGsrnQty % 1 == 0 ? gsrnItem.totalGsrnQty.toInt() : gsrnItem.totalGsrnQty}',
              rightAlignRightColumn: true,
              valueFontSize: 12,
            ),


          ],
        ),
      );
    });
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '-';
    try {
      return DateFormat('dd/MMM/yyyy').format(DateTime.parse(dateString));
    } catch (_) {
      return dateString;
    }
  }
}
