import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/common_search_bar.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/lists/common_paged_list_view.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/core/widgets/sheets/common_filter_sort_sheet.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/tyre_master_controller.dart';
import '../models/tyre_master_model.dart';

class TyreMasterScreen extends GetView<TyreMasterController> {
  const TyreMasterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;
      final totalRecords = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.tyreList.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Tyre Master',
        subtitle: 'Total $totalRecords tyres',
        showSearch: true,
        isSearchActive: controller.isSearchVisible.value || controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.isSearchVisible.value = false;
          controller.clearSearch();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search Tyre Number...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.onSearch(val);
          },
          onClear: () {
            controller.clearSearch();
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, controller),
        showRefresh: true,
        onRefresh: controller.refreshList,
        body: CommonPagedListView<TyreMasterModel>(
          controller: controller,
          emptyTitle: 'No tyres found',
          emptyIcon: Icons.tire_repair_outlined,
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          itemBuilder: (context, tyre, index) {
            return _buildTyreCard(context, tyre);
          },
        ),
      );
    });
  }

  void _showFilterSortSheet(BuildContext context, TyreMasterController controller) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Tyre Number',
          field: 'tyreNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Make',
          field: 'make',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Model',
          field: 'model',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Inventory Status',
          field: 'inventoryStatus.nameCode',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Stock Status',
          field: 'stockStatus.nameCode',
          type: ColumnDataType.text,
        ),
      ],
      sortOptions: const [
        SortOption(label: 'Tyre Number', value: 'tyreNumber'),
        SortOption(label: 'Vendor', value: 'vendor.nameCode'),
        SortOption(label: 'Inventory Status', value: 'inventoryStatus.nameCode'),
        SortOption(label: 'Total Kms', value: 'totalKms'),
        SortOption(label: 'Created Date', value: 'createdAt'),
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

  Widget _buildTyreCard(BuildContext context, TyreMasterModel tyre) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    return CommonCard(
      header: CommonCardHeader(
        title: tyre.tyreNumber ?? '--',
        leading: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: isDark ? AppColors.grey800 : Colors.grey.shade200,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Image.asset(
                  'assets/tyre_image.png',
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.tire_repair, size: 20, color: primaryColor),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tyre.tyreNumber ?? '--',
                    style: TextStyle(
                      color: isDark ? Colors.white : primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (tyre.make != null || tyre.model != null)
                    Text(
                      "${tyre.make ?? ''} (Model: ${tyre.model ?? ''})".trim(),
                      style: TextStyle(
                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (tyre.inventoryStatusName != null)
                _buildStatusBadge(tyre.inventoryStatusName!),
              if (tyre.stockStatusName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: _buildStatusBadge(tyre.stockStatusName!, isStockStatus: true),
                ),
            ],
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vendor & Trace/Status Action Row
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      const TextSpan(text: "Vendor: "),
                      TextSpan(
                        text: (tyre.vendorName == null || tyre.vendorName == 'null' || tyre.vendorName!.isEmpty) ? "--" : tyre.vendorName,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Get.toNamed(AppRoutes.traceTyre, arguments: {'id': tyre.id, 'tyreNumber': tyre.tyreNumber});
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_rounded, size: 14, color: primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        "Trace Tyre",
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => _showUpdateStatusDialog(context, tyre),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_note_rounded, size: 14, color: isDark ? Colors.white : const Color(0xFF1E293B)),
                      const SizedBox(width: 4),
                      Text(
                        "Status",
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Location & Store Row
          _buildInfoRowGroup([
            _infoItem("Location", tyre.currentLocationName, isDark),
            _infoItem("Store", tyre.currentStoreName, isDark, alignment: Alignment.centerRight),
          ]),

          // Info Row Groups (Trace Tyre style)
          _buildInfoRowGroup([
            _infoItem("Total Kms", tyre.totalKms?.toStringAsFixed(0), isDark),
            _infoItem("Current Kms", tyre.currentKms?.toStringAsFixed(0), isDark, alignment: Alignment.center),
            _infoItem("Current Depth", tyre.currentDepth?.toStringAsFixed(1), isDark, alignment: Alignment.centerRight),
          ]),

          _buildInfoRowGroup([
            _infoItem("Init Kms", tyre.initialKm?.toStringAsFixed(1), isDark),
            _infoItem("Life", tyre.life != null ? "${tyre.life?.toStringAsFixed(1)} Yrs" : null, isDark, alignment: Alignment.center),
            _infoItem("Purchase Date", _formatDate(tyre.purchaseDate), isDark, alignment: Alignment.centerRight),
          ]),

          _buildInfoRowGroup([
            _infoItem("Purchase Cost", tyre.purchaseCost?.toStringAsFixed(0), isDark),
            _infoItem("Current Cost", tyre.currentCost?.toStringAsFixed(0), isDark, alignment: Alignment.center),
            _infoItem("OEM Veh", tyre.oemVehicleNumber, isDark, alignment: Alignment.centerRight),
          ]),

          _buildInfoRowGroup([
            _infoItem("Bill No", tyre.purchaseBillNo, isDark),
            _infoItem("Current Veh", tyre.currentVehicleNumber, isDark, alignment: Alignment.center),
            _infoItem("Wheel Pos", tyre.wheelPositionName, isDark, alignment: Alignment.centerRight),
          ]),

          _buildInfoRowGroup([
            _infoItem("Size", tyre.size, isDark),
            _infoItem("Stepney", tyre.stepney ? "Yes" : "No", isDark, alignment: Alignment.centerRight),
          ]),

          if (tyre.remarks != null && tyre.remarks!.isNotEmpty && tyre.remarks != 'null')
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _buildRichInfoRow("Remarks", tyre.remarks!, isDark, isFullWidth: true),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRowGroup(List<Widget> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items,
      ),
    );
  }

  Widget _infoItem(String label, String? value, bool isDark, {Alignment alignment = Alignment.centerLeft}) {
    final displayValue = (value == null || value.isEmpty || value == 'null' || value == '—') ? '--' : value;
    return Expanded(
      child: _buildRichInfoRow(label, displayValue, isDark, alignment: alignment),
    );
  }

  Widget _buildRichInfoRow(
    String label,
    String value,
    bool isDark, {
    bool isFullWidth = false,
    Alignment alignment = Alignment.centerLeft,
  }) {
    final isRight = alignment == Alignment.centerRight;
    final isCenter = alignment == Alignment.center;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isRight ? CrossAxisAlignment.end : (isCenter ? CrossAxisAlignment.center : CrossAxisAlignment.start),
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDark ? const Color(0xFF94A3B8) : Colors.grey.shade700,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: isFullWidth ? 4 : 2,
          overflow: TextOverflow.ellipsis,
          textAlign: isRight ? TextAlign.right : (isCenter ? TextAlign.center : TextAlign.left),
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: content);
    }

    return Align(
      alignment: alignment,
      child: content,
    );
  }

  Widget _buildStatusBadge(String status, {bool isStockStatus = false}) {
    final bgColor = isStockStatus ? const Color(0xFFEDF1FD) : const Color(0xFFECFDF5);
    final textColor = isStockStatus ? const Color(0xFF1D4ED8) : const Color(0xFF047857);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: textColor.withValues(alpha: 0.2), width: 0.8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: 8),
      ),
    );
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty || date == 'null') return '--';
    try {
      DateTime dt = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return date;
    }
  }

  void _showUpdateStatusDialog(BuildContext context, TyreMasterModel tyre) {
    final remarksController = TextEditingController();
    final RxString selectedStatusId = ''.obs;
    final RxString remarksError = ''.obs;
    final RxBool isSubmitting = false.obs;

    showDialog(
      context: context,
      builder: (context) => Obx(() => CommonFormDialog(
            title: tyre.tyreNumber ?? 'Update Status',
            showFooter: true,
            showCloseButton: true,
            closeButtonText: 'Cancel',
            showSaveAndCloseButton: true,
            saveAndCloseButtonText: 'Submit',
            isSavingAndClosing: isSubmitting.value,
            onSaveAndClose: () async {
              bool hasError = false;
              if (selectedStatusId.value.isEmpty) {
                hasError = true;
                SnackbarHelper.showError("Please select an inventory status", title: "Error");
              }
              if (remarksController.text.trim().isEmpty) {
                remarksError.value = "Remarks are mandatory";
                hasError = true;
              }

              if (!hasError) {
                isSubmitting.value = true;
                final success = await controller.updateInventoryStatus(
                  tyreId: tyre.id,
                  inventoryStatusId: selectedStatusId.value,
                  remarks: remarksController.text.trim(),
                );
                isSubmitting.value = false;
                if (success) {
                  Get.back();
                  SnackbarHelper.showSuccess('Inventory status updated successfully', title: "Success");
                }
              }
            },
            children: [
              LazyMockupSearchableDropdown<String>(
                label: "Inventory Status",
                hint: "Select Status",
                value: selectedStatusId.value.isEmpty ? null : selectedStatusId.value,
                endpoint: Endpoints.inventoryStatus(),
                payload: const {
                  "sortOrder": "asc",
                  "sortBy": "nameCode",
                  "select": {"nameCode": true, "id": true},
                  "page": 1,
                  "limit": 20,
                },
                optionLabel: "nameCode",
                optionValue: "id",
                labelField: "nameCode",
                onChanged: (val) {
                  if (val != null) {
                    selectedStatusId.value = val;
                  }
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: remarksController,
                label: "Remarks",
                hintText: "Enter remarks...",
                maxLines: 2,
                isRequired: true,
                errorText: remarksError.value.isEmpty ? null : remarksError.value,
                onChanged: (val) {
                  if (val.isNotEmpty) remarksError.value = '';
                },
              ),
            ],
          )),
    );
  }
}
