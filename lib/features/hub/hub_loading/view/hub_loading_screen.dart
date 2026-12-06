import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import 'package:transportation/features/hub/hub_loading/controller/hub_loading_controller.dart';
import 'package:transportation/features/hub/hub_loading/model/hub_loading_models.dart';
import 'package:transportation/features/hub/hub_loading/view/widgets/hub_loading_scanner_sheet.dart';
import 'package:transportation/features/hub/shared/widgets/hub_metrics_bottom_bar.dart';

class HubLoadingScreen extends GetView<HubLoadingController> {
  const HubLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const GradientAppBar(
        title: 'Hub Loading',
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.searchHubCNInv(),
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 14.0),
                  child: _buildTopFiltersSection(context),
                ),
              ),
            ];
          },
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. Underlined Tab Bar with Select All on the right (like Image 2)
                Obx(() => _buildTabBar(context)),

                const SizedBox(height: 10),

                // 3. Tab Content
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value &&
                        controller.eligibleItems.isEmpty &&
                        controller.scannedItems.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 48.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final isEligible = controller.selectedTabIndex.value == 0;
                    return isEligible
                        ? _buildEligibleSection(context)
                        : _buildScannedSection(context);
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(() {
        final isScannedTab = controller.selectedTabIndex.value == 1;
        final currentCount = isScannedTab ? controller.scannedCount : controller.eligibleCount;
        final currentWeight = isScannedTab ? controller.scannedWeight : controller.eligibleWeight;
        final currentVolume = isScannedTab ? controller.scannedVolume : controller.eligibleVolume;
        final scannedCount = controller.scannedCount;
        final selectedEligibleCount = controller.selectedEligibleIds.length;
        final selectedScannedCount = controller.selectedScannedIds.length;

        Widget? actionBar;
        if (!isScannedTab && selectedEligibleCount > 0) {
          actionBar = CommonFormActionBar(
            onSubmit: () => controller.scanSelectedEligible(),
            submitLabel: 'Scan Selected ($selectedEligibleCount)',
            submitIcon: Icons.qr_code_scanner_rounded,
            isSubmitting: controller.isLoading.value,
            submitColor: const Color(0xFFD97706),
          );
        } else if (!isScannedTab && scannedCount > 0) {
          actionBar = CommonFormActionBar(
            onSubmit: () => controller.selectedTabIndex.value = 1,
            submitLabel: 'View Scanned GHUs ($scannedCount)',
            submitIcon: Icons.arrow_forward_rounded,
            submitColor: const Color(0xFF2563EB),
          );
        } else if (isScannedTab && selectedScannedCount > 0) {
          actionBar = CommonFormActionBar(
            onSubmit: controller.loadTrip,
            submitLabel: 'Load Trip ($selectedScannedCount)',
            submitIcon: Icons.local_shipping_outlined,
            isSubmitting: controller.isLoading.value,
            submitColor: theme.primaryColor,
          );
        } else if (isScannedTab && scannedCount > 0) {
          actionBar = CommonFormActionBar(
            onSubmit: () {
              SnackbarHelper.showWarning(
                'Please select at least one scanned consignment to load trip',
                title: 'Warning',
              );
            },
            submitLabel: 'Select items to Load Trip',
            submitIcon: Icons.local_shipping_outlined,
            submitColor: Colors.grey.shade400,
          );
        }

        if (controller.eligibleItems.isEmpty && controller.scannedItems.isEmpty && actionBar == null) {
          return const SizedBox.shrink();
        }

        return HubMetricsBottomBar(
          count: currentCount,
          weightKg: currentWeight,
          volumeCft: currentVolume,
          actionBar: actionBar,
        );
      }),
    );
  }

  // Top Filter Controls (Location, Bay, Destination, Date & Time)
  Widget _buildTopFiltersSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Location (Branch)
          Obx(() => LazyMockupSearchableDropdown<String>(
                label: 'Location (Branch) *',
                hint: 'Select Location',
                value: controller.selectedLocationId.value.isEmpty
                    ? null
                    : controller.selectedLocationId.value,
                endpoint: Endpoints.searchLocation(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                payload: controller.getLocationPayload(),
                onChanged: (val) {
                  controller.selectedLocationId.value = val ?? '';
                  if (val == null) {
                    controller.selectedLocationData.clear();
                  }
                },
                onOptionSelected: controller.onLocationSelected,
                selectedOptionData: controller.selectedLocationData.isEmpty
                    ? null
                    : controller.selectedLocationData,
              )),

          const SizedBox(height: 10),

          // 2. Bay Dropdown
          Obx(() => LazyMockupSearchableDropdown<String>(
                label: 'Bay *',
                hint: 'Select Bay',
                value: controller.selectedBayId.value.isEmpty
                    ? null
                    : controller.selectedBayId.value,
                endpoint: Endpoints.searchBayMaster(),
                optionLabel: 'bayNumber',
                optionValue: 'id',
                labelField: 'bayNumber',
                payload: controller.getBayPayload(),
                responseTransform: (res) {
                  final list = res is List
                      ? res
                      : (res?['data']?['data'] as List? ?? []);
                  return list.where((item) {
                    final bayNum = item['bayNumber']?.toString().trim();
                    return bayNum != null && bayNum.isNotEmpty;
                  }).toList();
                },
                onChanged: (val) {
                  controller.selectedBayId.value = val ?? '';
                  if (val == null) {
                    controller.selectedBayData.clear();
                  }
                },
                onOptionSelected: controller.onBaySelected,
                selectedOptionData: controller.selectedBayData.isEmpty
                    ? null
                    : controller.selectedBayData,
              )),

          const SizedBox(height: 10),

          // 3. Destination (Branch) Dropdown
          Obx(() => LazyMockupSearchableDropdown<String>(
                label: 'Destination (Branch) *',
                hint: 'Select Destination',
                value: controller.selectedDestinationId.value.isEmpty
                    ? null
                    : controller.selectedDestinationId.value,
                endpoint: Endpoints.searchLocation(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                payload: controller.getDestinationPayload(),
                onChanged: (val) {
                  controller.selectedDestinationId.value = val ?? '';
                  if (val == null) {
                    controller.selectedDestinationData.clear();
                  }
                },
                onOptionSelected: controller.onDestinationSelected,
                selectedOptionData: controller.selectedDestinationData.isEmpty
                    ? null
                    : controller.selectedDestinationData,
              )),

          const SizedBox(height: 10),

          // 4. Date & Time (CustomTextField)
          CustomTextField(
            label: 'Date & Time *',
            hintText: 'Select Date & Time',
            controller: controller.dateTimeController,
            readOnly: true,
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_month_outlined, size: 20),
              onPressed: () => controller.pickDateTime(context),
            ),
            onTap: () => controller.pickDateTime(context),
          ),
        ],
      );
  }

  // Underlined Tab Bar with Select All Checkbox on the right (matching Image 2)
  Widget _buildTabBar(BuildContext context) {
    final theme = Theme.of(context);
    final isEligible = controller.selectedTabIndex.value == 0;
    final currentList = isEligible
        ? controller.filteredEligibleItems
        : controller.filteredScannedItems;
    final currentSelection = isEligible
        ? controller.selectedEligibleIds
        : controller.selectedScannedIds;
    final isAllSelected = currentList.isNotEmpty &&
        currentSelection.length == currentList.length;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade300,
            width: 1.0,
          ),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Left side: Eligible (count), Scanned (count)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTabItem(
                title: 'Eligible (${controller.eligibleCount})',
                isActive: isEligible,
                onTap: () => controller.selectedTabIndex.value = 0,
                theme: theme,
              ),
              const SizedBox(width: 12),
              _buildTabItem(
                title: 'Scanned (${controller.scannedCount})',
                isActive: !isEligible,
                onTap: () => controller.selectedTabIndex.value = 1,
                theme: theme,
              ),
            ],
          ),

          // Right side: Select All label and Checkbox at extreme right (Image 2)
          if (currentList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Select All',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: isAllSelected,
                      activeColor: theme.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                      onChanged: (val) {
                        if (isEligible) {
                          controller.toggleAllEligible(val);
                        } else {
                          controller.toggleAllScanned(val);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      )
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
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? theme.primaryColor : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isActive ? theme.primaryColor : Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // Tab 0: Eligible Section
  Widget _buildEligibleSection(BuildContext context) {
    final theme = Theme.of(context);
    final items = controller.filteredEligibleItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & Compact Actions Row (Scan Camera & Scan Selected)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller.packageSearchController,
                  builder: (context, value, child) {
                    return CustomTextField(
                      controller: controller.packageSearchController,
                      hintText: 'Search or Enter GHU',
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
                                    controller.packageSearchController.clear();
                                    controller.searchFilter.value = '';
                                  },
                                ),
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
                      onSubmitted: (_) => controller.directScanInput(),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),

              // Select Button (Scan Selected)
              Obx(() {
                final selectedCount = controller.selectedEligibleIds.length;
                final isEnabled = selectedCount > 0;

                return Material(
                  color: isEnabled ? const Color(0xFFD97706) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: isEnabled ? controller.scanSelectedEligible : null,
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

              const SizedBox(width: 6),

              // Scan Button (Camera Scanner)
              Material(
                color: const Color(0xFF16A34A),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () => HubLoadingScannerSheet.show(
                    context: context,
                    controller: controller,
                  ),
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

        const SizedBox(height: 10),

        // Consignments List (Cards matching Image 2)
        Expanded(
          child: items.isEmpty
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: _buildEmptyPlaceholder(
                    title: 'No Eligible Consignments',
                    subtitle: controller.searchFilter.value.isNotEmpty
                        ? 'No items match your search "${controller.searchFilter.value}"'
                        : 'All consignments are scanned or none received for this branch.',
                    icon: Icons.inventory_2_outlined,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Obx(() {
                      final isChecked = controller.selectedEligibleIds.contains(item.id);
                      return _buildConsignmentCard(
                        context,
                        item: item,
                        isChecked: isChecked,
                        onCheckboxChanged: () => controller.toggleEligibleSelection(item.id),
                        isEligible: true,
                      );
                    });
                  },
                ),
        ),
      ],
    );
  }

  // Tab 1: Scanned Section
  Widget _buildScannedSection(BuildContext context) {
    final items = controller.filteredScannedItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar using CustomTextField
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller.packageSearchController,
          builder: (context, value, child) {
            return CustomTextField(
              controller: controller.packageSearchController,
              hintText: 'Search Scanned GHU / CN Number',
              textInputAction: TextInputAction.search,
              prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
              suffixIcon: value.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                      splashRadius: 16,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: () {
                        controller.packageSearchController.clear();
                        controller.searchFilter.value = '';
                      },
                    )
                  : null,
              onChanged: (val) => controller.searchFilter.value = val,
            );
          },
        ),

        const SizedBox(height: 10),

        // Scanned List (Cards matching Image 2)
        Expanded(
          child: items.isEmpty
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: _buildEmptyPlaceholder(
                    title: 'No Scanned Consignments',
                    subtitle: controller.searchFilter.value.isNotEmpty
                        ? 'No items match your search "${controller.searchFilter.value}"'
                        : 'Scan consignments from the Eligible tab or use camera scanner.',
                    icon: Icons.qr_code_scanner,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Obx(() {
                      final isChecked = controller.selectedScannedIds.contains(item.id);
                      return _buildConsignmentCard(
                        context,
                        item: item,
                        isChecked: isChecked,
                        onCheckboxChanged: () => controller.toggleScannedSelection(item.id),
                        isEligible: false,
                      );
                    });
                  },
                ),
        ),
      ],
    );
  }

  // Consignment Card styled to match Image 2
  Widget _buildConsignmentCard(
    BuildContext context, {
    required HubLoadingTransaction item,
    required bool isChecked,
    required VoidCallback onCheckboxChanged,
    required bool isEligible,
  }) {
    final theme = Theme.of(context);
    final wt = (item.weight ?? item.parentTotalWeight ?? 0).toDouble();
    final vol = (item.volume ?? item.parentTotalVolume ?? 0).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isChecked ? theme.primaryColor : Colors.grey.shade200,
          width: isChecked ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onCheckboxChanged,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1) Top Line: CN: <Number> [Badge] (Left) & BR: <Branch/Booking> + Checkbox (Right)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'CN: ${item.docNumber ?? "N/A"}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF), // Light blue
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFF93C5FD),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                item.packageNumber?.isNotEmpty == true
                                    ? item.packageNumber!
                                    : (isEligible ? 'Eligible' : 'Current Trip'),
                                style: const TextStyle(
                                  color: Color(0xFF2563EB),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 130),
                          child: Text(
                            'BR: ${item.branchName ?? item.sourceBranchName ?? item.docNumber ?? "N/A"}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isEligible)
                          InkWell(
                            onTap: () {
                              if (item.packageNumber != null) {
                                controller.scanByBarcode(item.packageNumber!);
                              } else if (item.docNumber != null) {
                                controller.scanByBarcode(item.docNumber!);
                              }
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.green.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.qr_code_scanner, size: 12, color: Colors.green.shade700),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Scan',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: isChecked,
                            activeColor: theme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                            onChanged: (_) => onCheckboxChanged(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // 2) Second Line: Route (Pin Origin → Destination)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.consignorAddress ??
                                  item.consignorName ??
                                  item.sourceBranchName ??
                                  'Origin',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '→',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        item.destinationBranchName ??
                            item.nextLocationName ??
                            'Destination',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Divider(
                  height: 1,
                  thickness: 0.5,
                  color: Color(0xFFEEEEEE),
                ),
                const SizedBox(height: 8),

                // 3) Bottom Line: Weight & Volume (Left) & Badges (Right: COMMERCIAL, ROAD, PICKUP)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildCompactMetric(
                          Icons.scale_outlined,
                          _formatWeight(wt),
                        ),
                        const SizedBox(width: 12),
                        _buildCompactMetric(
                          Icons.view_in_ar_outlined,
                          _formatVolume(vol),
                        ),
                      ],
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Commercial / CN Type Badge
                            _buildBadge(
                              text: item.docType ?? 'COMMERCIAL',
                              bgColor: const Color(0xFFEEF2FF),
                              textColor: const Color(0xFF3730A3),
                            ),
                            const SizedBox(width: 6),

                            // Mode Badge: ROAD
                            _buildBadge(
                              text: 'ROAD',
                              bgColor: const Color(0xFFFEF3C7),
                              textColor: const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 6),

                            // Leg Behavior Badge: PICKUP
                            _buildBadge(
                              text: 'PICKUP',
                              bgColor: const Color(0xFFE0F2FE),
                              textColor: const Color(0xFF0284C7),
                            ),

                            // Damaged tag if applicable
                            if (item.damage) ...[
                              const SizedBox(width: 6),
                              _buildBadge(
                                text: 'DAMAGED',
                                bgColor: const Color(0xFFFEE2E2),
                                textColor: const Color(0xFFDC2626),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactMetric(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildBadge({
    required String text,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  String _formatWeight(double wt) {
    if (wt >= 1000) {
      return '${(wt / 1000).toStringAsFixed(3)} Ton';
    }
    return '${wt.toStringAsFixed(1)} kg';
  }

  String _formatVolume(double vol) {
    return '${vol.toStringAsFixed(1)} CFT';
  }

  Widget _buildEmptyPlaceholder({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
