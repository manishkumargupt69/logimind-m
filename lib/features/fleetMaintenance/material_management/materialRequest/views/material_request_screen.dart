import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'material_request_details_view.dart';
import '../controllers/material_request_controller.dart';
import '../models/material_request_model.dart';
import 'material_request_form_view.dart';

class MaterialRequestScreen extends GetView<MaterialRequestController> {
  const MaterialRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final isSearchOpen = controller.isSearchVisible.value || controller.searchQuery.value.isNotEmpty;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Material Requests',
        subtitle: 'Total ${controller.totalRecords.value} records',
        showSearch: true,
        isSearchOpen: isSearchOpen,
        isSearchActive: isSearchOpen,
        onSearchToggle: () {
          controller.isSearchVisible.value = !controller.isSearchVisible.value;
          if (!controller.isSearchVisible.value) {
            controller.searchQuery.value = '';
            controller.refreshList();
          }
        },
        onSearchClosed: () {
          controller.isSearchVisible.value = false;
          controller.searchQuery.value = '';
          controller.refreshList();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search Material Requests...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
            controller.refreshList();
          },
          onClear: () {
            controller.searchQuery.value = '';
            controller.refreshList();
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: FloatingActionButton(
          heroTag: 'material_request_add_fab',
          onPressed: () async {
            await controller.initForm();
            Get.to(() => const MaterialRequestFormView());
          },
          backgroundColor: theme.primaryColor,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<MaterialRequestModel>(
          controller: controller,
          emptyTitle: 'No Material Requests found',
          emptyIcon: Icons.assignment_outlined,
          emptySubtitle: 'Try modifying your search or click refresh.',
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
            return _MaterialRequestCard(record: item);
          },
        ),
      );
    });
  }

  void _showFilterSortSheet(
      BuildContext context,
      MaterialRequestController controller, {
        FilterSortTab initialTab = FilterSortTab.filter,
      }) async {
    final result = await CommonFilterSortSheet.show(
      context,
      initialTab: initialTab,
      columns: const [
        FilterColumn(
          label: 'MR Number',
          field: 'mrNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Request Type',
          field: 'requestType',
          type: ColumnDataType.dropdown,
          options: ['EMPLOYEE', 'VEHICLE', 'JOBSHEET', 'ORM'],
        ),
        FilterColumn(
          label: 'MR Date',
          field: 'mrDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['DRAFT', 'SUBMITTED', 'APPROVED', 'UNDER_REVIEW', 'COMPLETED', 'CANCELLED'],
        ),
      ],
      sortOptions: const [
        SortOption(label: 'MR Number', value: 'mrNumber'),
        SortOption(label: 'Request Type', value: 'requestType'),
        SortOption(label: 'MR Date', value: 'mrDate'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Status', value: 'status.codeValue'),
      ],
      initialFilters: controller.activeFilters,
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.applyDynamicFilters(result.filters);
      controller.applySorting(result.sortBy, result.sortOrder);
    }
  }
}

class _MaterialRequestCard extends StatelessWidget {
  final MaterialRequestModel record;

  const _MaterialRequestCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Format Date
    String formattedDate = '—';
    try {
      if (record.mrDate != null && record.mrDate!.isNotEmpty) {
        final parsed = DateTime.parse(record.mrDate!);
        formattedDate = DateFormat('dd/MM/yyyy hh:mm a').format(parsed);
      }
    } catch (_) {
      formattedDate = record.mrDate ?? '—';
    }

    String reqDetailsText = '—';
    if (record.requestType != null) {
      if (record.requestType == 'EMPLOYEE') {
        reqDetailsText = record.employeeFullName ?? '—';
      } else if (record.requestType == 'VEHICLE') {
        reqDetailsText = record.vehicleNumber ?? '—';
      } else if (record.requestType == 'JOBSHEET') {
        reqDetailsText = record.jobSheetNumber ?? '—';
      } else if (record.requestType == 'ORM') {
        reqDetailsText = record.ormNumber ?? '—';
      }
    }

    final isDraft = (record.statusCodeValue ?? '').trim().toUpperCase() == 'DRAFT';

    return CommonCard(
      onTap: () {
        Get.to(() => MaterialRequestDetailsView(mrId: record.id));
      },
      header: CommonCardHeader(
        title: record.mrNumber,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              record.mrNumber,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : theme.primaryColor,
                fontSize: 18.0,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                      fontSize: 10.5,
                    ),
                  ),
                  if (record.statusCodeValue != null && record.statusCodeValue!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    CommonCardBadge.status(record.statusCodeValue!),
                  ],
                ],
              ),
            ),
          ],
        ),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (choice) async {
              if (choice == 'view') {
                Get.to(() => MaterialRequestDetailsView(mrId: record.id));
              } else if (choice == 'edit') {
                final screenController = Get.find<MaterialRequestController>();
                await screenController.loadDetailsForEdit(record.id);
                Get.to(() => MaterialRequestFormView(editId: record.id));
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                const PopupMenuItem<String>(
                  value: 'view',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                if (isDraft)
                  const PopupMenuItem<String>(
                    value: 'edit',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                        SizedBox(width: 8),
                        Text('Edit Request', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Target Name & Request Type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  reqDetailsText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              RichText(
                text: TextSpan(
                  text: 'TYPE: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: record.requestType ?? '—',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Metrics Grid (Requested | Approved | Issued)
          Row(
            children: [
              _buildQtyCol("Requested", record.totalRequestedQty, CrossAxisAlignment.start, isDark),
              _buildQtyCol("Approved", record.totalApprovedQty, CrossAxisAlignment.center, isDark),
              _buildQtyCol("Issued", record.totalIssuedQty, CrossAxisAlignment.end, isDark),
            ],
          ),
          const SizedBox(height: 12),

          // Row 3: Metrics Grid (Returned | Consumed)
          Row(
            children: [
              _buildQtyCol("Returned", record.totalReturnedQty, CrossAxisAlignment.start, isDark),
              _buildQtyCol("Consumed", record.totalConsumedQty, CrossAxisAlignment.end, isDark),
            ],
          ),

          if (record.remarks != null && record.remarks!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Remarks: ${record.remarks}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQtyCol(String label, num? value, CrossAxisAlignment alignment, bool isDark) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${value ?? 0}',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
