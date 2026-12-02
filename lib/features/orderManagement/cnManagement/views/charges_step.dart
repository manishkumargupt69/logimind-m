import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../controllers/cn_form_controller.dart';

class ChargesStep extends StatefulWidget {
  final CnFormController controller;

  const ChargesStep({super.key, required this.controller});

  @override
  State<ChargesStep> createState() => _ChargesStepState();
}

class _ChargesStepState extends State<ChargesStep> {
  bool _isChargesListExpanded = false;
  bool _isDocumentsListExpanded = false;
  bool _isInstructionsListExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;

    Widget buildSummaryItem(String label, String value, {Color? valueColor, CrossAxisAlignment alignment = CrossAxisAlignment.start}) {
      return Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: valueColor ?? const Color(0xFF1E293B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =================== SECTION 1: CHARGES ===================
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _isChargesListExpanded = !_isChargesListExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Obx(() {
                        final count = controller.charges.length;
                        return Row(
                          children: [
                            Text(
                              'Added Charges',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0369A1),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              _isChargesListExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: Colors.grey.shade500,
                              size: 20,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    controller.clearChargeForm();
                    _showChargeFormDialog(context, controller);
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text(
                    'Add Charge',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                    foregroundColor: theme.colorScheme.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    minimumSize: const Size(0, 42),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(() {
              final count = controller.charges.length;
              return AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isChargesListExpanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Charge Summary Box (2 lines, 3 columns each)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: buildSummaryItem('Total Weight (Ton)', controller.totalWeightInTons.toStringAsFixed(3))),
                                    Expanded(child: buildSummaryItem('Total Distance (KM)', controller.totalDistanceKm.toStringAsFixed(3), alignment: CrossAxisAlignment.center)),
                                    Expanded(child: buildSummaryItem('Total Volume (CFT)', controller.totalVolumeCft.toStringAsFixed(3), alignment: CrossAxisAlignment.end)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(child: buildSummaryItem('Total Charge Value', '₹${controller.totalChargeValue.toStringAsFixed(2)}')),
                                    Expanded(child: buildSummaryItem('Total Tax Value', '₹${controller.totalTaxValue.toStringAsFixed(2)}', alignment: CrossAxisAlignment.center)),
                                    Expanded(child: buildSummaryItem(
                                      'Total Amount', 
                                      '₹${controller.totalChargeAmount.toStringAsFixed(2)}', 
                                      valueColor: theme.colorScheme.primary,
                                      alignment: CrossAxisAlignment.end,
                                    )),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (count == 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                ),
                              ),
                              child: Text(
                                'No charges added yet',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: count,
                              itemBuilder: (context, index) {
                                final c = controller.charges[index];
                                return _ChargeCardItem(
                                  index: index,
                                  charge: c,
                                  controller: controller,
                                  onShowDetails: () => _showChargeDetailsDialog(context, c),
                                  onEdit: () {
                                    controller.editCharge(index);
                                    _showChargeFormDialog(context, controller, editIndex: index);
                                  },
                                );
                              },
                            ),
                          const SizedBox(height: 12),
                        ],
                      )
                    : const SizedBox.shrink(),
              );
            }),
          ),

          // =================== SECTION 2: DOCUMENTS ===================
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _isDocumentsListExpanded = !_isDocumentsListExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Obx(() {
                        final count = controller.documents.length;
                        return Row(
                          children: [
                            Text(
                              'Added Documents',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0369A1),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              _isDocumentsListExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: Colors.grey.shade500,
                              size: 20,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    controller.clearDocumentForm();
                    _showDocumentFormDialog(context, controller);
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text(
                    'Add Document',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                    foregroundColor: theme.colorScheme.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    minimumSize: const Size(0, 42),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(() {
              final count = controller.documents.length;
              return AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isDocumentsListExpanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (count == 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                ),
                              ),
                              child: Text(
                                'No documents added yet',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: count,
                              itemBuilder: (context, index) {
                                final d = controller.documents[index];
                                return _DocumentCardItem(
                                  index: index,
                                  doc: d,
                                  controller: controller,
                                  onShowDetails: () => _showDocumentDetailsDialog(context, d),
                                  onEdit: () {
                                    controller.editDocument(index);
                                    _showDocumentFormDialog(context, controller, editIndex: index);
                                  },
                                );
                              },
                            ),
                          const SizedBox(height: 12),
                        ],
                      )
                    : const SizedBox.shrink(),
              );
            }),
          ),

          // =================== SECTION 3: INSTRUCTIONS ===================
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _isInstructionsListExpanded = !_isInstructionsListExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Obx(() {
                        final count = controller.instructions.length;
                        return Row(
                          children: [
                            Text(
                              'Added Instructions',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0369A1),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              _isInstructionsListExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: Colors.grey.shade500,
                              size: 20,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    controller.clearInstructionForm();
                    _showInstructionFormDialog(context, controller);
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text(
                    'Add Instruction',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                    foregroundColor: theme.colorScheme.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    minimumSize: const Size(0, 42),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(() {
              final count = controller.instructions.length;
              return AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isInstructionsListExpanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (count == 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                ),
                              ),
                              child: Text(
                                'No instructions added yet',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: count,
                              itemBuilder: (context, index) {
                                final it = controller.instructions[index];
                                return _InstructionCardItem(
                                  index: index,
                                  it: it,
                                  controller: controller,
                                  onShowDetails: () => _showInstructionDetailsDialog(context, it),
                                  onEdit: () {
                                    controller.editInstruction(index);
                                    _showInstructionFormDialog(context, controller, editIndex: index);
                                  },
                                );
                              },
                            ),
                          const SizedBox(height: 12),
                        ],
                      )
                    : const SizedBox.shrink(),
              );
            }),
          ),
        ],
      ),
    );
  }
  void _showChargeDetailsDialog(BuildContext context, Map<String, dynamic> charge) {
    final serviceNames = (charge['servicesIncludedNames'] as List?)?.cast<String>() ?? [];

    CommonDetailsDialog.show(
      context,
      title: (charge['chargeName'] ?? 'Charge Details').toString().trim(),
      details: [
        CommonDetailItem('Chargeable', (charge['chargeable'] ?? '').toString()),
        CommonDetailItem('Rate Basis', (charge['rateBasis'] ?? '').toString()),
        CommonDetailItem('Charge Rate', (charge['chargeRate'] ?? '').toString()),
        CommonDetailItem('Charge Value', (charge['chargeValue'] ?? '').toString()),
        CommonDetailItem('Tax Value', (charge['taxValue'] ?? '').toString().isNotEmpty ? "${charge['taxValue']} (${charge['taxRate'] ?? ''}%)" : ''),
        CommonDetailItem('Total Amount', (charge['totalAmount'] ?? '').toString()),
      ],
      extraContent: serviceNames.isEmpty ? null : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Services Included:',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: serviceNames.map((sName) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9), // Slate 100
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)), // Slate 200
                ),
                child: Text(
                  sName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF334155), // Slate 700
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showChargeFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    void handleFormSubmit({required bool andClose}) {
      final typeId = (controller.selectedChargeTypeId.value ?? '').trim();
      final chargeableId = (controller.selectedChargeableId.value ?? '').trim();
      final rateBasisId = (controller.selectedRateBasisId.value ?? '').trim();
      final rateText = controller.chargeRateController.text.trim();
      final valueText = controller.chargeValueController.text.trim();
      final rate = double.tryParse(rateText) ?? 0.0;
      final value = double.tryParse(valueText) ?? 0.0;

      if (typeId.isEmpty) {
        SnackbarHelper.showError(
          'Please select a Charge Type',
          title: 'Validation Error',
        );
        return;
      }
      if (rateText.isEmpty || rate <= 0) {
        SnackbarHelper.showError(
          'Please enter a valid Charge Rate',
          title: 'Validation Error',
        );
        return;
      }
      if (chargeableId.isEmpty) {
        SnackbarHelper.showError(
          'Please select Chargeable',
          title: 'Validation Error',
        );
        return;
      }
      if (rateBasisId.isEmpty) {
        SnackbarHelper.showError(
          'Please select Rate Basis',
          title: 'Validation Error',
        );
        return;
      }
      if (valueText.isEmpty || value <= 0) {
        SnackbarHelper.showError(
          'Please enter a valid Charge Value',
          title: 'Validation Error',
        );
        return;
      }

      final taxText = controller.taxValueController.text.trim();
      final tax = double.tryParse(taxText);
      if (taxText.isEmpty || tax == null || tax < 0) {
        SnackbarHelper.showError(
          'Please enter a valid Tax Value',
          title: 'Validation Error',
        );
        return;
      }

      if (controller.selectedChargeTaxRate.value == null) {
        SnackbarHelper.showError(
          'Please enter a valid Tax Rate',
          title: 'Validation Error',
        );
        return;
      }

      if (controller.selectedServicesIncluded.contains(typeId)) {
        Get.snackbar(
          'Validation Error',
          'The same item cannot be selected as both Charge Type and Services Included.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
        return;
      }

      final wasEditing = isEditing;
      controller.addCharge();

      if (andClose) {
        Navigator.pop(context);
      }

      // Toast notification confirming addition
      SnackbarHelper.showSuccess(
        wasEditing ? 'Charge updated successfully.' : 'Charge added successfully.',
      );
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              final fieldW = dialogConstraints.maxWidth - 32;

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Header Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEditing ? 'Edit Charge' : 'Add Charge',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearChargeForm();
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable form fields area
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          children: [
                            Obx(() => SizedBox(
                              width: fieldW,
                              child: LazyMockupSearchableDropdown<String>(
                                label: 'Charge Type *',
                                hint: 'Select Charge Type',
                                value: controller.selectedChargeTypeId.value,
                                endpoint: Endpoints.searchItem(),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                payload: const {
                                  'sortBy': 'nameCode',
                                  'sortOrder': 'asc',
                                  'filters': {
                                    'goodsService': {'codeValue': 'Services'},
                                    'itemType': {'codeValue': 'Service'},
                                  },
                                  'include': {
                                    'hsnSacCode': {
                                      'select': {'gstRate': true, 'hsnSacCode': true},
                                    },
                                  },
                                },
                                selectedOptionData: controller.selectedChargeTypeId.value == null
                                    ? null
                                    : {
                                        'id': controller.selectedChargeTypeId.value,
                                        'nameCode': controller.chargeTypeOptions.firstWhereOrNull((e) => e['id'] == controller.selectedChargeTypeId.value)?['value'] ?? '',
                                      },
                                onChanged: (val) {
                                  if (val != null && val.isNotEmpty && controller.selectedServicesIncluded.contains(val)) {
                                    SnackbarHelper.showError(
                                      'The same item cannot be selected as both Charge Type and Services Included.',
                                      title: 'Validation Error',
                                    );
                                    controller.update();
                                    return;
                                  }
                                  controller.selectChargeType(val);
                                },
                                onOptionSelected: (opt) {
                                  if (opt is Map) {
                                    final val = opt['id']?.toString();
                                    if (val != null && val.isNotEmpty && controller.selectedServicesIncluded.contains(val)) {
                                      return;
                                    }
                                    final hsnSac = opt['hsnSacCode'];
                                    final gstRate = hsnSac is Map ? (hsnSac['gstRate'] is num ? (hsnSac['gstRate'] as num).toDouble() : 0.0) : 0.0;
                                    controller.selectedChargeTaxRate.value = gstRate;
                                  }
                                },
                              ),
                            )),
                            SizedBox(
                              width: fieldW,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'Charge Rate',
                                      isRequired: true,
                                      hintText: 'Enter Charge Rate',
                                      controller: controller.chargeRateController,
                                      keyboardType: const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.]'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Obx(() => SearchableDropdown<String>(
                                      label: 'Chargeable *',
                                      hint: 'Select Chargeable',
                                      value: controller.selectedChargeableId.value,
                                      items: controller.chargeableOptions
                                          .map((e) => SearchableDropdownItem(
                                                value: e['id']?.toString() ?? '',
                                                label: e['value']?.toString() ?? '',
                                              ))
                                          .toList(),
                                      onChanged: (v) => controller.selectChargeable(v),
                                    )),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Obx(() => LazyMockupSearchableDropdown<String>(
                                      label: 'Rate Basis *',
                                      hint: 'Select Rate Basis',
                                      value: controller.selectedRateBasisId.value,
                                      endpoint: Endpoints.searchUom(),
                                      payload: const {
                                        'sortBy': 'options',
                                        'sortOrder': 'asc',
                                        'filters': {
                                          'type': {'codeValue': 'Contract'},
                                        },
                                        'include': {
                                          'optionDetails': true,
                                        },
                                      },
                                      optionLabel: 'nameCode',
                                      optionValue: 'id',
                                      labelField: 'nameCode',
                                      selectedOptionData: controller.selectedRateBasisId.value == null
                                          ? null
                                          : {
                                              'id': controller.selectedRateBasisId.value,
                                              'nameCode': controller.rateBasisOptions.firstWhereOrNull((e) => e['id'] == controller.selectedRateBasisId.value)?['value'] ?? '',
                                            },
                                      responseTransform: (res) {
                                        final raw = (res?['data']?['data'] as List?) ?? const [];
                                        final list = <Map<String, dynamic>>[];
                                        for (final uom in raw.whereType<Map>()) {
                                          final optionDetails = uom['optionDetails'];
                                          if (optionDetails is List) {
                                            for (final opt in optionDetails.whereType<Map>()) {
                                              final value = opt['value']?.toString() ?? '';
                                              final alias = opt['aliasName']?.toString() ?? '';
                                              if (value.isNotEmpty) {
                                                list.add({
                                                  'id': value,
                                                  'nameCode': alias.isNotEmpty ? alias : value,
                                                });
                                              }
                                            }
                                          }
                                        }
                                        return list;
                                      },
                                      onChanged: (val) {
                                        controller.selectRateBasis(val);
                                      },
                                    )),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'Charge Value',
                                      isRequired: true,
                                      hintText: 'Enter Charge Value',
                                      controller: controller.chargeValueController,
                                      keyboardType: const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.]'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Obx(() => SizedBox(
                              width: fieldW,
                              child: LazyMockupMultiSearchableDropdown<String>(
                                label: 'Services Included',
                                hint: 'Select Services',
                                values: controller.selectedServicesIncluded.toList(),
                                endpoint: Endpoints.searchItem(),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                payload: const {
                                  'sortBy': 'nameCode',
                                  'sortOrder': 'asc',
                                  'filters': {
                                    'goodsService': {'codeValue': 'Services'},
                                    'itemType': {'codeValue': 'Service'},
                                  },
                                  'include': {
                                    'hsnSacCode': {
                                      'select': {'gstRate': true, 'hsnSacCode': true},
                                    },
                                  },
                                },
                                selectedOptionsData: controller.selectedServicesIncluded
                                    .map((id) => {
                                          'id': id,
                                          'nameCode': controller.chargeTypeOptions.firstWhereOrNull((e) => e['id'] == id)?['value'] ?? '',
                                        })
                                    .toList(),
                                onChanged: (vals) {
                                  if (controller.selectedChargeTypeId.value != null && vals.contains(controller.selectedChargeTypeId.value)) {
                                    SnackbarHelper.showError(
                                      'The same item cannot be selected as both Charge Type and Services Included.',
                                      title: 'Validation Error',
                                    );
                                    final filtered = vals.where((v) => v != controller.selectedChargeTypeId.value).toList();
                                    controller.selectedServicesIncluded.assignAll(filtered);
                                    controller.update();
                                    return;
                                  }
                                  controller.selectedServicesIncluded.assignAll(vals);
                                },
                              ),
                            )),
                            SizedBox(
                              width: fieldW,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'Tax Value',
                                      isRequired: true,
                                      hintText: 'Enter Tax Value',
                                      controller: controller.taxValueController,
                                      keyboardType: const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.]'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Obx(() => CustomReadOnlyField(
                                      label: 'Tax Rate (%)',
                                      value: controller.selectedChargeTaxRate.value == null
                                          ? '—'
                                          : '${controller.selectedChargeTaxRate.value!.toStringAsFixed(2)}%',
                                      isRequired: true,
                                    )),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: AnimatedBuilder(
                                animation: Listenable.merge([
                                  controller.chargeValueController,
                                  controller.taxValueController,
                                ]),
                                builder: (context, _) {
                                  final chargeValue = double.tryParse(
                                        controller.chargeValueController.text.trim(),
                                      ) ??
                                      0;
                                  final taxValue = double.tryParse(
                                        controller.taxValueController.text.trim(),
                                      ) ??
                                      0;
                                  final total = chargeValue + taxValue;
                                  return CustomReadOnlyField(
                                    label: 'Total Amount',
                                    value: total.toStringAsFixed(2),
                                    isRequired: false,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Dialog Footer buttons
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              controller.clearChargeForm();
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              foregroundColor: Colors.grey.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Save Button (adds/updates item, clears form, dialog stays open)
                              ElevatedButton(
                                onPressed: () => handleFormSubmit(andClose: false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: colorScheme.primary,
                                  elevation: 0,
                                  side: BorderSide(color: colorScheme.primary, width: 1.0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                ),
                                child: const Text(
                                  'Save',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Save & Close Button (adds/updates item, closes dialog)
                              ElevatedButton(
                                onPressed: () => handleFormSubmit(andClose: true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                ),
                                child: Text(
                                  isEditing ? 'Update & Close' : 'Save & Close',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
  // =================== DOCUMENT FORM DIALOG ===================
  void _showDocumentFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Header Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEditing ? 'Edit Document' : 'Add New Document',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearDocumentForm();
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable form fields area
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Field 1: Transaction Document Type
                            Obx(() => SearchableDropdown<String>(
                              label: 'Transaction Document',
                              hint: 'Select Document Type',
                              value: controller.selectedTransactionDocumentId.value,
                              items: controller.transactionDocumentOptions
                                  .map((e) => SearchableDropdownItem(
                                        value: e['id']?.toString() ?? '',
                                        label: e['value']?.toString() ?? '',
                                      ))
                                  .toList(),
                              onChanged: (id) {
                                controller.selectTransactionDocument(id);
                              },
                            )),
                            const SizedBox(height: 12),

                            // Field 2: Document Number *
                            CustomTextField(
                              controller: controller.documentNumberController,
                              label: 'Document Number',
                              isRequired: true,
                              hintText: 'Enter Document Number',
                            ),
                            const SizedBox(height: 12),

                            // Field 3: Description
                            CustomTextField(
                              controller: controller.documentDescriptionController,
                              label: 'Description',
                              hintText: 'Enter Description (Optional)',
                            ),
                            const SizedBox(height: 16),

                            // File Picker Action (Upload Files Button)
                            Obx(() {
                              final typeSelected = (controller.selectedTransactionDocumentId.value ?? '').isNotEmpty;
                              return AnimatedBuilder(
                                animation: controller.documentNumberController,
                                builder: (context, _) {
                                  final enabled = typeSelected && controller.documentNumberController.text.trim().isNotEmpty;
                                  return ElevatedButton.icon(
                                    onPressed: enabled
                                        ? () => controller.pickDocumentFile(context)
                                        : () {
                                            SnackbarHelper.showWarning(
                                              'Select document type and enter document number first',
                                              title: 'Error',
                                            );
                                          },
                                    icon: const Icon(Icons.upload_file, size: 16),
                                    label: const Text('Upload Files', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: enabled ? colorScheme.primary : Colors.grey.shade300,
                                      foregroundColor: enabled ? Colors.white : Colors.grey.shade500,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                            const SizedBox(height: 16),

                            // Uploaded Files / Mini Previews Area
                            Obx(() {
                              final editIdx = controller.editingDocumentIndex.value;
                              final existingDoc = (editIdx != null && editIdx >= 0 && editIdx < controller.documents.length)
                                  ? controller.documents[editIdx]
                                  : null;
                              final existingFiles = (existingDoc != null && existingDoc['files'] is List)
                                  ? (existingDoc['files'] as List)
                                  : [];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'UPLOADED FILES',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (controller.documentFiles.isEmpty && existingFiles.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: theme.colorScheme.outlineVariant,
                                        ),
                                      ),
                                      child: Text(
                                        'No files uploaded',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    )
                                  else
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        // A. Remote files
                                        ...existingFiles.map((f) {
                                          if (f is! Map) return const SizedBox.shrink();
                                          final path = f['path']?.toString() ?? '';
                                          final fileId = f['id']?.toString() ?? '';
                                          final docToUpdate = existingDoc!;
                                          return _buildMiniFilePreview(path, () {
                                            if (fileId.isNotEmpty && path.startsWith('http')) {
                                              controller.deleteAttachment(fileId);
                                            }
                                            final filesList = List<Map<String, dynamic>>.from(docToUpdate['files']);
                                            filesList.remove(f);
                                            docToUpdate['files'] = filesList;
                                            controller.update();
                                            controller.documents.refresh();
                                          });
                                        }),
                                        // B. Local files
                                        ...controller.documentFiles.map(
                                          (f) => _buildMiniFilePreview(f.path, () {
                                            controller.documentFiles.remove(f);
                                          }),
                                        ),
                                      ],
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                    // Dialog Footer buttons
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              controller.clearDocumentForm();
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              foregroundColor: Colors.grey.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Obx(() {
                            final okType = (controller.selectedTransactionDocumentId.value ?? '').isNotEmpty;
                            final editIdx = controller.editingDocumentIndex.value;
                            final existingDoc = (editIdx != null && editIdx >= 0 && editIdx < controller.documents.length)
                                ? controller.documents[editIdx]
                                : null;
                            final existingFiles = (existingDoc != null && existingDoc['files'] is List)
                                ? (existingDoc['files'] as List)
                                : [];

                            final okFiles = controller.documentFiles.isNotEmpty || existingFiles.isNotEmpty;

                            return AnimatedBuilder(
                              animation: controller.documentNumberController,
                              builder: (context, _) {
                                final okNo = controller.documentNumberController.text.trim().isNotEmpty;
                                final canSave = okType && okNo && okFiles;

                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addDocument();
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Document updated successfully.' : 'Document added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: colorScheme.primary,
                                        elevation: 0,
                                        side: canSave ? BorderSide(color: colorScheme.primary, width: 1.0) : BorderSide(color: Colors.grey.shade300),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(17),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: const Text(
                                        'Save',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addDocument();
                                              Navigator.pop(context);
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Document updated successfully.' : 'Document added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colorScheme.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(17),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: Text(
                                        isEditing ? 'Update & Close' : 'Save & Close',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // =================== DOCUMENT DETAILS DIALOG ===================
  void _showDocumentDetailsDialog(BuildContext context, Map<String, dynamic> doc) {
    final controller = widget.controller;
    final docId = doc['id']?.toString() ?? '';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Obx(() {
                  final currentDoc = controller.documents.firstWhereOrNull((d) => d['id']?.toString() == docId) ?? doc;
                  final type = (currentDoc['transactionDocument'] ?? '').toString();
                  final number = (currentDoc['documentNumber'] ?? '').toString();
                  final desc = (currentDoc['description'] ?? '').toString();

                  final docFilesList = (currentDoc['files'] is List)
                      ? List<Map<String, dynamic>>.from(currentDoc['files'] as List)
                      : <Map<String, dynamic>>[];

                  if (docFilesList.isEmpty) {
                    Future.microtask(() => Navigator.of(context).pop());
                    return const SizedBox.shrink();
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                type.isNotEmpty ? type : 'Document Details',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 16, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (number.isNotEmpty) ...[
                                Text(
                                  'DOCUMENT NUMBER',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  number,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (desc.isNotEmpty) ...[
                                Text(
                                  'DESCRIPTION',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  desc,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              Text(
                                'FILES (${docFilesList.length})',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: docFilesList.length,
                                itemBuilder: (ctx, fileIdx) {
                                  final fileItem = docFilesList[fileIdx];
                                  final path = fileItem['path']?.toString() ?? '';
                                  final fileName = fileItem['name']?.toString() ?? 'Unnamed File';
                                  final fileId = fileItem['id']?.toString() ?? '';

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        _buildLargeImagePreview(path, fileName),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _buildCircleActionButton(
                                                icon: Icons.download_rounded,
                                                color: Colors.white,
                                                backgroundColor: Colors.black.withValues(alpha: 0.5),
                                                onTap: () => _downloadAndShareFile(context, path, fileName),
                                              ),
                                              const SizedBox(width: 8),
                                              _buildCircleActionButton(
                                                icon: Icons.delete_outline_rounded,
                                                color: Colors.white,
                                                backgroundColor: Colors.red.withValues(alpha: 0.8),
                                                onTap: () {
                                                  if (fileId.isNotEmpty && path.startsWith('http')) {
                                                    controller.deleteAttachment(fileId);
                                                  }
                                                  if (!path.startsWith('http')) {
                                                    controller.documentFiles.removeWhere((file) => file.path == path);
                                                  }
                                                  final filesList = List<Map<String, dynamic>>.from(currentDoc['files']);
                                                  filesList.removeAt(fileIdx);
                                                  currentDoc['files'] = filesList;
                                                  controller.update();
                                                  controller.documents.refresh();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                foregroundColor: Colors.grey.shade700,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text(
                                'Close',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              );
            },
          ),
        );
      },
    );
  }

  // =================== FILE DOWNLOAD / PREVIEW HELPERS ===================
  Future<void> _downloadAndShareFile(BuildContext context, String path, String fileName) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      if (path.startsWith('http')) {
        final response = await http.get(Uri.parse(path));
        if (context.mounted) {
          Navigator.of(context).pop();
        }

        if (response.statusCode == 200) {
          final tempDir = await getTemporaryDirectory();
          final tempFile = File('${tempDir.path}/$fileName');
          await tempFile.writeAsBytes(response.bodyBytes);
          await Share.shareXFiles([XFile(tempFile.path)], text: fileName);
        } else {
          SnackbarHelper.showError('Failed to download file from server');
        }
      } else {
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        final file = File(path);
        if (file.existsSync()) {
          await Share.shareXFiles([XFile(path)], text: fileName);
        } else {
          SnackbarHelper.showError('Local file does not exist');
        }
      }
    } catch (e) {
      if (context.mounted) {
        try {
          Navigator.of(context).pop();
        } catch (_) {}
      }
      SnackbarHelper.showError('Could not share file: $e');
    }
  }

  Widget _buildMiniFilePreview(String path, VoidCallback onDelete) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildImagePreview(path, 60),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 10, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLargeImagePreview(String path, String fileName) {
    final isImage = path.toLowerCase().endsWith('.jpg') ||
        path.toLowerCase().endsWith('.jpeg') ||
        path.toLowerCase().endsWith('.png') ||
        path.toLowerCase().endsWith('.webp') ||
        path.startsWith('http');
    if (!isImage && path.isNotEmpty) {
      return Container(
        width: double.infinity,
        height: 150,
        color: Colors.grey[100],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.insert_drive_file, size: 48, color: Colors.blue),
              const SizedBox(height: 8),
              Text(fileName, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: double.infinity,
        height: 250,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const SizedBox(
            height: 250,
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          width: double.infinity,
          height: 150,
          color: Colors.grey[200],
          child: const Center(
            child: Icon(Icons.broken_image, color: Colors.grey, size: 36),
          ),
        ),
      );
    } else {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: double.infinity,
          height: 250,
          fit: BoxFit.contain,
        );
      } else {
        return Container(
          width: double.infinity,
          height: 150,
          color: Colors.grey[100],
          child: const Center(
            child: Icon(Icons.description, color: Colors.grey, size: 36),
          ),
        );
      }
    }
  }

  Widget _buildCircleActionButton({
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  // =================== INSTRUCTION FORM DIALOG ===================
  void _showInstructionFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEditing ? 'Edit Instruction' : 'Add New Instruction',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearInstructionForm();
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Obx(() => LazyMockupSearchableDropdown<String>(
                              label: 'Instruction Type *',
                              hint: 'Select Instruction Type',
                              value: controller.selectedInstructionTypeId.value,
                              endpoint: Endpoints.searchGeneralCode(),
                              optionLabel: 'codeValue',
                              optionValue: 'id',
                              labelField: 'codeValue',
                              payload: const {
                                'sortBy': 'codeValue',
                                'sortOrder': 'asc',
                                'filters': {'codeType': 'InstructionType'},
                              },
                              selectedOptionData: controller.selectedInstructionTypeId.value == null
                                  ? null
                                  : {
                                      'id': controller.selectedInstructionTypeId.value,
                                      'codeValue': controller.instructionTypeOptions.firstWhereOrNull((e) => e['id'] == controller.selectedInstructionTypeId.value)?['value'] ?? '',
                                    },
                              onChanged: (val) {
                                controller.selectInstructionType(val);
                              },
                              onOptionSelected: (opt) {
                                if (opt is Map) {
                                  final option = {
                                    'id': opt['id']?.toString() ?? '',
                                    'value': opt['codeValue']?.toString() ?? '',
                                  };
                                  if (!controller.instructionTypeOptions.any((e) => e['id'] == option['id'])) {
                                    controller.instructionTypeOptions.add(option);
                                  }
                                }
                              },
                            )),
                            const SizedBox(height: 12),
                            Obx(() {
                              final typeSelected = (controller.selectedInstructionTypeId.value ?? '').isNotEmpty;
                              final isLoading = controller.isLoadingInstructionNames.value;
                              final enabled = typeSelected && !isLoading;

                              return Opacity(
                                opacity: enabled ? 1.0 : 0.55,
                                child: IgnorePointer(
                                  ignoring: !enabled,
                                  child: LazyMockupSearchableDropdown<String>(
                                    label: 'Instruction Name *',
                                    hint: isLoading ? 'Loading...' : 'Select Instruction',
                                    value: controller.selectedInstructionNameId.value,
                                    endpoint: Endpoints.searchInstruction(),
                                    optionLabel: 'nameCode',
                                    optionValue: 'id',
                                    labelField: 'nameCode',
                                    payload: {
                                      'sortBy': 'name',
                                      'sortOrder': 'asc',
                                      'filters': {'instructionTypeId': controller.selectedInstructionTypeId.value ?? ''},
                                    },
                                    selectedOptionData: controller.selectedInstructionNameId.value == null
                                        ? null
                                        : {
                                            'id': controller.selectedInstructionNameId.value,
                                            'nameCode': controller.instructionNameOptions.firstWhereOrNull((e) => e['id'] == controller.selectedInstructionNameId.value)?['value'] ?? '',
                                          },
                                    onChanged: (val) {
                                      controller.selectInstructionName(val);
                                    },
                                    onOptionSelected: (opt) {
                                      if (opt is Map) {
                                        final option = {
                                          'id': opt['id']?.toString() ?? '',
                                          'value': opt['nameCode']?.toString() ?? opt['name']?.toString() ?? '',
                                          'plainName': opt['name']?.toString() ?? '',
                                          'description': opt['description']?.toString() ?? '',
                                        };
                                        if (!controller.instructionNameOptions.any((e) => e['id'] == option['id'])) {
                                          controller.instructionNameOptions.add(option);
                                        }
                                        
                                        // Auto populate description if available
                                        final desc = opt['description']?.toString() ?? '';
                                        if (desc.isNotEmpty) {
                                          controller.instructionDescriptionController.text = desc;
                                        }
                                      }
                                    },
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                            CustomTextField(
                              controller: controller.instructionDescriptionController,
                              label: 'Description *',
                              hintText: 'Enter Instruction Description',
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              controller.clearInstructionForm();
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              foregroundColor: Colors.grey.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Obx(() {
                            final okType = (controller.selectedInstructionTypeId.value ?? '').isNotEmpty;
                            final okName = (controller.selectedInstructionNameId.value ?? '').isNotEmpty;

                            return AnimatedBuilder(
                              animation: controller.instructionDescriptionController,
                              builder: (context, _) {
                                final okDesc = controller.instructionDescriptionController.text.trim().isNotEmpty;
                                final canSave = okType && okName && okDesc;

                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addInstruction();
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Instruction updated successfully.' : 'Instruction added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: colorScheme.primary,
                                        elevation: 0,
                                        side: canSave ? BorderSide(color: colorScheme.primary, width: 1.0) : BorderSide(color: Colors.grey.shade300),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(17),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: const Text(
                                        'Save',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addInstruction();
                                              Navigator.pop(context);
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Instruction updated successfully.' : 'Instruction added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colorScheme.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(17),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: Text(
                                        isEditing ? 'Update & Close' : 'Save & Close',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // =================== INSTRUCTION DETAILS DIALOG ===================
  void _showInstructionDetailsDialog(BuildContext context, Map<String, dynamic> it) {
    CommonDetailsDialog.show(
      context,
      title: (it['instructionName'] ?? 'Instruction Details').toString().trim(),
      details: [
        CommonDetailItem('Instruction Type', (it['instructionType'] ?? '').toString()),
        CommonDetailItem('Description', (it['description'] ?? '').toString()),
      ],
    );
  }
}

class _ChargeCardItem extends StatefulWidget {
  final int index;
  final Map<String, dynamic> charge;
  final CnFormController controller;
  final VoidCallback onShowDetails;
  final VoidCallback onEdit;

  const _ChargeCardItem({
    required this.index,
    required this.charge,
    required this.controller,
    required this.onShowDetails,
    required this.onEdit,
  });

  @override
  State<_ChargeCardItem> createState() => _ChargeCardItemState();
}

class _ChargeCardItemState extends State<_ChargeCardItem> {
  bool _isExpanded = true;

  Widget _buildInfoCol(
    String title,
    String value, {
    CrossAxisAlignment align = CrossAxisAlignment.start,
    Color? valueColor,
    FontWeight? valueWeight,
  }) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: valueWeight ?? FontWeight.w500,
            color: valueColor ?? Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.charge;
    final index = widget.index;
    final controller = widget.controller;

    final name = (c['chargeName'] ?? 'Charge').toString().trim();
    final chargeable = (c['chargeable'] ?? '').toString();
    final rateBasis = (c['rateBasis'] ?? '').toString();
    final rate = (c['chargeRate'] ?? '').toString();
    final chargeValue = (c['chargeValue'] ?? '').toString();
    final taxRate = (c['taxRate'] ?? '').toString();
    final taxValue = (c['taxValue'] ?? '').toString();
    final total = (c['totalAmount'] ?? '').toString();
    final serviceNames = (c['servicesIncludedNames'] as List?)?.cast<String>() ?? [];

    return Obx(() {
      final isEditingThis = controller.editingChargeIndex.value == index;

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEditingThis ? theme.colorScheme.primary : Colors.grey.shade200,
            width: isEditingThis ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40091E42), // rgba(9, 30, 66, 0.25)
              blurRadius: 8,
              spreadRadius: -2,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x14091E42), // rgba(9, 30, 66, 0.08)
              blurRadius: 0,
              spreadRadius: 1,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER BAR
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(11),
                    topRight: const Radius.circular(11),
                    bottomLeft: Radius.circular(_isExpanded ? 0 : 11),
                    bottomRight: Radius.circular(_isExpanded ? 0 : 11),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          // Index Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E7FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                color: Color(0xFF3730A3),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Title
                          Expanded(
                            child: Text(
                              name.isEmpty ? 'Charge' : name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF1E3A8A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Actions
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // View Details Button
                        GestureDetector(
                          onTap: widget.onShowDetails,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.visibility_outlined,
                              color: theme.colorScheme.primary,
                              size: 16,
                            ),
                          ),
                        ),
                        if (c['isSystem'] != true) ...[
                          const SizedBox(width: 8),
                          // Edit Button
                          GestureDetector(
                            onTap: widget.onEdit,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: Color(0xFF475569),
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Delete Button
                          GestureDetector(
                            onTap: () {
                              if (isEditingThis) {
                                controller.clearChargeForm();
                              }
                              controller.removeCharge(index);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFDC2626),
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        // Chevron Toggle Icon
                        Icon(
                          _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          color: const Color(0xFF64748B),
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // CONTENT BODY (Animated Collapse / Expand)
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _isExpanded
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onShowDetails,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Row 1: CHARGEABLE, RATE BASIS & CHARGE RATE
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCol('CHARGEABLE', chargeable),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCol(
                                    'RATE BASIS',
                                    rateBasis,
                                    align: CrossAxisAlignment.center,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCol(
                                    'CHARGE RATE',
                                    '₹$rate',
                                    align: CrossAxisAlignment.end,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Row 2: CHARGE VALUE, TAX VALUE & TOTAL AMOUNT
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCol('CHARGE VALUE', '₹$chargeValue'),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCol(
                                    'TAX VALUE',
                                    '₹$taxValue ($taxRate%)',
                                    align: CrossAxisAlignment.center,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCol(
                                    'TOTAL AMOUNT',
                                    '₹$total',
                                    align: CrossAxisAlignment.end,
                                    valueColor: theme.colorScheme.primary,
                                    valueWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            // Divider and Services Included
                            if (serviceNames.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                              const SizedBox(height: 12),
                              const Text(
                                'SERVICES INCLUDED',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: serviceNames.map((sName) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9), // Slate 100
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFE2E8F0)), // Slate 200
                                    ),
                                    child: Text(
                                      sName,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF334155), // Slate 700
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    });
  }
}

class _DocumentCardItem extends StatelessWidget {
  final int index;
  final Map<String, dynamic> doc;
  final CnFormController controller;
  final VoidCallback onShowDetails;
  final VoidCallback onEdit;

  const _DocumentCardItem({
    required this.index,
    required this.doc,
    required this.controller,
    required this.onShowDetails,
    required this.onEdit,
  });

  Widget _buildInfoCol(
    String title,
    String value, {
    CrossAxisAlignment align = CrossAxisAlignment.start,
    Color? valueColor,
    FontWeight? valueWeight,
  }) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: valueWeight ?? FontWeight.w500,
            color: valueColor ?? Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = (doc['transactionDocument'] ?? '').toString();
    final number = (doc['documentNumber'] ?? '').toString();
    final desc = (doc['description'] ?? '').toString();
    final files = (doc['files'] is List)
        ? (doc['files'] as List)
            .whereType<Map>()
            .map((m) => m['name']?.toString() ?? '')
            .where((s) => s.trim().isNotEmpty)
            .toList()
        : <String>[];

    final docFilesList = (doc['files'] is List)
        ? List<Map<String, dynamic>>.from(doc['files'] as List)
        : <Map<String, dynamic>>[];
    final firstFilePath = docFilesList.isNotEmpty
        ? docFilesList.first['path']?.toString() ?? ''
        : '';

    return Obx(() {
      final isEditingThis = controller.editingDocumentIndex.value == index;

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEditingThis ? theme.colorScheme.primary : Colors.grey.shade200,
            width: isEditingThis ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40091E42),
              blurRadius: 8,
              spreadRadius: -2,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x14091E42),
              blurRadius: 0,
              spreadRadius: 1,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: theme.colorScheme.primary.withValues(alpha: 0.06),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#${index + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        type.isNotEmpty ? type : 'Document',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: onShowDetails,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.visibility_outlined,
                            color: theme.colorScheme.primary,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF475569),
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          if (isEditingThis) {
                            controller.clearDocumentForm();
                          }
                          controller.removeDocument(index);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShowDetails,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _buildImagePreview(firstFilePath, 64),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCol('DOCUMENT NUMBER', number.isNotEmpty ? number : '-'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCol(
                                  'FILES COUNT',
                                  '${files.length} file(s)',
                                  align: CrossAxisAlignment.end,
                                  valueColor: theme.colorScheme.primary,
                                  valueWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (desc.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildInfoCol('DESCRIPTION', desc),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _InstructionCardItem extends StatelessWidget {
  final int index;
  final Map<String, dynamic> it;
  final CnFormController controller;
  final VoidCallback onShowDetails;
  final VoidCallback onEdit;

  const _InstructionCardItem({
    required this.index,
    required this.it,
    required this.controller,
    required this.onShowDetails,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = (it['instructionType'] ?? '').toString();
    final name = (it['instructionName'] ?? '').toString();
    final desc = (it['description'] ?? '').toString();

    return Obx(() {
      final isEditingThis = controller.editingInstructionIndex.value == index;

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEditingThis ? theme.colorScheme.primary : Colors.grey.shade200,
            width: isEditingThis ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40091E42),
              blurRadius: 8,
              spreadRadius: -2,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x14091E42),
              blurRadius: 0,
              spreadRadius: 1,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: theme.colorScheme.primary.withValues(alpha: 0.06),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#${index + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        name.isNotEmpty ? name : 'Instruction',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: onShowDetails,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.visibility_outlined,
                            color: theme.colorScheme.primary,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF475569),
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          if (isEditingThis) {
                            controller.clearInstructionForm();
                          }
                          controller.removeInstruction(index);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShowDetails,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'INSTRUCTION TYPE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type.isNotEmpty ? type : '-',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DESCRIPTION',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            desc.isNotEmpty ? desc : '-',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

Widget _buildImagePreview(String path, double size) {
  if (path.isEmpty) {
    return Container(
      width: size,
      height: size,
      color: Colors.grey[100],
      child: const Icon(Icons.description, color: Colors.grey, size: 28),
    );
  }
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: size,
        height: size,
        color: Colors.grey[200],
        child: const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  } else {
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: Colors.grey[200],
          child: const Icon(Icons.broken_image, color: Colors.grey),
        ),
      );
    } else {
      return Container(
        width: size,
        height: size,
        color: Colors.grey[100],
        child: const Icon(Icons.description, color: Colors.grey, size: 28),
      );
    }
  }
}


