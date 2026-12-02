import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/tyre_scrap_retread_claim_form_controller.dart';
import '../widgets/added_tyre_card_content.dart';

class TyreScrapRetreadClaimFormScreen extends GetView<TyreScrapRetreadClaimFormController> {
  const TyreScrapRetreadClaimFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: Center(
          child: GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        title: const Text(
          'Order Bill Form',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Obx(() {
        return Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. BASIC INFO SECTION
                          _buildBasicInfoSection(context),

                          const SizedBox(height: 24),

                          // 2. TYRES SECTION
                          _buildTyresSection(context),
                        ],
                      ),
                    ),
                  ),

                  // 3. STICKY BOTTOM ACTION BAR
                  _buildBottomActionBar(context),
                ],
              ),
            ),
            if (controller.isSubmitting.value || controller.isLoading.value)
              Container(
                color: Colors.black.withValues(alpha: 0.25),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SECTION 1: BASIC INFO FIELDS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBasicInfoSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Order Type (Static: Scrap, Claim, Remould)
        Obx(
          () => SearchableDropdown<String>(
            label: 'Order Type',
            isRequired: true,
            hint: 'Select Order Type',
            value: controller.orderType.value,
            items: const [
              SearchableDropdownItem(value: 'Claim', label: 'Claim'),
              SearchableDropdownItem(value: 'Remould', label: 'Remould'),
              SearchableDropdownItem(value: 'Scrap', label: 'Scrap'),
            ],
            onChanged: (val) {
              if (val != null) {
                controller.onOrderTypeChanged(val);
              }
            },
          ),
        ),

        const SizedBox(height: 12),

        // 2. Location Dropdown
        Obx(() {
          return LazyMockupSearchableDropdown<String>(
            key: ValueKey('location_dropdown_${controller.locationDropdownVersion.value}'),
            label: 'Location',
            hint: 'Select Location',
            isRequired: true,
            value: controller.selectedLocationId.value.isEmpty
                ? null
                : controller.selectedLocationId.value,
            endpoint: Endpoints.searchLocation(),
            optionLabel: 'nameCode',
            optionValue: 'id',
            labelField: 'nameCode',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "nameCode",
              "select": {"id": true, "nameCode": true},
              "page": 1,
              "limit": 10
            },
            selectedOptionData: controller.selectedLocationId.value.isEmpty
                ? null
                : {
                    'id': controller.selectedLocationId.value,
                    'nameCode': controller.selectedLocationName.value,
                  },
            onChanged: (val) {},
            onOptionSelected: (opt) {
              controller.onLocationSelected(opt);
            },
          );
        }),

        const SizedBox(height: 12),

        // 3. Store Dropdown (dependent on Location)
        Obx(() {
          final hasLocation = controller.selectedLocationId.value.isNotEmpty;
          return LazyMockupSearchableDropdown<String>(
            key: ValueKey('store_dropdown_${controller.storeDropdownVersion.value}'),
            label: 'Store',
            hint: hasLocation ? 'Select Store' : 'Select Location first',
            isRequired: true,
            enabled: hasLocation,
            value: controller.selectedStoreId.value.isEmpty
                ? null
                : controller.selectedStoreId.value,
            endpoint: Endpoints.searchStore(),
            optionLabel: 'storeName',
            optionValue: 'id',
            labelField: 'storeName',
            payload: {
              "sortOrder": "desc",
              "sortBy": "createdAt",
              "page": 1,
              "limit": 10,
              "filters": {
                "locationId": controller.selectedLocationId.value,
              },
              "select": {
                "storeName": true,
                "id": true,
                "location": {
                  "select": {"nameCode": true}
                }
              }
            },
            selectedOptionData: controller.selectedStoreId.value.isEmpty
                ? null
                : {
                    'id': controller.selectedStoreId.value,
                    'storeName': controller.selectedStoreName.value,
                  },
            onChanged: (val) {},
            onOptionSelected: (opt) {
              controller.onStoreSelected(opt);
            },
          );
        }),

        const SizedBox(height: 12),

        // 4. Vendor Dropdown
        Obx(() {
          return LazyMockupSearchableDropdown<String>(
            key: ValueKey('vendor_dropdown_${controller.vendorDropdownVersion.value}'),
            label: 'Vendor',
            hint: 'Select Vendor',
            isRequired: true,
            enabled: true,
            value: controller.selectedVendorId.value.isEmpty
                ? null
                : controller.selectedVendorId.value,
            endpoint: Endpoints.searchVendor(),
            optionLabel: 'nameCode',
            optionValue: 'id',
            labelField: 'nameCode',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "nameCode",
              "select": {"id": true, "nameCode": true},
              "page": 1,
              "limit": 10
            },
            selectedOptionData: controller.selectedVendorId.value.isEmpty
                ? null
                : {
                    'id': controller.selectedVendorId.value,
                    'nameCode': controller.selectedVendorName.value,
                  },
            onChanged: (val) {},
            onOptionSelected: (opt) {
              controller.onVendorSelected(opt);
            },
          );
        }),

        const SizedBox(height: 12),

        // 5. Total Tyres & Balance Qty Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CustomTextField(
                label: 'Total Tyres',
                isRequired: true,
                hintText: 'Enter count',
                controller: controller.totalTyresController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => controller.update(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      text: 'BALANCE QTY',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 38,
                    width: double.infinity,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Get.isDarkMode ? Colors.white10 : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Get.isDarkMode ? Colors.white12 : Colors.grey.shade300,
                        width: 1.0,
                      ),
                    ),
                    child: Obx(() {
                      return Text(
                        controller.balanceQty.toString(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Get.isDarkMode ? Colors.white70 : const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 6. Order Date
        Obx(() {
          final formattedDate = DateFormat('dd-MMM-yyyy').format(controller.orderDate.value);
          return InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: controller.orderDate.value,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                controller.orderDate.value = picked;
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  const TextSpan(
                    children: [
                      TextSpan(text: 'ORDER DATE'),
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          formattedDate,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.calendar_today_outlined,
                        color: theme.hintColor,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 12),

        // 7. Remarks
        CustomTextField(
          label: 'Remarks',
          hintText: 'Enter Remarks',
          controller: controller.remarksController,
          maxLines: 3,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SECTION 2: TYRES (WITH POPUP MODAL AS IN DRIVER COMPLAINTS)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTyresSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header Row with Add Tyre Button (Matching Driver Complaints header)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(() {
              final added = controller.addedTyres.length;
              final total = controller.totalTyres;
              final remaining = controller.balanceQty;
              return Text(
                'TYRES ($added / $total) — $remaining remaining',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Get.isDarkMode ? Colors.grey.shade400 : const Color(0xFF475569),
                  letterSpacing: 0.5,
                ),
              );
            }),
            ElevatedButton.icon(
              onPressed: () {
                if (controller.selectedLocationId.value.isEmpty) {
                  showCommonDialog(
                    title: 'Select Location',
                    message: 'Please select a Location first.',
                    isError: true,
                  );
                  return;
                }
                if (controller.selectedStoreId.value.isEmpty) {
                  showCommonDialog(
                    title: 'Select Store',
                    message: 'Please select a Store first.',
                    isError: true,
                  );
                  return;
                }
                if (controller.selectedVendorId.value.isEmpty) {
                  showCommonDialog(
                    title: 'Select Vendor',
                    message: 'Please select a Vendor first.',
                    isError: true,
                  );
                  return;
                }
                if (controller.addedTyres.length >= controller.totalTyres) {
                  showCommonDialog(
                    title: 'Limit Reached',
                    message: 'You have already added all tyres (${controller.totalTyres}). Increase Total Tyres to add more.',
                    isError: true,
                  );
                  return;
                }

                controller.clearPopupForm();
                _showAddOrEditTyreDialog(context);
              },
              icon: const Icon(Icons.add, size: 14),
              label: const Text(
                'Add Tyre',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary.withValues(alpha: 0.08),
                foregroundColor: colorScheme.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.2)),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Tyres List or Empty Placeholder
        Obx(() {
          if (controller.addedTyres.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: Get.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Get.isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: const Center(
                child: Text(
                  'No tyres added yet. Click \'Add Tyre\' to get started.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.addedTyres.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = controller.addedTyres[index];
              return _buildAddedTyreCard(context, item, index);
            },
          );
        }),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ADD TYRE MODAL POPUP DIALOG (USING COMMON FORM DIALOG)
  // ─────────────────────────────────────────────────────────────────────────
  void _showAddOrEditTyreDialog(BuildContext context, {int? editIndex}) {
    final isEditing = editIndex != null;
    showCommonFormDialog(
      context: context,
      title: isEditing ? 'Edit Tyre Details' : 'Add Tyre Details',
      badgeWidget: Obx(() {
        final count = controller.addedTyres.length;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            isEditing ? '#${editIndex + 1}' : '$count Added',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }),
      showCloseIcon: true,
      onClose: () {
        controller.clearPopupForm();
        Navigator.of(context).pop();
      },
      showCloseButton: true,
      closeButtonText: 'Close',
      onCloseButton: () {
        controller.clearPopupForm();
        Navigator.of(context).pop();
      },
      showSaveButton: true,
      saveButtonText: 'Save',
      onSave: () {
        final success = isEditing
            ? controller.updateTyreFromPopup(editIndex, clearForm: false)
            : controller.addTyreFromPopup();
        if (success) {
          Get.snackbar(
            isEditing ? 'Tyre Updated' : 'Tyre Added',
            isEditing
                ? 'Tyre details updated successfully.'
                : 'Tyre added to the order successfully. You can add another tyre.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF047857),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }
      },
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: 'Save & Close',
      onSaveAndClose: () {
        final success = isEditing
            ? controller.updateTyreFromPopup(editIndex, clearForm: true)
            : controller.addTyreFromPopup();
        if (success) {
          Navigator.of(context).pop();
          Get.snackbar(
            isEditing ? 'Tyre Updated' : 'Tyre Added',
            isEditing
                ? 'Tyre details updated successfully.'
                : 'Tyre added to the order successfully.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF047857),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }
      },
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Tyre Dropdown
          Obx(() {
            return LazyMockupSearchableDropdown<String>(
              key: ValueKey('popup_tyre_${controller.tyreDropdownVersion.value}_${controller.popupSelectedTyreId.value}_${controller.inventoryStatusCode}'),
              label: 'Tyre',
              hint: 'Search tyre by number...',
              isRequired: true,
              autoSort: false,
              value: controller.popupSelectedTyreId.value.isEmpty
                  ? null
                  : controller.popupSelectedTyreId.value,
              endpoint: Endpoints.searchTyreMaster(),
              optionLabel: 'tyreNumber',
              optionValue: 'id',
              labelField: 'tyreNumber',
              selectedOptionData: controller.popupSelectedTyreOption.value == null
                  ? null
                  : Map<String, dynamic>.from(controller.popupSelectedTyreOption.value!),
              itemBuilder: (context, item, isSelected) {
                final tyreNo = item['tyreNumber']?.toString() ?? '';
                final model = item['model']?.toString() ?? '';
                final size = item['size']?.toString() ?? '';
                final sub = [if (model.isNotEmpty) model, if (size.isNotEmpty) '($size)'].join(' ');
                final display = sub.isNotEmpty ? '$tyreNo - $sub' : tyreNo;
                final theme = Theme.of(context);

                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        display,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? theme.primaryColor : (Get.isDarkMode ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  ],
                );
              },
              payload: {
                "sortOrder": "desc",
                "sortBy": "createdAt",
                "page": 1,
                "limit": 10,
                "select": {
                  "id": true,
                  "tyreNumber": true,
                  "make": true,
                  "model": true,
                  "size": true,
                  "totalKms": true,
                  "currentDepth": true,
                  "initialDepth": true,
                  "currentKm": true,
                  "initialKm": true,
                  "purchaseDate": true,
                  "currentCost": true,
                  "purchaseCost": true,
                  "life": true,
                  "stockStatus": {
                    "select": {"id": true, "status": true, "nameCode": true, "code": true}
                  },
                  "inventoryStatus": {
                    "select": {"id": true, "status": true, "nameCode": true, "code": true}
                  }
                },
                "filters": {
                  if (controller.selectedStoreId.value.isNotEmpty)
                    "currentStoreId": controller.selectedStoreId.value,
                  if (controller.selectedVendorId.value.isNotEmpty)
                    "vendorId": controller.selectedVendorId.value,
                  if (controller.inventoryStatusCode.isNotEmpty)
                    "inventoryStatus": {"code": controller.inventoryStatusCode}
                }
              },
              onChanged: (val) {},
              onOptionSelected: (opt) {
                controller.onPopupTyreSelected(opt);
              },
            );
          }),

          const SizedBox(height: 12),

          // 2. Auto-populated Selected Tyre Preview Card (Fixed flex layout to prevent text overflow)
          Obx(() {
            final opt = controller.popupSelectedTyreOption.value;
            if (opt == null) return const SizedBox.shrink();

            final stockObj = opt['stockStatus'] is Map ? opt['stockStatus'] : null;
            final invObj = opt['inventoryStatus'] is Map ? opt['inventoryStatus'] : null;

            String purchaseDateStr = opt['purchaseDate']?.toString() ?? '—';
            try {
              if (purchaseDateStr != '—') {
                final dt = DateTime.parse(
                  purchaseDateStr.contains(' ') ? purchaseDateStr.replaceFirst(' ', 'T') : purchaseDateStr,
                );
                purchaseDateStr = DateFormat('dd-MMM-yyyy').format(dt);
              }
            } catch (_) {}

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPreviewField('Manufacturer', opt['make']?.toString() ?? '—', flex: 3),
                      const SizedBox(width: 8),
                      _buildPreviewField('Model', opt['model']?.toString() ?? '—', flex: 3),
                      const SizedBox(width: 8),
                      _buildPreviewField('Size', opt['size']?.toString() ?? '—', flex: 2),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPreviewField('Stock Status', stockObj?['nameCode'] ?? stockObj?['status'] ?? '—', flex: 3),
                      const SizedBox(width: 8),
                      _buildPreviewField('Inventory Status', invObj?['nameCode'] ?? invObj?['status'] ?? '—', flex: 4),
                      const SizedBox(width: 8),
                      _buildPreviewField('Total Kms', '${opt['totalKms'] ?? 0}', flex: 2),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPreviewField('Current Cost', '₹${opt['currentCost'] ?? '—'}', flex: 3),
                      const SizedBox(width: 8),
                      _buildPreviewField('Purchase Cost', '₹${opt['purchaseCost'] ?? '—'}', flex: 3),
                      const SizedBox(width: 8),
                      _buildPreviewField('Purchase Date', purchaseDateStr, flex: 3),
                    ],
                  ),
                ],
              ),
            );
          }),

          // 3. Sale Amount Input (Only for Scrap Order Type)
          Obx(() {
            if (!controller.isScrap) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  label: 'Sale Amount',
                  hintText: 'Enter sale amount',
                  controller: controller.popupSaleAmountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            );
          }),

          // 4. Remarks Input
          CustomTextField(
            label: 'Remarks',
            hintText: 'Enter Remarks',
            controller: controller.popupTyreRemarksController,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewField(String label, String value, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF94A3B8),
              letterSpacing: 0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ADDED TYRE CARD WIDGET (JOBSHEET STYLE)
  // ─────────────────────────────────────────────────────────────────────────
  void _showDeleteTyreConfirmationDialog(BuildContext context, int index, String tyreNo) {
    showCommonConfirmationDialog(
      context: context,
      title: 'Remove Tyre',
      message: 'Are you sure you want to remove tyre "$tyreNo"?',
      confirmText: 'Remove',
      onConfirm: () => controller.removeTyre(index),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ADDED TYRE CARD WIDGET (MATCHING JOBSHEET DRIVER COMPLAINTS CARD)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAddedTyreCard(BuildContext context, Map<String, dynamic> item, int index) {
    final tyreNo = item['tyreNumber']?.toString() ?? '—';
    final make = item['make']?.toString() ?? '—';
    final model = item['model']?.toString() ?? '—';
    final size = item['size']?.toString() ?? '—';

    return CommonItemCard(
      index: index + 1,
      title: tyreNo,
      subtitle: '$make • $model ($size)',
      onEdit: () {
        controller.startEditingTyre(index);
        _showAddOrEditTyreDialog(context, editIndex: index);
      },
      onDelete: () => _showDeleteTyreConfirmationDialog(context, index, tyreNo),
      child: AddedTyreCardContent(
        item: item,
        showSaleAmount: controller.isScrap,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STICKY BOTTOM ACTION BAR (USING REUSABLE CommonFormActionBar)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBottomActionBar(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      return CommonFormActionBar(
        onCancel: () => Get.back(),
        saveDraftLabel: controller.isEditMode.value ? 'Update' : 'Save',
        onSaveDraft: () => controller.submitForm(isSubmit: false),
        isSavingDraft: controller.isSavingDraft.value,
        onSubmit: () {
          if (!controller.validateForm(isSubmit: true)) return;
          showCommonConfirmationDialog(
            context: context,
            title: 'Confirm Submit Header',
            message: 'Confirm Submit Order',
            confirmText: 'Yes',
            cancelText: 'No',
            confirmColor: theme.primaryColor,
            confirmTextColor: Colors.white,
            icon: Icons.warning_amber_rounded,
            onConfirm: () {
              controller.submitForm(isSubmit: true);
            },
          );
        },
        isSubmitting: controller.isSubmitting.value,
      );
    });
  }
}
