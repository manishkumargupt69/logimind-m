import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import 'package:transportation/features/vendorPortal/equipments/controller/vendor_equipment_form_controller.dart';

class VendorEquipmentFormScreen extends GetView<VendorEquipmentFormController> {
  const VendorEquipmentFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Obx(
      () => Scaffold(
        backgroundColor: Get.isDarkMode ? AppColors.black : const Color(0xFFF8FAFC),
        appBar: GradientAppBar(
          title: controller.isEditing.value ? 'Edit Equipment' : 'Add Equipment',
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Handling Equipments Dropdown
                LazyMockupSearchableDropdown<String>(
                  label: 'Handling Equipments',
                  hint: 'Select Equipment',
                  isRequired: true,
                  value: controller.selectedEquipmentId.value.isEmpty
                      ? null
                      : controller.selectedEquipmentId.value,
                  endpoint: Endpoints.searchItem(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: controller.selectedEquipmentId.value.isEmpty
                      ? null
                      : {
                          'id': controller.selectedEquipmentId.value,
                          'nameCode': controller.selectedEquipmentName.value,
                        },
                  payload: const {
                    "page": 1,
                    "limit": 100,
                    "sortBy": "nameCode",
                    "sortOrder": "asc",
                    "filters": {
                      "itemType": {"codeValue": "Equipment"},
                      "serialNumber": true,
                    },
                    "select": {
                      "id": true,
                      "nameCode": true,
                      "itemName": true,
                      "itemCode": true,
                    },
                  },
                  onChanged: (val) {
                    controller.selectedEquipmentId.value = val ?? '';
                  },
                  onOptionSelected: (opt) {
                    controller.selectedEquipmentId.value =
                        opt?['id']?.toString() ?? '';
                    controller.selectedEquipmentName.value =
                        opt?['nameCode']?.toString() ??
                            opt?['itemName']?.toString() ??
                            opt?['itemCode']?.toString() ??
                            '';
                  },
                ),
                const SizedBox(height: 18),

                // 2. Serial Numbers Input Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: 'SERIAL NUMBERS',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          letterSpacing: 1.1,
                          color: theme.colorScheme.primary,
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ],
                      ),
                    ),
                    if (controller.serials.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Quantity: ${controller.serials.length}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Serial Input Field
                CustomTextField(
                  controller: controller.serialInputController,
                  focusNode: controller.serialInputFocusNode,
                  hintText: 'Enter serial and press Enter or comma',
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => controller.addSerialFromInput(),
                  onChanged: (val) {
                    if (val.contains(',') || val.contains(';')) {
                      controller.addSerialFromInput();
                    }
                  },
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: controller.addSerialFromInput,
                      tooltip: 'Add Serial',
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Serial Tags List or Empty State
                if (controller.serials.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tag_outlined,
                          size: 28,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'No serial numbers added yet',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Type a serial number and press enter, comma, or "+"',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Added Serials (${controller.serials.length})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          GestureDetector(
                            onTap: controller.clearAllSerials,
                            child: Text(
                              'Clear All',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.serials
                              .asMap()
                              .entries
                              .map((entry) {
                            final index = entry.key;
                            final serial = entry.value;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: primaryColor.withValues(alpha: 0.3),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    serial,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => controller.removeSerial(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomActionBar(context),
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF26394D).withValues(alpha: 0.12),
            offset: const Offset(0, -10),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    foregroundColor: Colors.grey.shade700,
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed:
                      controller.isSubmitting.value ? null : controller.submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.save_outlined, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              controller.isEditing.value ? 'Update' : 'Save',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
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
    );
  }
}

