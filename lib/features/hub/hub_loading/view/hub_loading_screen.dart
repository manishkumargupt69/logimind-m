import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/buttons/custom_button.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/features/hub/hub_loading/controller/hub_loading_controller.dart';
import 'package:transportation/features/hub/hub_loading/model/hub_loading_models.dart';
import 'package:transportation/features/hub/hub_receipt/view/hub_receipt_screen.dart'; // To reuse ScannerScreen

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tabs Row with Filter Button beside the tabs
            Obx(() => Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300.withValues(alpha: 0.6)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildSegmentedTab(
                                context,
                                label: 'Eligible Items',
                                count: controller.eligibleItems.length,
                                index: 0,
                              ),
                            ),
                            Expanded(
                              child: _buildSegmentedTab(
                                context,
                                label: 'Scanned Items',
                                count: controller.scannedItems.length,
                                index: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterButton(context),
                  ],
                )),

            // Active Filter / Selected Trip Summary Bar
            _buildActiveTripSummary(context),

            const SizedBox(height: 16),
            Obx(() {
              final isEligible = controller.selectedTabIndex.value == 0;
              final items = isEligible ? controller.filteredEligibleItems : controller.scannedItems;
              return _buildItemSection(
                context,
                items: items,
                isEligible: isEligible,
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        final canSubmit = controller.hasSelectedScannedItems;
        final isEligibleTab = controller.selectedTabIndex.value == 0;

        if (isEligibleTab) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: CustomButton(
            text: 'Load Trip',
            onPressed: canSubmit ? controller.submitLoading : null,
            isLoading: controller.isLoading.value,
            height: 50,
            gradient: canSubmit
                ? LinearGradient(
                    colors: [
                      Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                      Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                      Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: canSubmit ? null : Colors.grey.shade400,
            textColor: Colors.white,
            icon: Icons.local_shipping_outlined,
          ),
        );
      }),
    );
  }

  Widget _buildFilterButton(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final bool hasFilter = controller.selectedTripId.value.isNotEmpty;

      return Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: hasFilter ? theme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFilter ? theme.primaryColor : Colors.grey.shade300,
            width: 1.2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showFilterDialog(context),
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: hasFilter ? Colors.white : theme.primaryColor,
                  size: 20,
                ),
                if (hasFilter)
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildActiveTripSummary(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.selectedTripId.value.isEmpty) {
        return const SizedBox.shrink();
      }

      final tripNumber = controller.selectedTripData['tripNumber'] ?? controller.selectedTripId.value;
      final veh = controller.vehicleNumber.value;
      final loc = controller.selectedLocationName.value;

      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.local_shipping_outlined, size: 20, color: theme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tripNumber,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (loc.isNotEmpty) loc,
                      if (veh.isNotEmpty && veh != 'N/A') 'Vehicle: $veh',
                    ].join(' • '),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: () => _showFilterDialog(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                minimumSize: const Size(0, 30),
                side: BorderSide(color: theme.primaryColor.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Change',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showFilterDialog(BuildContext context) {
    Get.dialog(
      Obx(() => CommonFormDialog(
            title: 'Filter Loadings',
            showCloseIcon: true,
            onClose: () => Get.back(),
            showCloseButton: true,
            closeButtonText: 'Clear Filter',
            onCloseButton: controller.clearFilters,
            showSaveAndCloseButton: true,
            saveAndCloseButtonText: 'Search',
            isSavingAndClosing: controller.isLoading.value,
            onSaveAndClose: () {
              controller.search();
              Get.back();
            },
            children: [
              LazyMockupSearchableDropdown<String>(
                label: 'Location (Branch)',
                hint: 'Select Location',
                value: controller.selectedLocationId.value.isEmpty ? null : controller.selectedLocationId.value,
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
                selectedOptionData: controller.selectedLocationData.isEmpty ? null : controller.selectedLocationData,
              ),
              const SizedBox(height: 16),
              LazyMockupSearchableDropdown<String>(
                label: 'Trip',
                hint: 'Select Trip',
                value: controller.selectedTripId.value.isEmpty ? null : controller.selectedTripId.value,
                endpoint: Endpoints.searchTrip(),
                optionLabel: 'tripNumber',
                optionValue: 'id',
                labelField: 'tripNumber',
                payload: controller.getTripPayload(),
                onChanged: (val) {
                  controller.selectedTripId.value = val ?? '';
                  if (val == null) {
                    controller.selectedTripData.clear();
                  }
                },
                onOptionSelected: controller.onTripSelected,
                selectedOptionData: controller.selectedTripData.isEmpty ? null : controller.selectedTripData,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Vehicle Number',
                      hintText: 'Auto-filled',
                      controller: TextEditingController(text: controller.vehicleNumber.value),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Driver Name',
                      hintText: 'Auto-filled',
                      controller: TextEditingController(text: controller.driverName.value),
                      readOnly: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Loading Date & Time',
                      hintText: 'Auto-filled',
                      controller: TextEditingController(text: controller.currentDateTime.value),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Vehicle Capacity',
                      hintText: 'Auto-filled',
                      controller: TextEditingController(text: controller.vehicleCapacity.value),
                      readOnly: true,
                    ),
                  ),
                ],
              ),
            ],
          )),
    );
  }

  Widget _buildSegmentedTab(BuildContext context, {required String label, required int count, required int index}) {
    final theme = Theme.of(context);
    final isSelected = controller.selectedTabIndex.value == index;

    return GestureDetector(
      onTap: () => controller.selectedTabIndex.value = index,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                    Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                    Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemSection(BuildContext context, {required List<HubLoadingTransaction> items, required bool isEligible}) {
    final theme = Theme.of(context);

    double totalWt = items.fold(0, (sum, item) => sum + (item.weight ?? 0));
    double totalVol = items.fold(0, (sum, item) => sum + (item.volume ?? 0));
    final bool isNoTrip = controller.selectedTripId.value.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isEligible) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    hintText: 'Search GHU Number',
                    controller: controller.packageSearchController,
                    onChanged: (val) => controller.searchFilter.value = val,
                    prefixIcon: const Icon(Icons.search, size: 20),
                  ),
                ),
                const SizedBox(width: 10),
                Obx(() {
                  final canSubmit = controller.canSubmitBulk;
                  return SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: canSubmit ? controller.submitBulkScan : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canSubmit ? theme.primaryColor : Colors.grey.shade200,
                        foregroundColor: canSubmit ? Colors.white : Colors.grey.shade500,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: Text(
                        'Submit (${controller.selectedTransactionIds.length})',
                        style: TextStyle(
                          color: canSubmit ? Colors.white : Colors.grey.shade500,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],

        // Metrics and Select All bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Obx(() {
                final allSelected = items.isNotEmpty && items.every((item) => controller.selectedTransactionIds.contains(item.id));
                return InkWell(
                  onTap: items.isEmpty ? null : () {
                    if (allSelected) {
                      for (var item in items) {
                        if (item.id != null) controller.selectedTransactionIds.remove(item.id!);
                      }
                    } else {
                      for (var item in items) {
                        if (item.id != null) controller.selectedTransactionIds.add(item.id!);
                      }
                    }
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 20,
                        width: 20,
                        child: Checkbox(
                          value: allSelected,
                          onChanged: items.isEmpty ? null : (val) {
                            if (val == true) {
                              for (var item in items) {
                                if (item.id != null) controller.selectedTransactionIds.add(item.id!);
                              }
                            } else {
                              for (var item in items) {
                                if (item.id != null) controller.selectedTransactionIds.remove(item.id!);
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Select All', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }),
              const Spacer(),
              _buildMetricChip(context, 'Wt: ${totalWt.toStringAsFixed(0)} kg', Icons.scale_outlined),
              const SizedBox(width: 8),
              _buildMetricChip(context, 'Vol: ${totalVol.toStringAsFixed(0)} cft', Icons.view_in_ar_outlined),
            ],
          ),
        ),

        // Items or Empty State
        items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isNoTrip ? Icons.alt_route_rounded : Icons.inbox_outlined,
                          size: 38,
                          color: theme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        isNoTrip ? 'No Trip Selected' : 'No Items Found',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isNoTrip
                            ? 'Please select an active trip from the filter to view eligible items and start loading.'
                            : 'There are no items found for this trip. Try searching another GHU or select a different trip.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (isNoTrip)
                        ElevatedButton.icon(
                          onPressed: () => _showFilterDialog(context),
                          icon: const Icon(Icons.tune_rounded, size: 18),
                          label: const Text('Select Trip'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildMobileCard(context, items[index], isEligible),
              ),
      ],
    );
  }

  Widget _buildMobileCard(BuildContext context, HubLoadingTransaction item, bool isEligible) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Obx(() => SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: controller.selectedTransactionIds.contains(item.id),
                      onChanged: (_) => controller.toggleSelection(item.id!),
                    ),
                  )),
              const SizedBox(width: 8),
              Text(item.docNumber ?? '-', style: theme.textTheme.titleSmall?.copyWith(color: Colors.blue.shade800, fontWeight: FontWeight.bold)),
              const Spacer(),
              _statusBadge(context, item.status),
            ],
          ),
          const Divider(height: 20),
          _cardRow('GHU No', item.packageNumber ?? '-'),
          _cardRow('Customer', item.customerName ?? '-'),
          _cardRow('Consignor', item.consignorName ?? '-'),
          _cardRow('Consignee', item.consigneeName ?? '-'),
          Row(
            children: [
              Expanded(child: _cardRow('Source Branch', item.sourceBranchName ?? '-')),
              Expanded(child: _cardRow('Destination Branch', item.destinationBranchName ?? '-')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _cardRow('Packages', item.totalPackages?.toString() ?? '-')),
              Expanded(child: _cardRow('Branch', item.branchName ?? '-')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _cardRow('Wt', item.weight?.toString() ?? '0')),
              Expanded(child: _cardRow('Vol', item.volume?.toString() ?? '0')),
            ],
          ),
          _cardRow('Next Location', item.nextLocationName ?? '-'),
          Row(
            children: [
              Expanded(child: _cardRow('Damage', item.damage == true ? 'Yes' : 'No')),
            ],
          ),
          if (item.damage == true)
            _cardRow('Damage Remarks', item.damageRemarks ?? '-'),
          
          if (isEligible) ...[
            const SizedBox(height: 12),
            Obx(() {
              final isMatched = controller.matchedPackages.containsKey(item.id);
              return Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: isMatched ? 'Matched' : 'Scan',
                      onPressed: () => _openScanner(context, item),
                      height: 50,
                      gradient: isMatched
                          ? LinearGradient(
                              colors: [
                                Colors.green.shade400,
                                Colors.green.shade600,
                                Colors.green.shade800,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [
                                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      textColor: Colors.white,
                      icon: isMatched ? Icons.check_circle : Icons.qr_code_scanner,
                    ),
                  ),
                  if (isMatched) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => controller.matchedPackages.remove(item.id),
                      icon: const Icon(Icons.refresh, color: Colors.orange),
                      tooltip: 'Reset Match',
                    ),
                  ],
                ],
              );
            }),
          ] else if (item.scan == true && item.damage == false) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Mark Damage',
                onPressed: () => _showDamageDialog(context, item),
                height: 50,
                gradient: LinearGradient(
                  colors: [
                    Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                    Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                    Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                textColor: Colors.white,
                icon: Icons.report_problem_outlined,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showDamageDialog(BuildContext context, HubLoadingTransaction item) {
    final theme = Theme.of(context);
    final remarkController = TextEditingController();
    RxString damageType = 'Package'.obs;
    RxString severity = 'Minor'.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mark Damage', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _dialogRow('Doc Number', item.docNumber ?? '-'),
              _dialogRow('Package Number', item.packageNumber ?? '-'),
              const Divider(height: 24),
              const Text('Damage Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Obx(() => Row(
                    children: [
                      Radio<String>(
                        value: 'Package',
                        groupValue: damageType.value,
                        onChanged: (v) => damageType.value = v!,
                      ),
                      const Text('Package'),
                      const SizedBox(width: 20),
                      Radio<String>(
                        value: 'CN',
                        groupValue: damageType.value,
                        onChanged: (v) => damageType.value = v!,
                      ),
                      const Text('CN'),
                    ],
                  )),
              const SizedBox(height: 12),
              const Text('Damage Severity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Obx(() => Row(
                    children: [
                      Radio<String>(
                        value: 'Minor',
                        groupValue: severity.value,
                        onChanged: (v) => severity.value = v!,
                      ),
                      const Text('Minor'),
                      const SizedBox(width: 20),
                      Radio<String>(
                        value: 'Major',
                        groupValue: severity.value,
                        onChanged: (v) => severity.value = v!,
                      ),
                      const Text('Major'),
                    ],
                  )),
              const SizedBox(height: 16),
              const Text('Damage Remark', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              CustomTextField(
                controller: remarkController,
                hintText: 'Enter remarks here...',
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        side: BorderSide(color: theme.primaryColor),
                      ),
                      child: Text('Cancel', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Confirm',
                      onPressed: () {
                        if (remarkController.text.trim().isEmpty) {
                          Get.snackbar('Alert', 'Please enter remarks', backgroundColor: Colors.orange.withValues(alpha: 0.1));
                          return;
                        }
                        controller.submitDamage(
                          docNumber: item.docNumber ?? '',
                          packageNumber: item.packageNumber ?? '',
                          type: damageType.value,
                          severity: severity.value,
                          remark: remarkController.text.trim(),
                        );
                      },
                      height: 50,
                      gradient: LinearGradient(
                        colors: [
                          Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                          Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                          Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      textColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:', style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  void _openScanner(BuildContext context, HubLoadingTransaction item) async {
    final result = await Get.to(() => const ScannerScreen());
    if (result != null && result is String) {
      String scannedCode = result.trim();
      String expectedCode = (item.packageNumber ?? '').trim();

      if (scannedCode == expectedCode) {
        controller.matchedPackages[item.id!] = scannedCode;
        if (!controller.selectedTransactionIds.contains(item.id)) {
          controller.toggleSelection(item.id!);
        }
        Get.snackbar(
          'Matched',
          'Package $scannedCode matched.',
          backgroundColor: Colors.green.withValues(alpha: 0.1),
        );
      } else {
        Get.snackbar(
          'Mismatch',
          'Wrong Package Scanned!\nExpected: "$expectedCode"\nScanned: "$scannedCode"',
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          duration: const Duration(seconds: 4),
        );
      }
    }
  }

  Widget _cardRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          text: '$label: ',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
          children: [
            TextSpan(
              text: value,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip(BuildContext context, String text, IconData icon) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: theme.primaryColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(BuildContext context, String status) {
    Color color = Colors.green;
    if (status == 'Damaged') color = Colors.red;
    if (status == 'Eligible') color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(status, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
