import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/constants/uom_enums.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/dropdowns/custom_dropdown.dart';
import 'default_uom_controller.dart';

class DefaultUomScreen extends StatelessWidget {
  const DefaultUomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DefaultUomController());
    final theme = Theme.of(context);
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Default UOM',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => controller.cancel(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    context.theme.scaffoldBackgroundColor,
                    Colors.black87,
                  ]
                : [
                    Colors.deepPurple.shade50.withValues(alpha: 0.3),
                    Colors.white,
                  ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? theme.cardColor
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20.0),
                  child: Obx(() {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Weight Unit
                        CustomDropdown<WeightUnit>(
                          label: 'Default Weight Unit',
                          isRequired: true,
                          value: controller.selectedWeightUnit.value,
                          items: WeightUnit.values.map((unit) {
                            return DropdownMenuItem<WeightUnit>(
                              value: unit,
                              child: Text(
                                unit.displayName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) controller.setWeightUnit(val);
                          },
                        ),
                        const SizedBox(height: 20),

                        // 2. Volume Unit
                        CustomDropdown<VolumeUnit>(
                          label: 'Default Volume Unit',
                          isRequired: true,
                          value: controller.selectedVolumeUnit.value,
                          items: VolumeUnit.values.map((unit) {
                            return DropdownMenuItem<VolumeUnit>(
                              value: unit,
                              child: Text(
                                unit.displayName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) controller.setVolumeUnit(val);
                          },
                        ),
                        const SizedBox(height: 20),

                        // 3. Distance Unit
                        CustomDropdown<DistanceUnit>(
                          label: 'Default Distance Unit',
                          isRequired: true,
                          value: controller.selectedDistanceUnit.value,
                          items: DistanceUnit.values.map((unit) {
                            return DropdownMenuItem<DistanceUnit>(
                              value: unit,
                              child: Text(
                                unit.displayName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) controller.setDistanceUnit(val);
                          },
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),

            // Action Buttons Bar (Cancel, Reset, Submit)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? theme.cardColor : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? theme.dividerColor.withValues(alpha: 0.2)
                        : Colors.grey.shade200,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Obx(() {
                  return Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: CommonFormButton(
                          onPressed: () => controller.cancel(),
                          label: 'Cancel',
                          icon: Icons.close,
                          backgroundColor: Colors.transparent,
                          foregroundColor: const Color(0xFFD97706),
                          borderSide: const BorderSide(
                            color: Color(0xFFF59E0B),
                            width: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Reset Button
                      Expanded(
                        child: CommonFormButton(
                          onPressed: () => controller.resetToDefaults(),
                          label: 'Reset',
                          icon: Icons.refresh_rounded,
                          backgroundColor: const Color(0xFFF59E0B),
                          foregroundColor: Colors.white,
                          isElevated: true,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Submit Button
                      Expanded(
                        child: CommonFormButton.submit(
                          onPressed: () => controller.submit(),
                          label: 'Submit',
                          isLoading: controller.isSubmitting.value,
                          backgroundColor: const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
