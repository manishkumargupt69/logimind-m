import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:get/get.dart';
import 'package:transportation/core/enums/form_type.dart';
import '../controllers/cn_form_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';

String _resolveLabelCnNo(CnFormController controller, [Map<String, dynamic>? s]) {
  if (s != null) {
    final sGcNo = s['gcNumber']?.toString().trim() ??
        (s['gc'] is Map ? s['gc']['gcNumber']?.toString().trim() : null);
    if (sGcNo != null && sGcNo.isNotEmpty) return sGcNo;

    final sGcId = s['gcId']?.toString().trim() ?? '';
    if (sGcId.isNotEmpty) {
      final matched = controller.relatedBrCnItems.firstWhereOrNull(
        (item) =>
            item['id']?.toString() == sGcId &&
            item['type']?.toString().toUpperCase() == 'CN',
      );
      final matchedNo = matched?['number']?.toString().trim() ?? '';
      if (matchedNo.isNotEmpty) return matchedNo;
    }
  }

  if (controller.formType.value == FormType.cn) {
    final gcNo = controller.editingGcNumber.value?.trim() ?? '';
    if (gcNo.isNotEmpty) return gcNo;
  }

  final cnItem = controller.relatedBrCnItems.firstWhereOrNull(
    (item) =>
        item['type']?.toString().toUpperCase() == 'CN' &&
        (item['number']?.toString().trim().isNotEmpty ?? false),
  );
  if (cnItem != null) {
    return cnItem['number']!.toString().trim();
  }

  return '';
}

class GoodsInfoStep extends StatelessWidget {
  final CnFormController controller;

