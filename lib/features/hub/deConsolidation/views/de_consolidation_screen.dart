import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import '../controllers/de_consolidation_controller.dart';
import '../../shared/widgets/hub_metrics_bottom_bar.dart';
import 'widgets/de_consolidation_item_card.dart';
import 'widgets/de_consolidation_scanner_sheet.dart';

class DeConsolidationScreen extends GetView<DeConsolidationController> {
  const DeConsolidationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return CommonModulePage(
      title: 'freight_deconsolidation'.tr,
      subtitleWidget: Obx(() => Text(
            'total_ghus_verified'.trParams({
              'total': controller.totalItemsCount.toString(),
              'verified': controller.scannedItemsCount.toString(),
            }),
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          )),
      showRefresh: true,
      onRefresh: () => controller.fetchFcItems(showWarningIfEmpty: false),
      showSearch: true,
      searchBar: CustomTextField(
        label: '',
        hintText: 'search_ghu_placeholder'.tr,
        controller: controller.searchController,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        onChanged: (val) => controller.searchFilter.value = val,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Branch / Location Dropdown
                    Obx(() => LazyMockupSearchableDropdown<String>(
                          label: 'location_branch'.tr,
                          hint: 'select_branch'.tr,
                          value: controller.selectedLocationId.value.isEmpty
                              ? null
                              : controller.selectedLocationId.value,
                          endpoint: Endpoints.searchLocation(),
                          optionLabel: 'nameCode',
                          optionValue: 'id',
                          labelField: 'nameCode',
                          payload: controller.getLocationPayload(),
                          onChanged: (val) => controller.selectedLocationId.value = val ?? '',
                          onOptionSelected: controller.onLocationSelected,
                          selectedOptionData: controller.selectedLocationData.isEmpty
                              ? null
                              : controller.selectedLocationData,
                        )),

                    const SizedBox(height: 12),

                    // 2. FC Dropdown + Clear Button on the extreme right of the same line
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Obx(() => LazyMockupSearchableDropdown<String>(
                                label: 'freight_consolidate_fc'.tr,
                                hint: 'select_fc'.tr,
                                value: controller.selectedFcId.value.isEmpty
                                    ? null
                                    : controller.selectedFcId.value,
                                endpoint: Endpoints.searchFc(),
                                optionLabel: 'fcNumber',
                                optionValue: 'id',
                                labelField: 'fcNumber',
                                payload: controller.getFcPayload(),
                                onChanged: (val) => controller.selectedFcId.value = val ?? '',
                                onOptionSelected: controller.onFcSelected,
                                selectedOptionData: controller.selectedFcData.isEmpty
                                    ? null
                                    : controller.selectedFcData,
                              )),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: () => _showResetWarningDialog(context),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: Text(
                              '',
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              side: BorderSide(color: Colors.red.shade400),
                              foregroundColor: Colors.red.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tab Selector + Scanning + Select All Option Row
              Obx(() {
                      final activeTab = controller.selectedTabIndex.value;
                      final currentList = controller.filteredItems;
                      final isAllSelected = activeTab == 0 &&
                          currentList.isNotEmpty &&
                          currentList.every((d) => controller.selectedItemIds.contains(d.id));

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: isDark ? theme.dividerColor.withValues(alpha: 0.2) : Colors.grey.shade200,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.only(bottom: 2.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildTabItem(
                                          title: '${'eligible'.tr} (${controller.eligibleItemsCount})',
                                          isActive: activeTab == 0,
                                          onTap: () => controller.selectedTabIndex.value = 0,
                                          theme: theme,
                                        ),
                                        const SizedBox(width: 12),
                                        _buildTabItem(
                                          title: '${'scanned'.tr} (${controller.scannedItemsCount})',
                                          isActive: activeTab == 1,
                                          onTap: () => controller.selectedTabIndex.value = 1,
                                          theme: theme,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (activeTab == 0 && currentList.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      if (isAllSelected) {
                                        for (final d in currentList) {
                                          controller.selectedItemIds.remove(d.id);
                                        }
                                      } else {
                                        for (final d in currentList) {
                                          controller.selectedItemIds.add(d.id);
                                        }
                                      }
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'select_all'.tr,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Checkbox(
                                            value: isAllSelected,
                                            activeColor: theme.primaryColor,
                                            checkColor: Colors.white,
                                            fillColor: WidgetStateProperty.resolveWith(
                                              (states) {
                                                if (states.contains(WidgetState.selected)) {
                                                  return theme.primaryColor;
                                                }
                                                return isDark ? theme.cardColor : Colors.white;
                                              },
                                            ),
                                            side: BorderSide(
                                              color: isAllSelected
                                                  ? theme.primaryColor
                                                  : Colors.grey.shade400,
                                              width: 1.5,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            onChanged: (val) {
                                              if (val == true) {
                                                for (final d in currentList) {
                                                  controller.selectedItemIds.add(d.id);
                                                }
                                              } else {
                                                for (final d in currentList) {
                                                  controller.selectedItemIds.remove(d.id);
                                                }
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Search & Action Row (matches Hub Loading)
                          if (controller.itemsList.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: ValueListenableBuilder<TextEditingValue>(
                                      valueListenable: controller.searchController,
                                      builder: (context, value, child) {
                                        return CustomTextField(
                                          controller: controller.searchController,
                                          hintText: activeTab == 0
                                              ? 'Search or Enter GHU'
                                              : 'Search Scanned GHU',
                                          textInputAction: TextInputAction.search,
                                          prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                                          suffixIcon: value.text.isNotEmpty
                                              ? Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    IconButton(
                                                      icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                                                      splashRadius: 16,
                                                      padding: EdgeInsets.zero,
                                                      constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                                      onPressed: () {
                                                        controller.searchController.clear();
                                                        controller.searchFilter.value = '';
                                                      },
                                                    ),
                                                    if (activeTab == 0)
                                                      IconButton(
                                                        icon: Icon(
                                                          Icons.arrow_forward_rounded,
                                                          size: 16,
                                                          color: theme.primaryColor,
                                                        ),
                                                        splashRadius: 16,
                                                        padding: EdgeInsets.zero,
                                                        constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                                                        onPressed: controller.directScanInput,
                                                      ),
                                                  ],
                                                )
                                              : null,
                                          onChanged: (val) => controller.searchFilter.value = val,
                                          onSubmitted: activeTab == 0 ? (_) => controller.directScanInput() : null,
                                        );
                                      },
                                    ),
                                  ),

                                  // Select Button (only in eligible tab)
                                  if (activeTab == 0) ...[
                                    const SizedBox(width: 8),
                                    Obx(() {
                                      final selectedCount = controller.selectedEligibleCount;
                                      final isEnabled = selectedCount > 0;

                                      return Material(
                                        color: isEnabled ? const Color(0xFFD97706) : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                                        borderRadius: BorderRadius.circular(8),
                                        child: InkWell(
                                          onTap: isEnabled ? controller.scanSelectedItems : null,
                                          borderRadius: BorderRadius.circular(8),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10),
                                            alignment: Alignment.center,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.check_circle_outline,
                                                  size: 18,
                                                  color: isEnabled ? Colors.white : Colors.grey.shade500,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  isEnabled ? 'Select ($selectedCount)' : 'Select',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: isEnabled ? Colors.white : Colors.grey.shade500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],

                                  const SizedBox(width: 6),

                                  // Scan Button (Camera Scanner)
                                  Material(
                                    color: const Color(0xFF16A34A),
                                    borderRadius: BorderRadius.circular(8),
                                    child: InkWell(
                                      onTap: () {
                                        DeConsolidationScannerSheet.show(
                                          context: context,
                                          controller: controller,
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        alignment: Alignment.center,
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.qr_code_scanner, size: 18, color: Colors.white),
                                            SizedBox(width: 4),
                                            Text(
                                              'Scan',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    }),

              const SizedBox(height: 10),

              // Items List
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final list = controller.filteredItems;

                  if (list.isEmpty) {
                    final isFcEmpty = controller.selectedFcId.value.isEmpty;

                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isFcEmpty ? Icons.inventory_2_outlined : Icons.widgets_outlined,
                              size: 48,
                              color: theme.colorScheme.primary.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isFcEmpty
                                  ? 'please_select_fc'.tr
                                  : (controller.selectedTabIndex.value == 1
                                      ? 'no_scanned_ghus_yet'.tr
                                      : 'no_ghus_available_deconsolidation'.tr),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isFcEmpty
                                  ? 'select_fc_to_load'.tr
                                  : (controller.selectedTabIndex.value == 1
                                      ? 'select_eligible_to_add'.tr
                                      : 'try_changing_filter'.tr),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return DeConsolidationItemCard(
                        item: item,
                        controller: controller,
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Obx(() {
        final isScannedTab = controller.selectedTabIndex.value == 1;
        final currentCount = isScannedTab ? controller.scannedItemsCount : controller.eligibleItemsCount;
        final currentWeight = isScannedTab ? controller.scannedWeight : controller.eligibleWeight;
        final currentVolume = isScannedTab ? controller.scannedVolume : controller.eligibleVolume;
        final scannedCount = controller.scannedItemsCount;
        final selectedCount = controller.selectedEligibleCount;


        Widget? actionBar;
        if (!isScannedTab && selectedCount > 0) {
          actionBar = CommonFormActionBar(
            onSubmit: () => controller.scanSelectedItems(),
            submitLabel: 'scan_button_label'.trParams({'count': selectedCount.toString()}),
            submitIcon: Icons.qr_code_scanner_rounded,
            isSubmitting: controller.isScanning.value,
            submitColor: theme.primaryColor,
          );
        } else if (scannedCount > 0 && !isScannedTab) {
          actionBar = CommonFormActionBar(
            onSubmit: () => controller.selectedTabIndex.value = 1,
            submitLabel: 'view_scanned_ghus'.trParams({'count': scannedCount.toString()}),
            submitIcon: Icons.arrow_forward_rounded,
            submitColor: const Color(0xFF2563EB),
          );
        } else if (scannedCount > 0 && isScannedTab) {
          actionBar = CommonFormActionBar(
            onSubmit: () => controller.submitDeConsolidation(),
            submitLabel: 'deconsolidate_and_save'.trParams({'count': scannedCount.toString()}),
            submitIcon: Icons.check_circle_outline_rounded,
            isSubmitting: controller.isSubmitting.value,
            submitColor: const Color(0xFF10B981),
          );
        }

        if (controller.itemsList.isEmpty && actionBar == null) {
          return const SizedBox.shrink();
        }

        return HubMetricsBottomBar(
          count: currentCount,
          weightTon: currentWeight / 1000,
          volumeCft: currentVolume,
          actionBar: actionBar,
        );
      }),
    );
  }

  void _showResetWarningDialog(BuildContext context) {
    showCommonDialog(
      title: 'reset_warning_title'.tr,
      message: 'reset_warning_msg'.tr,
      confirmText: 'yes_reset'.tr,
      isError: true,
      onConfirm: () => controller.resetData(),
    );
  }

  Widget _buildTabItem({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? theme.primaryColor : Colors.transparent,
              width: 2.0,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isActive ? theme.primaryColor : Colors.grey.shade600,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
