import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/vendorPortal/equipments/controller/vendor_equipment_controller.dart';
import 'package:transportation/features/vendorPortal/equipments/models/vendor_equipment_search_response.dart';
import 'package:transportation/routes/app_routes.dart';

class VendorEquipmentScreen extends GetView<VendorEquipmentController> {
  const VendorEquipmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty &&
          controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.equipments.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Vendor Equipments',
        subtitle: 'Total $count equipments',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Vendor, Equipment, Serial...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: GradientFloatingActionButton(
          label: 'Create',
          onTap: () async {
            final result = await Get.toNamed(AppRoutes.vendorEquipmentNew);
            if (result == true) {
              controller.refreshList();
            }
          },
        ),
        body: CommonPagedListView<VendorEquipment>(
          controller: controller,
          items: controller.filteredEquipments,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.build_circle_outlined,
          emptyTitle: 'No equipments found',
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          itemBuilder: (context, item, index) => _EquipmentCard(equipment: item),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Created By',
          field: 'createdBy',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'isActive',
          type: ColumnDataType.dropdown,
          options: ['true', 'false'],
        ),
        FilterColumn(
          label: 'Quantity',
          field: 'quantity',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Quantity', value: 'quantity'),
        SortOption(label: 'Status', value: 'isActive'),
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

class _EquipmentCard extends StatelessWidget {
  final VendorEquipment equipment;

  const _EquipmentCard({required this.equipment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final String rawVendor = equipment.vendor?.nameCode ?? 'OWN';
    String vendorName = rawVendor;
    String vendorCode = '';
    if (rawVendor.contains('(')) {
      final parts = rawVendor.split('(');
      vendorName = parts[0].trim();
      vendorCode = parts[1].replaceAll(')', '').trim();
    }

    // Get item name and code from parsed equipment details if available
    final hasEquipmentDetails = equipment.equipment != null;
    final itemDisplayName = hasEquipmentDetails
        ? equipment.equipment!.nameCode
        : 'Equipment ID: ${equipment.equipmentId}';

    return CommonCard(
      header: CommonCardHeader(
        title: vendorName,
        subtitle: vendorCode.isNotEmpty ? vendorCode : null,
        date: _fmtDate(equipment.createdAt),
        actions: [
          CommonCardViewButton(
            onTap: () => showVendorEquipmentDetailSheet(context, equipment),
            color: const Color(0xFF1D4ED8),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () async {
              final c = Get.find<VendorEquipmentController>();
              final result = await Get.toNamed(
                AppRoutes.vendorEquipmentNew,
                arguments: {
                  'equipment': equipment,
                  'vendorId': equipment.vendorId,
                },
              );
              if (result == true) {
                c.refreshList();
              }
            },
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemDisplayName,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                        fontSize: 13.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Quantity: ${equipment.quantity}',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CommonCardBadge.dot(
                label: equipment.isActive ? 'ACTIVE' : 'INACTIVE',
                color: equipment.isActive
                    ? const Color(0xFF047857)
                    : const Color(0xFFBE123C),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Badge(
                icon: Icons.confirmation_number_outlined,
                text: '${equipment.serials.length} Serial(s)',
                backgroundColor: const Color(0xFFF3E8FF),
                textColor: primaryColor,
              ),
              _Badge(
                icon: Icons.person_outline,
                text: equipment.createdBy,
                backgroundColor: const Color(0xFFEFF6FF),
                textColor: const Color(0xFF1D4ED8),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Launches CommonDetailsSheet populated with VendorEquipment properties
void showVendorEquipmentDetailSheet(BuildContext context, VendorEquipment equipment) {
  final rawVendor = equipment.vendor?.nameCode ?? 'OWN';
  final hasEquipmentDetails = equipment.equipment != null;
  final itemDisplayName = hasEquipmentDetails
      ? equipment.equipment!.nameCode
      : (equipment.equipmentId.isNotEmpty ? equipment.equipmentId : 'Equipment');

  openCommonDetailsPage(
    context: context,
    appBarTitle: 'Equipment Details',
    title: itemDisplayName,
    subtitle: rawVendor,
    statusText: equipment.isActive ? 'ACTIVE' : 'INACTIVE',
    sections: [
      DetailSection(
        title: 'Equipment Information',
        items: [
          DetailItem(
            label: 'Equipment ID',
            value: equipment.equipmentId.isNotEmpty ? equipment.equipmentId : '-',
            icon: Icons.vpn_key_outlined,
          ),
          DetailItem(
            label: 'Equipment Name',
            value: equipment.equipment?.nameCode ?? equipment.equipment?.itemName ?? '-',
            icon: Icons.build_outlined,
          ),
          DetailItem(
            label: 'Vendor',
            value: rawVendor,
            icon: Icons.store_outlined,
          ),
          DetailItem(
            label: 'Quantity',
            value: equipment.quantity.toString(),
            icon: Icons.format_list_numbered,
          ),
          DetailItem(
            label: 'Active Status',
            value: equipment.isActive ? 'Active' : 'Inactive',
            icon: Icons.check_circle_outline,
          ),
          DetailItem(
            label: 'Total Serials',
            value: equipment.serials.length.toString(),
            icon: Icons.confirmation_number_outlined,
          ),
        ],
      ),
      if (equipment.serials.isNotEmpty)
        DetailSection(
          title: 'Serial Numbers',
          items: equipment.serials.asMap().entries.map((e) => DetailItem(
            label: 'Serial #${e.key + 1}',
            value: e.value.serialNumber,
            icon: Icons.tag_outlined,
          )).toList(),
        ),
      DetailSection(
        title: 'System Logs',
        items: [
          DetailItem(
            label: 'Created By',
            value: equipment.createdBy.isNotEmpty ? equipment.createdBy : '-',
            icon: Icons.create_outlined,
          ),
          DetailItem(
            label: 'Created By Role',
            value: equipment.createdByRole.isNotEmpty ? equipment.createdByRole : '-',
            icon: Icons.work_history_outlined,
          ),
          DetailItem(
            label: 'Created At',
            value: _fmtDateTime(equipment.createdAt),
            icon: Icons.access_time_outlined,
          ),
          if (equipment.updateBy != null && equipment.updateBy!.isNotEmpty)
            DetailItem(
              label: 'Updated By',
              value: equipment.updateBy!,
              icon: Icons.edit_outlined,
            ),
          if (equipment.updateAt != null && equipment.updateAt!.isNotEmpty)
            DetailItem(
              label: 'Updated At',
              value: _fmtDateTime(equipment.updateAt),
              icon: Icons.access_time_outlined,
            ),
        ],
      ),
    ],
  );
}

class _Badge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const _Badge({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtDate(String? raw) {
  final dt = _tryParseDate(raw);
  if (dt == null) return raw?.isNotEmpty == true ? raw! : '-';
  return DateFormat('dd-MMM-yyyy').format(dt);
}

String _fmtDateTime(String? raw) {
  final dt = _tryParseDate(raw);
  if (dt == null) return raw?.isNotEmpty == true ? raw! : '-';
  return DateFormat('dd-MMM-yy hh:mm a').format(dt);
}

DateTime? _tryParseDate(String? raw) {
  final v = raw?.trim();
  if (v == null || v.isEmpty) return null;
  final normalized = v.contains(' ') && !v.contains('T') ? v.replaceFirst(' ', 'T') : v;
  return DateTime.tryParse(normalized);
}
