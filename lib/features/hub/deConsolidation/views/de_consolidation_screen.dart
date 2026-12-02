import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import '../controllers/de_consolidation_controller.dart';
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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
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

                  const SizedBox(height: 14),

                  // Tab Selector + Scanning + Select All Option Row
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Obx(() {
                      final activeTab = controller.selectedTabIndex.value;
                      final currentList = controller.filteredItems;
                      final isAllSelected = activeTab == 0 &&
                          currentList.isNotEmpty &&
                          currentList.every((d) => controller.selectedItemIds.contains(d.id));

                      return Container(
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
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (controller.itemsList.isNotEmpty)
                                  SizedBox(
                                    height: 28,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF10B981),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        elevation: 0,
                                      ),
                                      onPressed: () {
                                        DeConsolidationScannerSheet.show(
                                          context: context,
                                          controller: controller,
                                        );
                                      },
                                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 14),
                                      label: Text(
                                        'scanning'.tr,
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                if (activeTab == 0 && currentList.isNotEmpty) ...[
                                  if (controller.itemsList.isNotEmpty) const SizedBox(width: 10),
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
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),

          // Reactive Sliver List for Deconsolidation items
          Obx(() {
            if (controller.isLoading.value) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
              );
            }

            final list = controller.filteredItems;

            if (list.isEmpty) {
              final isFcEmpty = controller.selectedFcId.value.isEmpty;

              return SliverFillRemaining(
                hasScrollBody: false,
                child: Container(
                  padding: const EdgeInsets.all(32.0),
                  alignment: Alignment.center,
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

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverList.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final item = list[index];
                  return DeConsolidationItemCard(
                    item: item,
                    controller: controller,
                  );
                },
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final totalGhus = controller.totalItemsCount;
        final totalCns = controller.totalCnsCount;
        final totalWeight = controller.totalWeight;
        final totalVolume = controller.totalVolume;
        final scannedCount = controller.scannedItemsCount;
        final selectedCount = controller.selectedEligibleCount;
        final isScannedTab = controller.selectedTabIndex.value == 1;

        final formattedWeight = totalWeight.toStringAsFixed(totalWeight is int ? 0 : 1);
        final formattedVolume = totalVolume.toStringAsFixed(totalVolume is int ? 0 : 1);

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

        if (totalGhus == 0 && actionBar == null) {
          return const SizedBox.shrink();
        }

        return Container(
          decoration: BoxDecoration(
            color: isDark ? theme.cardColor : Colors.white,
            border: Border(
              top: BorderSide(
                color: isDark ? theme.dividerColor.withValues(alpha: 0.2) : Colors.grey.shade200,
                width: 1,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF2F6FC),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark ? theme.dividerColor.withValues(alpha: 0.2) : const Color(0xFFE2E8F0),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryInfo(
                      context,
                      'GHUs: $totalGhus',
                      icon: Icons.widgets_outlined,
                    ),
                    _buildSummaryInfo(
                      context,
                      'CNs: $totalCns',
                      icon: Icons.receipt_long_outlined,
                    ),
                    _buildSummaryInfo(
                      context,
                      '$formattedWeight kg',
                      icon: Icons.scale_outlined,
                    ),
                    _buildSummaryInfo(
                      context,
                      '$formattedVolume CFT',
                      icon: Icons.view_in_ar_outlined,
                    ),
                  ],
                ),
              ),
              if (actionBar != null) actionBar,
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummaryInfo(
    BuildContext context,
    String value, {
    IconData? icon,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: 12,
            color: theme.primaryColor,
          ),
          const SizedBox(width: 3),
        ],
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 9.5,
            color: theme.primaryColor,
          ),
        ),
      ],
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