  const GoodsInfoStep({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    controller.initGoodsInfoDefaults();

    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Add Shipment Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() {
                    final count = controller.shipments.length;
                    return Text(
                      'ADDED SHIPMENTS ($count)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade500,
                        letterSpacing: 0.5,
                      ),
                    );
                  }),
                  Obx(() {
                    final isConfirmed = controller.isConfirmed;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _printAllGhuLabels(context, controller),
                          icon: const Icon(Icons.print_rounded, size: 13),
                          label: const Text(
                            'Print All',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF334155),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        if (!isConfirmed) ...[
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              controller.clearShipmentForm();
                              _showShipmentFormDialog(context, controller);
                            },
                            icon: const Icon(Icons.add, size: 14),
                            label: const Text(
                              'Add Shipment',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                              foregroundColor: theme.colorScheme.primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
              const SizedBox(height: 12),

              // List of Saved Shipments
              Obx(() {
                if (controller.shipments.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Center(
                      child: Text(
                        'No shipments added yet',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.shipments.length,
                  itemBuilder: (context, index) {
                    final s = controller.shipments[index];
                    final name = (s['ghuName'] ?? '').toString();
                    final desc = (s['ghuDescription'] ?? '').toString();
                    final qty = (s['quantity'] ?? '').toString();
                    final wt = (s['weight'] ?? '').toString();
                    final wtUom = (s['weightUom'] ?? '').toString();
                    final val = (s['goodsValue'] ?? '').toString();
                    final vol = (s['totalVolume'] ?? '').toString();
                    final volUom = (s['volumeUom'] ?? '').toString();
                    final hsn = (s['hsnCode'] ?? '').toString();
                    final hazardous = (s['hazardous'] ?? '').toString();

                    // Extract serial numbers list and calculate count of filled entries
                    final serials = s['serialNo'] is List ? (s['serialNo'] as List) : [];
                    final serialsCount = serials.where((e) => e.toString().trim().isNotEmpty).length;

                    final isEditingThis = controller.editingShipmentIndex.value == index;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isEditingThis
                              ? theme.colorScheme.primary
                              : Colors.grey.shade300,
                          width: isEditingThis ? 2 : 1.0,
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
                          // ROW 1: Header containing index, title, and actions inline
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.06), // Light brand shade
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(11),
                                topRight: Radius.circular(11),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0E7FF), // Indigo-100
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '#${index + 1}',
                                    style: const TextStyle(
                                      color: Color(0xFF3730A3), // Indigo-800
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    name.isEmpty ? 'Shipment' : name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF1E3A8A), // Deep premium indigo title
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // View, Edit & Delete actions as small padded buttons
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // View Button
                                    GestureDetector(
                                      onTap: () {
                                        
                                        _showShipmentDetailsDialog(context, s);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDBEAFE), // Soft Blue-100 background
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.visibility_outlined,
                                          color: Color(0xFF2563EB), // Blue-600 icon
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Edit Button
                                    GestureDetector(
                                      onTap: () {
                                        controller.editShipment(index);
                                        _showShipmentFormDialog(context, controller, editIndex: index);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE2E8F0), // Slate-200
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.edit_outlined,
                                          color: Color(0xFF475569), // Slate-600 icon
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    if (controller.shipments.length > 1) ...[
                                      const SizedBox(width: 8),
                                      // Delete Button
                                      GestureDetector(
                                        onTap: () {
                                          if (isEditingThis) {
                                            controller.clearShipmentForm();
                                          }
                                          controller.shipments.removeAt(index);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFEE2E2), // Red-100
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Color(0xFFDC2626), // Red-600 icon
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // ROW 2: Description & Scan button side-by-side
                          Padding(
                            padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: desc.isNotEmpty
                                      ? Text(
                                    desc,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  )
                                      : const SizedBox.shrink(),
                                ),
                                const SizedBox(width: 8),
                                // GHU Labels Button
                                InkWell(
                                  onTap: () {
                                    final currentQty = int.tryParse(qty) ?? 1;
                                    final rawLabels = (s['labelSerials'] is List)
                                        ? (s['labelSerials'] as List)
                                            .map((e) => (e is Map ? e['serialNo']?.toString() : e?.toString()) ?? '')
                                            .where((l) => l.trim().isNotEmpty)
                                            .toList()
                                        : <String>[];
                                    _showGhuLabelsDialog(context, labels: rawLabels, requiredQty: currentQty, shipment: s, controller: controller);
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.label_outline_rounded,
                                          size: 14,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Builder(
                                          builder: (_) {
                                            final rawLabels = (s['labelSerials'] is List)
                                                ? (s['labelSerials'] as List)
                                                    .map((e) => (e is Map ? e['serialNo']?.toString() : e?.toString()) ?? '')
                                                    .where((l) => l.trim().isNotEmpty)
                                                    .toList()
                                                : <String>[];
                                            return Text(
                                              '${rawLabels.length}/$qty',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: theme.colorScheme.primary,
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () => _printSingleShipmentLabels(context, controller, s),
                                          child: Icon(
                                            Icons.print_rounded,
                                            size: 13,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                // Small Scan Button
                                InkWell(
                                  onTap: () async {
                                    final currentQty = int.tryParse(qty) ?? 0;
                                    if (currentQty <= 0) return;

                                    final rawSerials = (s['serialNo'] is List)
                                        ? (s['serialNo'] as List).map((e) => e.toString()).toList()
                                        : <String>[];

                                    final weightStr = [
                                      if (s['weight'] != null && s['weight'].toString().isNotEmpty) s['weight'].toString(),
                                      if (s['weightUom'] != null && s['weightUom'].toString().isNotEmpty) s['weightUom'].toString(),
                                    ].join(' ');

                                    final result = await SerialNumbersSheet.show(
                                      context: context,
                                      requiredCount: currentQty,
                                      existingSerials: rawSerials,
                                      title: 'GHU Serial Numbers',
                                      prefix: 'GHU',
                                      labelName: (controller.customer.value ?? s['consignorName']?.toString() ?? ''),
                                      labelGcNo: _resolveLabelCnNo(controller, s),
                                      labelFrom: (s['from']?.toString() ?? controller.servingBranch.value ?? ''),
                                      labelTo: (s['to']?.toString() ?? controller.deliveryBranch.value ?? ''),
                                      labelArticleName: (s['ghuName']?.toString() ?? s['materialName']?.toString() ?? ''),
                                      labelWeight: weightStr,
                                    );

                                    if (result != null && result['serials'] is List) {
                                      final updatedList = (result['serials'] as List).map((e) => e.toString()).toList();
                                      final ghuIdVal = s['ghuid']?.toString() ?? '';
                                      final List<Map<String, dynamic>> updatedSerials = [];
                                      final originalSerials = s['serials'];
                                      final Set<String> usedOriginalIds = {};

                                      for (int i = 0; i < updatedList.length; i++) {
                                        final sNo = updatedList[i];
                                        final Map<String, dynamic> serialMap = {
                                          'serialNo': sNo,
                                          'ghuid': ghuIdVal,
                                        };

                                        if (originalSerials is List) {
                                          dynamic matchingOrig = originalSerials.firstWhereOrNull((orig) {
                                            if (orig is! Map) return false;
                                            final origId = orig['id']?.toString() ?? '';
                                            final origSNo = orig['serialNo']?.toString() ?? '';
                                            return origSNo == sNo && !usedOriginalIds.contains(origId);
                                          });

                                          if (matchingOrig == null && i < originalSerials.length) {
                                            final origAtIndex = originalSerials[i];
                                            if (origAtIndex is Map) {
                                              final origId = origAtIndex['id']?.toString() ?? '';
                                              if (!usedOriginalIds.contains(origId)) {
                                                matchingOrig = origAtIndex;
                                              }
                                            }
                                          }

                                          if (matchingOrig is Map) {
                                            final origId = matchingOrig['id']?.toString() ?? '';
                                            if (origId.isNotEmpty) {
                                              serialMap['id'] = origId;
                                              usedOriginalIds.add(origId);
                                            }
                                            final origShipmentDetailId = matchingOrig['shipmentDetailId']?.toString() ?? '';
                                            if (origShipmentDetailId.isNotEmpty) {
                                              serialMap['shipmentDetailId'] = origShipmentDetailId;
                                            }
                                          }
                                        }
                                        updatedSerials.add(serialMap);
                                      }

                                      // Update the shipment in local list reactively
                                      final Map<String, dynamic> updatedShipment = Map<String, dynamic>.from(s);
                                      updatedShipment['serialNo'] = updatedList;
                                      updatedShipment['serials'] = updatedSerials;
                                      updatedShipment['ghuSrNo'] = updatedList.join(', ');

                                      controller.shipments[index] = updatedShipment;
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.qr_code_scanner_rounded,
                                          size: 14,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$serialsCount/$qty',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Details Area
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Row 1: Qty and Weight
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDetailRow(context, 'Qty:', qty),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDetailRow(
                                        context,
                                        'Weight:',
                                        wt.isNotEmpty ? '$wt $wtUom'.trim() : '-',
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Row 2: Volume and Value
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDetailRow(
                                        context,
                                        'Volume:',
                                        (vol.isNotEmpty && double.tryParse(vol) != 0) ? '$vol $volUom'.trim() : '-',
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDetailRow(
                                        context,
                                        'Value:',
                                        val.isNotEmpty ? val : '-',
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Row 3: HSN Code and Hazardous status
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDetailRow(
                                        context,
                                        'HSN Code:',
                                        hsn.isNotEmpty ? hsn : '-',
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDetailRow(
                                        context,
                                        'Hazardous:',
                                        hazardous.isNotEmpty ? hazardous : '-',
                                        textAlign: TextAlign.end,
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
                );
              }),
              const SizedBox(height: 90),
            ],
          ),
        );
      },
    );
  }

  void _showShipmentFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;
    controller.fetchPrePrintedStatus();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              final fieldW = dialogConstraints.maxWidth - 32;

              return Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88,
                  maxWidth: MediaQuery.of(context).size.width,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Colored Header Bar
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
                            isEditing ? 'Edit Shipment' : 'Add Shipment',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearShipmentForm();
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

                    // Dialog Scrollable Form Area
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          children: [
                            Obx(() => SizedBox(
                              width: fieldW,
                              child: LazyMockupSearchableDropdown<String>(
                                label: 'GHU Name/Code *',
                                hint: 'Select GHU Name/Code',
                                value: controller.selectedGhu.value,
                                endpoint: Endpoints.searchGhu(),
                                optionLabel: 'nameCode',
                                optionValue: 'nameCode',
                                labelField: 'nameCode',
                                selectedOptionData: controller.selectedGhu.value == null
                                    ? null
                                    : {
                                  'id': controller.ghuIdByNameCode[controller.selectedGhu.value],
                                  'nameCode': controller.selectedGhu.value,
                                },
                                payload: CNManagementFilter.fetchGhuList,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectGhu(val);
                                  }
                                },
                              ),
                            )),
                            SizedBox(
                              width: fieldW,
                              child: CustomTextField(
                                label: 'GHU Description',
                                isRequired: true,
                                hintText: 'Enter Description',
                                controller: controller.ghuDescriptionController,
                                keyboardType: TextInputType.text,
                              ),
                            ),
                            // Row 1: Qty * and Weight *
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Qty',
                                    isRequired: true,
                                    hintText: 'Enter Quantity',
                                    controller: controller.ghuQtyController,
                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {
                                      final newQty = int.tryParse(val) ?? 0;
                                      if (newQty > 0) {
                                        final currentSerials = controller.ghuSerialNumbers;
                                        if (currentSerials.isNotEmpty) {
                                          if (currentSerials.length > newQty) {
                                            controller.ghuSerialNumbers.assignAll(
                                              currentSerials.sublist(0, newQty),
                                            );
                                            controller.ghuSerialNoController.text =
                                                controller.ghuSerialNumbers.join(', ');
                                          } else if (currentSerials.length < newQty) {
                                            final updated = List<String>.from(currentSerials);
                                            while (updated.length < newQty) {
                                              updated.add('');
                                            }
                                            controller.ghuSerialNumbers.assignAll(updated);
                                            controller.ghuSerialNoController.text =
                                                controller.ghuSerialNumbers
                                                    .where((s) => s.isNotEmpty)
                                                    .join(', ');
                                          }
                                        }
                                      } else {
                                        controller.ghuSerialNumbers.clear();
                                        controller.ghuSerialNoController.clear();
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Weight',
                                    isRequired: false,
                                    hintText: 'Enter Weight',
                                    controller: controller.weightController,
                                    keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Row 2: Total Weight and Weight UOM side-by-side
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: AnimatedBuilder(
                                    animation: Listenable.merge([
                                      controller.ghuQtyController,
                                      controller.weightController,
                                    ]),
                                    builder: (context, _) {
                                      final qty =
                                          int.tryParse(controller.ghuQtyController.text) ?? 0;
                                      final wt =
                                          double.tryParse(controller.weightController.text) ??
                                              0;
                                      final total = qty * wt;
                                      return CustomTextField(
                                        label: 'Total Weight',
                                        hintText: '0.00',
                                        readOnly: true,
                                        controller: TextEditingController(text: total.toStringAsFixed(2)),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Obx(() => SearchableDropdown<String>(
                                    label: 'Weight UOM',
                                    hint: 'Select Weight UOM',
                                    value: controller.selectedWeightUom.value,
                                    items: controller.weightUomOptions
                                        .map((e) => SearchableDropdownItem(value: e, label: e))
                                        .toList(),
                                    onChanged: (v) => controller.selectedWeightUom.value = v,
                                  )),
                                ),
                              ],
                            ),
                            // Row 3: LXWXH inputs & Total Vol side-by-side
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Left side: LxWxH inputs
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'LXWXH',
                                              style: theme.textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 10,
                                                letterSpacing: 1.1,
                                                color: theme.colorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: SizedBox(
                                              height: 38,
                                              child: TextField(
                                                controller: controller.lengthController,
                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                textAlign: TextAlign.center,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: theme.colorScheme.onSurface,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.4),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                            child: Text('×', style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.bold)),
                                          ),
                                          Expanded(
                                            child: SizedBox(
                                              height: 38,
                                              child: TextField(
                                                controller: controller.widthController,
                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                textAlign: TextAlign.center,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: theme.colorScheme.onSurface,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.4),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                            child: Text('×', style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.bold)),
                                          ),
                                          Expanded(
                                            child: SizedBox(
                                              height: 38,
                                              child: TextField(
                                                controller: controller.heightController,
                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                textAlign: TextAlign.center,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: theme.colorScheme.onSurface,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.4),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Right side: Total Vol field
                                Expanded(
                                  flex: 2,
                                  child: AnimatedBuilder(
                                    animation: Listenable.merge([
                                      controller.ghuQtyController,
                                      controller.lengthController,
                                      controller.widthController,
                                      controller.heightController,
                                    ]),
                                    builder: (context, _) {
                                      final qty = int.tryParse(controller.ghuQtyController.text) ?? 0;
                                      final l = double.tryParse(controller.lengthController.text) ?? 0;
                                      final w = double.tryParse(controller.widthController.text) ?? 0;
                                      final h = double.tryParse(controller.heightController.text) ?? 0;
                                      final total = qty * l * w * h;
                                      return CustomTextField(
                                        label: 'Total Vol',
                                        hintText: '0.00',
                                        readOnly: true,
                                        controller: TextEditingController(text: total.toStringAsFixed(2)),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),

                            // Row 4: Volume UOM and GHU S.No (button format) side-by-side
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Obx(() => SearchableDropdown<String>(
                                    label: 'Volume UOM',
                                    hint: 'Select Volume UOM',
                                    value: controller.selectedVolumeUom.value,
                                    items: controller.volumeUomOptions
                                        .map((e) => SearchableDropdownItem(value: e, label: e))
                                        .toList(),
                                    onChanged: (v) => controller.selectedVolumeUom.value = v,
                                  )),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _GhuSerialField(
                                    controller: controller,
                                    width: double.infinity,
                                  ),
                                ),
                              ],
                            ),
                            _GhuLabelSerialsField(
                              controller: controller,
                              width: fieldW,
                            ),
                            Obx(() => SizedBox(
                              width: fieldW,
                              child: LazyMockupSearchableDropdown<String>(
                                label: 'Contains (Material) *',
                                hint: 'Select Contains',
                                value: controller.selectedContains.value,
                                endpoint: Endpoints.searchMaterial(),
                                optionLabel: 'nameCode',
                                optionValue: 'nameCode',
                                labelField: 'nameCode',
                                selectedOptionData: controller.selectedContains.value == null
                                    ? null
                                    : {
                                  'id': controller.materialsByNameCode[controller.selectedContains.value]?['id'],
                                  'nameCode': controller.selectedContains.value,
                                },
                                payload: CNManagementFilter.fetchMaterialList,
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectContainsMaterial(val);
                                  }
                                },
                              ),
                            )),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: controller.materialGroupController,
                              builder: (context, val, _) {
                                return CustomEditField(
                                  label: 'Material Group',
                                  value: val.text.trim(),
                                  showEditIcon: false,
                                );
                              },
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Goods Value',
                                    hintText: 'Enter Goods Value',
                                    controller: controller.goodsValueController,
                                    keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: CustomTextField(
                                    label: 'HSN Code',
                                    hintText: 'Enter HSN Code',
                                    controller: controller.hsnCodeController,
                                    keyboardType: TextInputType.text,
                                  ),
                                ),
                              ],
                            ),
                            Obx(() => SizedBox(
                              width: fieldW,
                              child: Row(
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'HAZARDOUS',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 10,
                                            letterSpacing: 1.1,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  // Yes Radio button option
                                  GestureDetector(
                                    onTap: () => controller.selectedHazardous.value = 'Yes',
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Radio<String>(
                                          value: 'Yes',
                                          groupValue: controller.selectedHazardous.value,
                                          onChanged: (v) {
                                            if (v != null) controller.selectedHazardous.value = v;
                                          },
                                          activeColor: theme.colorScheme.primary,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Yes',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  // No Radio button option
                                  GestureDetector(
                                    onTap: () => controller.selectedHazardous.value = 'No',
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Radio<String>(
                                          value: 'No',
                                          groupValue: controller.selectedHazardous.value,
                                          onChanged: (v) {
                                            if (v != null) controller.selectedHazardous.value = v;
                                          },
                                          activeColor: theme.colorScheme.primary,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'No',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),

                    // Dialog Footer Action Buttons (Identical to Job Sheet style)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left Side: Close Button
                          OutlinedButton(
                            onPressed: () {
                              controller.clearShipmentForm();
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

                          // Right Side: Save & Save & Close Buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Save Button (adds item to list, clears fields, dialog stays open)
                              ElevatedButton(
                                  onPressed: () {
                                    final wasEditing = isEditing;
                                    final added = controller.addShipment();
                                    if (!added) return;

                                    // Toast notification confirming addition
                                    SnackbarHelper.showSuccess(
                                      wasEditing
                                          ? 'Shipment updated successfully.'
                                          : 'Shipment added successfully.',
                                      title: "Success",
                                    );
                                  },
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
                                  onPressed: () {
                                    final wasEditing = isEditing;
                                    final added = controller.addShipment();
                                    if (!added) return;

                                    Navigator.pop(context); // Close the dialog

                                    // Toast notification confirming addition
                                    SnackbarHelper.showSuccess(
                                      wasEditing
                                          ? 'Shipment updated successfully.'
                                          : 'Shipment added successfully.',
                                      title: "Success",
                                    );
                                  },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                ),
                                child: const Text(
                                  'Save & Close',
                                  style: TextStyle(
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

  void _showShipmentDetailsDialog(BuildContext context, Map<String, dynamic> shipment) {
    final serialsList = (shipment['serials'] is List)
        ? (shipment['serials'] as List).map((e) => e is Map ? e['serialNo']?.toString() ?? '' : e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    CommonDetailsDialog.show(
      context,
      title: (shipment['ghuName'] ?? 'Shipment Details').toString(),
      details: [
        CommonDetailItem('Description', (shipment['ghuDescription'] ?? '').toString()),
        CommonDetailItem('Quantity', (shipment['quantity'] ?? '').toString()),
        CommonDetailItem('Unit Weight', (shipment['weight'] ?? '').toString().isNotEmpty ? "${shipment['weight']} ${shipment['weightUom'] ?? ''}" : ''),
        CommonDetailItem('Total Weight', (shipment['totalWeight'] ?? '').toString() != '0' ? "${shipment['totalWeight']} ${shipment['weightUom'] ?? ''}" : ''),
        CommonDetailItem('Dimensions', (shipment['dimensions'] ?? '').toString()),
        CommonDetailItem('Total Volume', (shipment['totalVolume'] ?? '').toString() != '0' ? "${shipment['totalVolume']} ${shipment['volumeUom'] ?? ''}" : ''),
        CommonDetailItem('Contains Material', (shipment['materialName'] ?? shipment['materialCode'] ?? '').toString()),
        CommonDetailItem('Goods Value', (shipment['goodsValue'] ?? '').toString()),
        CommonDetailItem('HSN Code', (shipment['hsnCode'] ?? '').toString()),
        CommonDetailItem('Hazardous', (shipment['isHazardous'] == true || shipment['hazardous']?.toString().toLowerCase() == 'yes') ? 'Yes' : 'No'),
      ],
      extraContent: (serialsList.isEmpty && (shipment['labelSerials'] is! List || (shipment['labelSerials'] as List).isEmpty))
          ? null
          : Builder(
              builder: (context) {
                final rawLabels = (shipment['labelSerials'] is List)
                    ? (shipment['labelSerials'] as List)
                        .map((e) => (e is Map ? e['serialNo']?.toString() : e?.toString()) ?? '')
                        .where((s) => s.isNotEmpty)
                        .toList()
                    : <String>[];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (serialsList.isNotEmpty) ...[
                      Text(
                        'Serial Numbers:',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: serialsList.map((serial) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Text(
                              serial,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF334155),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    if (rawLabels.isNotEmpty) ...[
                      if (serialsList.isNotEmpty) const SizedBox(height: 12),
                      Text(
                        'GHU Labels:',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: rawLabels.map((lbl) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Text(
                              lbl,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF334155),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                );
              },
            ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value, {TextAlign textAlign = TextAlign.start}) {
    final theme = Theme.of(context);
    return Align(
      alignment: textAlign == TextAlign.end ? Alignment.centerRight : Alignment.centerLeft,
      child: RichText(
        textAlign: textAlign,
        text: TextSpan(
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          children: [
            TextSpan(text: '$label '),
            TextSpan(
              text: value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LwhField extends StatelessWidget {
  final CnFormController controller;

  const _LwhField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'L×W×H (cm3) *',
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      child: Row(
        children: [
          _SmallNumberField(controller: controller.lengthController, label: 'L'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('×', style: theme.textTheme.titleMedium),
          ),
          _SmallNumberField(controller: controller.widthController, label: 'W'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('×', style: theme.textTheme.titleMedium),
          ),
          _SmallNumberField(controller: controller.heightController, label: 'H'),
        ],
      ),
    );
  }
}

class _SmallNumberField extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  const _SmallNumberField({
    required this.controller,
    required this.label,
  });

  @override
  State<_SmallNumberField> createState() => _SmallNumberFieldState();
}

class _SmallNumberFieldState extends State<_SmallNumberField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFocused = _focusNode.hasFocus;

    return SizedBox(
      width: 52,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          isDense: true,
          hintText: isFocused ? '' : widget.label,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Divider(color: colorScheme.outlineVariant, height: 1),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final double width;

  const _ReadOnlyField({
    required this.label,
    required this.value,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _GhuSerialField extends StatelessWidget {
  final CnFormController controller;
  final double width;

  const _GhuSerialField({
    super.key,
    required this.controller,
    required this.width,
  });

  void _openDialog(BuildContext context) async { int currentQty = 1;
    FocusScope.of(context).unfocus();
    currentQty = int.tryParse(controller.ghuQtyController.text) ?? 1;
    final weightStr = [
      if (controller.weightController.text.trim().isNotEmpty) controller.weightController.text.trim(),
      if (controller.selectedWeightUom.value != null && controller.selectedWeightUom.value!.isNotEmpty) controller.selectedWeightUom.value!,
    ].join(' ');

    final result = await SerialNumbersSheet.show(
      context: context,
      requiredCount: currentQty,
      existingSerials: controller.ghuSerialNumbers.toList(),
      title: 'GHU Serial Numbers',
      prefix: 'GHU',
      labelName: (controller.customer.value ?? controller.consignor.value ?? ''),
      labelGcNo: _resolveLabelCnNo(controller),
      labelFrom: (controller.servingBranch.value ?? controller.consignorAddressController.text.trim()),
      labelTo: (controller.deliveryBranch.value ?? controller.consigneeAddressController.text.trim()),
      labelArticleName: (controller.selectedGhu.value ?? controller.selectedContains.value ?? ''),
      labelWeight: weightStr,
    );

    if (result != null && result['serials'] is List) {
      final list = (result['serials'] as List).map((e) => e.toString()).toList();
      controller.ghuSerialNumbers.assignAll(list);
      controller.ghuSerialNoController.text = list.join(', ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: width,
      child: Obx(() {
        final serials = controller.ghuSerialNumbers;
        final count = serials.length;
        final hasSerials = serials.isNotEmpty && serials.any((s) => s.isNotEmpty);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GHU S.NO',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 10,
                letterSpacing: 1.1,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _openDialog(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: hasSerials
                      ? theme.colorScheme.primary.withValues(alpha: 0.05)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasSerials
                        ? theme.colorScheme.primary.withValues(alpha: 0.5)
                        : Colors.grey.shade300,
                    width: hasSerials ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 18,
                            color: hasSerials ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasSerials
                                  ? '$count Serial${count > 1 ? 's' : ''} Added'
                                  : 'Tap to Scan / Generate',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: hasSerials ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hasSerials)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'VIEW',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}


class GhuPrintLabelData {
  final String serialNumber;
  final String ghuName;
  final String weight;
  final String customerName;
  final String cnNo;
  final String source;
  final String destination;
  final String destCode;

  const GhuPrintLabelData({
    required this.serialNumber,
    required this.ghuName,
    required this.weight,
    required this.customerName,
    required this.cnNo,
    required this.source,
    required this.destination,
    required this.destCode,
  });
}

class _DottedLine extends StatelessWidget {
  final Color color;
  const _DottedLine({this.color = const Color(0xFF94A3B8)});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 2.0;
        const dashSpace = 2.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}

String _resolveDestCode(CnFormController controller, [Map<String, dynamic>? s]) {
  final dest = (s?['deliveryBranchName'] ?? controller.deliveryBranch.value ?? '').toString().trim();
  if (dest.contains('(') && dest.contains(')')) {
    return dest.substring(dest.lastIndexOf('(') + 1, dest.lastIndexOf(')')).trim();
  }
  return dest;
}

List<GhuPrintLabelData> _collectShipmentLabels(CnFormController controller, Map<String, dynamic> s) {
  final rawLabels = (s['labelSerials'] is List)
      ? (s['labelSerials'] as List)
          .map(_extractLabelSerial)
          .where((l) => l.isNotEmpty)
          .toList()
      : <String>[];

  final serialsToPrint = rawLabels.isNotEmpty
      ? rawLabels
      : ((s['serials'] ?? s['serialNo']) is List
          ? ((s['serials'] ?? s['serialNo']) as List)
              .map((e) => (e is Map ? e['serialNo']?.toString() : e?.toString()) ?? '')
              .where((str) => str.isNotEmpty)
              .toList()
          : <String>[]);

  final ghuName = (s['ghuName'] ?? s['name'] ?? '').toString();
  final weight = "${s['weight'] ?? ''} ${s['weightUom'] ?? 'KG'}".trim();
  final cnNo = _resolveLabelCnNo(controller, s);
  final source = (controller.servingBranch.value ?? '').toString();
  final destination = (controller.deliveryBranch.value ?? '').toString();
  final destCode = _resolveDestCode(controller, s);
  final customerName = (controller.customer.value ?? s['consignorName'] ?? '').toString();

  return serialsToPrint.map((serial) {
    return GhuPrintLabelData(
      serialNumber: serial,
      ghuName: ghuName,
      weight: weight,
      customerName: customerName,
      cnNo: cnNo,
      source: source,
      destination: destination,
      destCode: destCode,
    );
  }).toList();
}

List<GhuPrintLabelData> _collectAllLabels(CnFormController controller) {
  final List<GhuPrintLabelData> all = [];
  for (final s in controller.shipments) {
    all.addAll(_collectShipmentLabels(controller, s));
  }
  return all;
}

void _printAllGhuLabels(BuildContext context, CnFormController controller) {
  final labels = _collectAllLabels(controller);
  if (labels.isEmpty) {
    SnackbarHelper.showWarning(
      'Label serials will be automatically generated upon submission.',
      title: 'No Labels to Print',
    );
    return;
  }
  showPrintGhuLabelsDialog(context, labels: labels, title: 'Print All GHU Labels');
}

void _printSingleShipmentLabels(BuildContext context, CnFormController controller, Map<String, dynamic> s) {
  final labels = _collectShipmentLabels(controller, s);
  if (labels.isEmpty) {
    SnackbarHelper.showWarning(
      'Label serials will be automatically generated upon submission.',
      title: 'No Labels to Print',
    );
    return;
  }
  showPrintGhuLabelsDialog(context, labels: labels, title: 'Print GHU Labels');
}

Widget _buildUiDottedRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const _DottedLine(color: Color(0xFFCBD5E1)),
      ],
    ),
  );
}

Widget _buildUiGhuLabelCard(GhuPrintLabelData item, String companyName) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top row: Logo | Company Name | Destination Code & QR Code
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/jivonex.png',
              width: 44,
              height: 44,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Text(
                'JX',
                style: TextStyle(color: Color(0xFFB71C1C), fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                companyName.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB71C1C),
                  letterSpacing: 0.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (item.destCode.isNotEmpty)
                  Text(
                    item.destCode,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB71C1C),
                    ),
                  ),
                const SizedBox(height: 2),
                QrImageView(
                  data: item.serialNumber,
                  size: 54,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 2),
                Text(
                  item.serialNumber,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildUiDottedRow('Name', item.customerName),
        _buildUiDottedRow('CN No.', item.cnNo),
        _buildUiDottedRow('Source', item.source),
        _buildUiDottedRow('Destination', item.destination),
        _buildUiDottedRow('GHU', item.ghuName),
        _buildUiDottedRow('Weight', item.weight),
      ],
    ),
  );
}

pw.Widget _buildPdfDottedRow(String label, String value) {
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: [
      pw.SizedBox(
        width: 85,
        child: pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10.5,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.black,
          ),
        ),
      ),
      pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 2),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(
                color: PdfColors.grey500,
                width: 0.8,
                style: pw.BorderStyle.dotted,
              ),
            ),
          ),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ),
      ),
    ],
  );
}

pw.Widget _buildPdfGhuLabelCard(
  GhuPrintLabelData item,
  pw.MemoryImage? logoImage,
  String companyName,
) {
  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey400, width: 1.0),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      color: PdfColors.white,
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Container(
              width: 52,
              height: 52,
              alignment: pw.Alignment.centerLeft,
              child: logoImage != null
                  ? pw.Image(logoImage, width: 48, height: 48, fit: pw.BoxFit.contain)
                  : pw.Text(
                      'JX',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('#B71C1C'),
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
            ),
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                child: pw.Text(
                  companyName.toUpperCase(),
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#B71C1C'),
                  ),
                ),
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                if (item.destCode.isNotEmpty)
                  pw.Text(
                    item.destCode,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#B71C1C'),
                    ),
                  ),
                pw.SizedBox(height: 2),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: item.serialNumber,
                  width: 54,
                  height: 54,
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  item.serialNumber,
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        _buildPdfDottedRow('Name', item.customerName),
        pw.SizedBox(height: 8),
        _buildPdfDottedRow('CN No.', item.cnNo),
        pw.SizedBox(height: 8),
        _buildPdfDottedRow('Source', item.source),
        pw.SizedBox(height: 8),
        _buildPdfDottedRow('Destination', item.destination),
        pw.SizedBox(height: 8),
        _buildPdfDottedRow('GHU', item.ghuName),
        pw.SizedBox(height: 8),
        _buildPdfDottedRow('Weight', item.weight),
      ],
    ),
  );
}

Future<void> _generateAndPrintPdf(List<GhuPrintLabelData> labels, String companyName) async {
  try {
    pw.MemoryImage? logoImage;
    try {
      final bytes = await rootBundle.load('assets/jivonex.png');
      logoImage = pw.MemoryImage(bytes.buffer.asUint8List());
    } catch (_) {}

    final doc = pw.Document();

    for (int i = 0; i < labels.length; i += 2) {
      final item1 = labels[i];
      final item2 = (i + 1 < labels.length) ? labels[i + 1] : null;

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (_) => pw.Column(
            children: [
              _buildPdfGhuLabelCard(item1, logoImage, companyName),
              if (item2 != null) ...[
                pw.SizedBox(height: 20),
                _buildPdfGhuLabelCard(item2, logoImage, companyName),
              ],
            ],
          ),
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (format) async => doc.save(),
      name: 'GHU_Labels_${DateTime.now().millisecondsSinceEpoch}',
    );
  } catch (e) {
    SnackbarHelper.showError(e.toString(), title: 'Print Error');
  }
}

void showPrintGhuLabelsDialog(
  BuildContext context, {
  required List<GhuPrintLabelData> labels,
  String title = 'Print All GHU Labels',
}) async {
  String companyName = 'INNOLABS TECH SOLUTIONS PRIVATE LIMITED';
  try {
    final stored = await StorageHelper.getSelectedCompany();
    if (stored != null && stored.trim().isNotEmpty) {
      companyName = stored.trim();
    }
  } catch (_) {}

  if (!context.mounted) return;

  showDialog(
    context: context,
    builder: (ctx) {
      return CommonFormDialog(
        title: title,
        showCloseIcon: true,
        onClose: () => Navigator.of(ctx).pop(),
        headerTrailing: ElevatedButton.icon(
          onPressed: () async {
            await _generateAndPrintPdf(labels, companyName);
          },
          icon: const Icon(Icons.print_rounded, size: 14, color: Color(0xFF1E293B)),
          label: const Text(
            'Print',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Color(0xFF1E293B),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF59E0B),
            foregroundColor: const Color(0xFF1E293B),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        maxWidth: MediaQuery.of(context).size.width > 500 ? 460 : MediaQuery.of(context).size.width * 0.94,
        maxHeight: MediaQuery.of(context).size.height * 0.85,
        scrollable: true,
        showFooter: false,
        children: labels.map((item) => _buildUiGhuLabelCard(item, companyName)).toList(),
      );
    },
  );
}


String _extractLabelSerial(dynamic item) {
  if (item == null) return '';
  if (item is Map) {
    final sNo = (item['serialNo'] ?? item['labelSerial'] ?? item['serial'])?.toString().trim();
    if (sNo != null && sNo.isNotEmpty) return sNo;
  }
  final str = item.toString().trim();
  if (str.startsWith('{') && (str.contains('serialNo') || str.contains('labelSerial'))) {
    final match = RegExp(r'''(?:serialNo|labelSerial)\s*[:=]\s*['"]?([^,'"\s}]+)''', caseSensitive: false).firstMatch(str);
    if (match != null && match.group(1) != null) {
      return match.group(1)!.trim();
    }
  }
  return str;
}

void _showGhuLabelsDialog(
  BuildContext context, {
  required List<String> labels,
  required int requiredQty,
  Map<String, dynamic>? shipment,
  CnFormController? controller,
}) {
  labels = labels.map(_extractLabelSerial).where((l) => l.isNotEmpty).toList();
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final hasLabels = labels.isNotEmpty;

  showDialog(
    context: context,
    builder: (ctx) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
            maxWidth: MediaQuery.of(context).size.width > 500 ? 460 : MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: colorScheme.primary,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'GHU Labels',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasLabels && shipment != null && controller != null) ...[
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(ctx);
                              _printSingleShipmentLabels(context, controller, shipment);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.print_rounded, size: 16, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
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
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: hasLabels
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total labels: ${labels.length}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...labels.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final label = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 75,
                                      child: Text(
                                        labels.length == 1 ? 'Single (1)' : 'Single (${idx + 1})',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        child: Text(
                                          label,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                            Text(
                              'Count: ${labels.length} / $requiredQty',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 44,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Label serials will be automatically generated by the system upon submission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'This dialog is in read-only mode.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),

              // Footer with Close Button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}


class _GhuLabelSerialsField extends StatelessWidget {
  final CnFormController controller;
  final double width;

  const _GhuLabelSerialsField({
    required this.controller,
    required this.width,
  });

  void _openDialog(BuildContext context) async {
    if (!controller.isCustomerPrePrinted.value) {
      final rawLabels = controller.ghuLabelSerials
          .map(_extractLabelSerial)
          .where((s) => s.isNotEmpty)
          .toList();
      final currentQty = int.tryParse(controller.ghuQtyController.text) ?? 1;
      _showGhuLabelsDialog(
        context,
        labels: rawLabels,
        requiredQty: currentQty,
        controller: controller,
      );
      return;
    }
    int currentQty = 1;
    FocusScope.of(context).unfocus();
    currentQty = int.tryParse(controller.ghuQtyController.text) ?? 1;
    final weightStr = [
      if (controller.weightController.text.trim().isNotEmpty) controller.weightController.text.trim(),
      if (controller.selectedWeightUom.value != null && controller.selectedWeightUom.value!.isNotEmpty) controller.selectedWeightUom.value!,
    ].join(' ');

    final result = await SerialNumbersSheet.show(
      context: context,
      requiredCount: currentQty,
      existingSerials: controller.ghuLabelSerials.map(_extractLabelSerial).where((s) => s.isNotEmpty).toList(),
      title: 'GHU Label Serials',
      prefix: 'GHUL',
      labelName: (controller.customer.value ?? controller.consignor.value ?? ''),
      labelGcNo: _resolveLabelCnNo(controller),
      labelFrom: (controller.servingBranch.value ?? controller.consignorAddressController.text.trim()),
      labelTo: (controller.deliveryBranch.value ?? controller.consigneeAddressController.text.trim()),
      labelArticleName: (controller.selectedGhu.value ?? controller.selectedContains.value ?? ''),
      labelWeight: weightStr,
    );
    if (result != null && result['serials'] is List) {
      final list = (result['serials'] as List).map((e) => e.toString()).toList();
      controller.ghuLabelSerials.assignAll(list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: width,
      child: Obx(() {
        final isPrePrinted = controller.isCustomerPrePrinted.value;
        final serials = controller.ghuLabelSerials;
        final count = serials.length;
        final hasSerials = serials.isNotEmpty && serials.any((s) => s.isNotEmpty);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'GHU LABEL SERIALS',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                      letterSpacing: 1.1,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _openDialog(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: hasSerials
                      ? theme.colorScheme.primary.withValues(alpha: 0.05)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasSerials
                        ? theme.colorScheme.primary.withValues(alpha: 0.5)
                        : Colors.grey.shade300,
                    width: hasSerials ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.label_outline_rounded,
                            size: 18,
                            color: hasSerials ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasSerials
                                  ? '$count Label${count > 1 ? 's' : ''} Added'
                                  : (!isPrePrinted
                                      ? 'Auto-generated upon submission'
                                      : 'Tap to scan/enter labels'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: hasSerials ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hasSerials || !isPrePrinted)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'VIEW',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}


