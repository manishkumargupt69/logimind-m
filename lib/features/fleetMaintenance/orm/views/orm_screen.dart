import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/orm_controller.dart';
import '../models/orm_models.dart';
import 'orm_details_screen.dart';
import 'orm_remark_chat_screen.dart';

class OrmScreen extends GetView<OrmController> {
  const OrmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Obx(() {
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty &&
          controller.sortBy.value != 'createdAt';
      final isFilterActive = hasActiveFilters || isSorted;
      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.ormList.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'label.onRoadMaintenance'.tr,
        subtitle: 'orm.totalRecords'.trParams({'count': '$count'}),
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'orm.searchHint'.tr,
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: FloatingActionButton(
          heroTag: 'orm_add_fab',
          onPressed: () => Get.toNamed(AppRoutes.ormForm),
          backgroundColor: colorScheme.primary,
          elevation: 4,
          tooltip: 'orm.addOrm'.tr,
          child: const Icon(Icons.add, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<OrmRecord>(
          controller: controller,
          items: controller.filteredOrmList,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.build_circle_outlined,
          emptyTitle: 'orm.noRecordsFound'.tr,
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'orm.trySearchingOrRefresh'.tr
              : controller.errorMessage.value,
          emptyAction: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton(
                onPressed: controller.refreshList,
                child: Text('common.refresh'.tr),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: controller.resetFilters,
                child: Text('orm.clearFilters'.tr),
              ),
            ],
          ),
          itemBuilder: (context, record, index) => _OrmCard(record: record),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(
    BuildContext context, {
    FilterSortTab initialTab = FilterSortTab.filter,
  }) async {
    final result = await CommonFilterSortSheet.show(
      context,
      initialTab: initialTab,
      columns: [
        FilterColumn(
          label: 'label.ormNumber'.tr,
          field: 'ormNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'label.ORMDate'.tr,
          field: 'ormDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'label.status'.tr,
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: const [
            'Draft',
            'Pending',
            'Approved',
            'Verified',
            'Active',
            'Submitted',
          ],
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: [
        SortOption(label: 'label.createdAt'.tr, value: 'createdAt'),
        SortOption(label: 'label.ORMDate'.tr, value: 'ormDate'),
        SortOption(label: 'label.ormNumber'.tr, value: 'ormNumber'),
        SortOption(label: 'placeholder.approxAmount'.tr, value: 'approxAmount'),
        SortOption(label: 'label.approvedAmount'.tr, value: 'approvedAmount'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.fetch(reset: true);
    }
  }
}

class _OrmCard extends StatelessWidget {
  final OrmRecord record;
  const _OrmCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrmController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final statusText = record.status?.codeValue ?? 'Submitted';
    final normalizedStatus = statusText.trim().toLowerCase();
    final isDraft = normalizedStatus == 'draft';
    final isApproved = normalizedStatus == 'approved';
    final vehicleNo = (record.vehicle?.vehicleNumber != null &&
            record.vehicle!.vehicleNumber.isNotEmpty)
        ? record.vehicle!.vehicleNumber
        : '-';
    final ormNature = record.ormNature?.codeValue ?? '';
    final ormType = record.ormType?.codeValue ?? '';
    final formattedDate = record.formattedOrmDate;
    final supervisorName = record.supervisorDisplayName;
    final titleName = record.titleDisplayName;

    return CommonCard(
      onTap: () => showOrmDetailSheet(context, record),
      header: CommonCardHeader(
        title: vehicleNo,
        date: formattedDate,
        subtitle: '#${record.ormNumber}',
        actions: [
          Obx(() {
            final isCompletingThis =
                controller.completingOrmId.value == record.id;
            final isEnabled =
                isApproved && controller.completingOrmId.value.isEmpty;

            return InkWell(
              onTap: isEnabled ? () => controller.completeOrm(record.id) : null,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
                decoration: BoxDecoration(
                  color: isApproved
                      ? const Color(0xFF3B5998)
                      : (isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCompletingThis)
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: Colors.white,
                        ),
                      )
                    else
                      Icon(
                        Icons.check_circle_outline,
                        size: 13.5,
                        color: isApproved
                            ? Colors.white
                            : const Color(0xFF94A3B8),
                      ),
                    const SizedBox(width: 4),
                    Text(
                      'buttons.complete'.tr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isApproved
                            ? Colors.white
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(width: 6),
          CommonCardIconButton(
            icon: Icons.chat_bubble_rounded,
            color: const Color(0xFFF59E0B),
            shape: BoxShape.circle,
            size: 26,
            iconSize: 14,
            tooltip: 'orm.chatRemarks'.tr,
            onTap: () => Get.to(
              () => OrmRemarkChatScreen(
                ormId: record.id,
                ormNumber: record.ormNumber,
                vehicleNumber: record.vehicle?.vehicleNumber ?? '',
              ),
            ),
          ),
          const SizedBox(width: 4),
          CommonCardMenuButton<String>(
            onSelected: (val) async {
              if (val == 'view') {
                showOrmDetailSheet(context, record);
              } else if (val == 'edit' && isDraft) {
                await Get.toNamed(AppRoutes.ormForm, arguments: record.id);
                controller.fetch(reset: true);
              } else if (val == 'history') {
                Get.dialog(
                  const Center(child: CircularProgressIndicator()),
                  barrierDismissible: false,
                );

                controller.selectedOrmId.value = record.id;
                final approvals = await controller.fetchApprovalHistory();
                Get.back();

                if (context.mounted) {
                  _showApprovalHistoryDialog(context, approvals);
                }
              } else if (val == 'chat') {
                Get.to(
                  () => OrmRemarkChatScreen(
                    ormId: record.id,
                    ormNumber: record.ormNumber,
                    vehicleNumber: record.vehicle?.vehicleNumber ?? '',
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'view',
                height: 38,
                child: Row(
                  children: [
                    const Icon(Icons.visibility_outlined,
                        size: 16, color: Color(0xFF1D4ED8)),
                    const SizedBox(width: 8),
                    Text('buttons.viewDetails'.tr,
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (isDraft)
                PopupMenuItem(
                  value: 'edit',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined,
                          size: 16, color: Color(0xFF5B30A6)),
                      const SizedBox(width: 8),
                      Text('orm.editDetails'.tr,
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'history',
                height: 38,
                child: Row(
                  children: [
                    const Icon(Icons.history, size: 16, color: Color(0xFFD97706)),
                    const SizedBox(width: 8),
                    Text('orm.approvalHistory'.tr,
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'chat',
                height: 38,
                child: Row(
                  children: [
                    const Icon(Icons.forum_outlined,
                        size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 8),
                    Text('orm.chatRemarks'.tr,
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600)),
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
          // Row 1: Driver Name | Status & Nature Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  titleName,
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ormNature.isNotEmpty && ormNature != '-') ...[
                    CommonCardBadge.type(ormNature),
                    const SizedBox(width: 6),
                  ],
                  CommonCardBadge.status(statusText),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Location (Pin icon) | Type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        color: Colors.redAccent.withValues(alpha: 0.8),
                        size: 15),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        record.ormPlace ?? '—',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CommonCardMetaText(
                label: 'label.type'.tr.toUpperCase(),
                value: ormType.isNotEmpty ? ormType : '—',
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Supervisor | Req. Amount | Trailing Chevron
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'label.supervisor'.tr.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      supervisorName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'label.requestedAmount'.tr.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${NumberFormat('#,##,##0.00').format(record.approxAmount)}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => showOrmDetailSheet(context, record),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(2.0),
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void showOrmDetailSheet(BuildContext context, OrmRecord record) {
  Get.to(
    () => OrmDetailsScreen(
      ormRecord: record,
      appBarTitle: 'group.ormDetails'.tr,
      category: 'label.onRoadMaintenance'.tr.toUpperCase(),
    ),
  );
}

void _showApprovalHistoryDialog(BuildContext context, List<dynamic> approvals) {
  final theme = Theme.of(context);

  showCommonFormDialog(
    context: context,
    title: 'orm.approvalHistory'.tr,
    barrierDismissible: true,
    badgeText: approvals.isNotEmpty
        ? '${approvals.length} ${'label.levelName'.tr}'
        : null,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'buttons.close'.tr,
    showSaveButton: false,
    showSaveAndCloseButton: false,
    content: approvals.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text(
                    'orm.noApprovalHistory'.tr,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int index = 0; index < approvals.length; index++) ...[
                if (index > 0) const SizedBox(height: 12),
                _buildApprovalCard(
                    theme, approvals[index] as Map<String, dynamic>),
              ],
            ],
          ),
  );
}

Widget _buildApprovalField(
  String label,
  String value, {
  FontWeight fontWeight = FontWeight.w500,
  double fontSize = 12,
}) {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontWeight: fontWeight, fontSize: fontSize),
        ),
      ],
    ),
  );
}

Widget _buildApprovalCard(ThemeData theme, Map<String, dynamic> app) {
  final level = app['level']?.toString() ?? '-';
  final status = app['status']?.toString() ?? 'Pending';
  final amount = app['amount'] ?? 0;
  final approvedAmount = app['approvedAmount'] ?? 0;
  final initiatedByRole = app['createdByRole']?.toString() ?? '-';
  final createdAt = _formatApprovalDate(app['createdAt']?.toString());

  final remarks = app['remarks']?.toString();
  final isRejected = status.toLowerCase() == 'rejected';
  final isApproved = status.toLowerCase() == 'approved';

  String actionedBy = '-';
  String actionedAt = '-';
  if (isRejected) {
    actionedBy = app['rejectedBy']?.toString() ?? '-';
    actionedAt = _formatApprovalDate(app['rejectedAt']?.toString());
  } else if (isApproved) {
    actionedBy = app['approvedBy']?.toString() ?? '-';
    actionedAt = _formatApprovalDate(app['approvedAt']?.toString());
  }

  Color statusColor = Colors.orange[800]!;
  Color statusBgColor = Colors.orange[50]!;
  if (isRejected) {
    statusColor = Colors.red[800]!;
    statusBgColor = Colors.red[50]!;
  } else if (isApproved) {
    statusColor = Colors.green[800]!;
    statusBgColor = Colors.green[50]!;
  }

  final currencyFmt = NumberFormat('#,##,##0.00');

  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.grey.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Level Badge & Status Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${'label.levelName'.tr} $level',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                  fontSize: 12,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusBgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 2: Amounts
        Row(
          children: [
            _buildApprovalField(
              'label.requestedAmount'.tr,
              '₹${currencyFmt.format(amount)}',
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            _buildApprovalField(
              'label.approvedAmount'.tr,
              '₹${currencyFmt.format(approvedAmount)}',
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 3: Initiated Details
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildApprovalField('orm.initiatedByRole'.tr, initiatedByRole),
            _buildApprovalField(
              'label.createdAt'.tr,
              createdAt,
              fontWeight: FontWeight.normal,
              fontSize: 11,
            ),
          ],
        ),

        // Actioned details (Approved/Rejected)
        if (isApproved || isRejected) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(height: 1),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildApprovalField(
                isRejected ? 'label.rejectedBy'.tr : 'label.approvedBy'.tr,
                actionedBy,
              ),
              _buildApprovalField(
                isRejected ? 'orm.rejectedAt'.tr : 'orm.approvedAt'.tr,
                actionedAt,
                fontWeight: FontWeight.normal,
                fontSize: 11,
              ),
            ],
          ),
        ],

        // Remarks (if present)
        if (remarks != null && remarks.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.15)),
            ),
            child: RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 11, color: Colors.grey[800]),
                children: [
                  TextSpan(
                    text: '${'label.remarks'.tr}: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: '"$remarks"',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

String _formatApprovalDate(String? raw) {
  if (raw == null || raw.isEmpty) return '-';
  try {
    final parsed = DateTime.parse(raw.replaceFirst(' ', 'T'));
    return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
  } catch (_) {
    return raw;
  }
}