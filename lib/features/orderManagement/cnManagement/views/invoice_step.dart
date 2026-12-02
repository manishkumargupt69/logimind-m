import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/cn_form_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';

class InvoiceStep extends StatelessWidget {
  final CnFormController controller;

  const InvoiceStep({super.key, required this.controller});

  String _fmtDate(DateTime? d) {
    if (d == null) return 'Select Date';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    return '$dd/$mm/$yy';
  }

  DateTime? _tryParseDate(dynamic v) {
    final s = v?.toString().trim();
    if (s == null || s.isEmpty) return null;
    final normalised = s.contains(' ') && !s.contains('T')
        ? s.replaceFirst(' ', 'T')
        : s;
    return DateTime.tryParse(normalised);
  }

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

    return Column(
      children: [
        // 1. Shaded Header Row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Obx(() => Text(
                  controller.invoices.isEmpty
                      ? 'Added Invoices'
                      : 'Added Invoices (${controller.invoices.length})',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                )),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  controller.clearInvoiceForm();
                  _showInvoiceFormDialog(context, controller);
                },
                icon: const Icon(Icons.add, size: 14),
                label: const Text(
                  'Add Invoice',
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
          ),
        ),

        // 2. Added Invoices List
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Obx(() {
              if (controller.invoices.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    'No invoice added yet',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.invoices.length,
                itemBuilder: (context, index) {
                  final it = controller.invoices[index];
                  final number = (it['invoiceNumber'] ??
                          it['invoiceNo'] ??
                          it['number'] ??
                          '')
                      .toString();
                  final invDate = _tryParseDate(
                    it['invoiceDate'] ?? it['date'],
                  );
                  final expiry = _tryParseDate(
                    it['expiryDate'] ?? it['expiry'],
                  );
                  final value = (it['value'] ?? it['amount'] ?? '').toString();
                  final eway = (it['eWaybill'] ?? it['ewayBill'] ?? '').toString();

                  return Obx(() {
                    final isEditingThis = controller.editingInvoiceIndex.value == index;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isEditingThis
                              ? theme.colorScheme.primary
                              : Colors.grey.shade200,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Shaded Card Header
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            color: theme.colorScheme.primary.withValues(alpha: 0.06),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    // Index Badge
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
                                      number.isNotEmpty ? number : 'Invoice',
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
                                    // View Details (Eye Button)
                                    GestureDetector(
                                      onTap: () => _showInvoiceDetailsDialog(context, it),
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
                                    // Edit Button
                                    GestureDetector(
                                      onTap: () {
                                        controller.editingInvoiceIndex.value = index;
                                        controller.invoiceNumberController.text = number;
                                        controller.invoiceValueController.text = value;
                                        controller.eWaybillController.text = eway;
                                        controller.invoiceDate.value = invDate;
                                        controller.expiryDate.value = expiry;
                                        _showInvoiceFormDialog(context, controller, editIndex: index);
                                      },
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
                                          controller.clearInvoiceForm();
                                        }
                                        controller.removeInvoice(index);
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

                          // Card Body Content (Grid key-value style)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _showInvoiceDetailsDialog(context, it),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Row 1: INVOICE DATE & VALUE
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInfoCol(
                                          'INVOICE DATE',
                                          invDate != null ? _fmtDate(invDate) : '-',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildInfoCol(
                                          'VALUE',
                                          '₹$value',
                                          align: CrossAxisAlignment.end,
                                          valueColor: theme.colorScheme.primary,
                                          valueWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Row 2: E-WAYBILL & EXPIRY DATE
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInfoCol(
                                          'E-WAYBILL',
                                          eway.isNotEmpty ? eway : '-',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildInfoCol(
                                          'EXPIRY DATE',
                                          expiry != null ? _fmtDate(expiry) : '-',
                                          align: CrossAxisAlignment.end,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  });
                },
              );
            }),
          ),
        ),
      ],
    );
  }

  void _showInvoiceFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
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
                            isEditing ? 'Edit Invoice' : 'Add New Invoice',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearInvoiceForm();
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
                            // Field 1: Invoice Number *
                            CustomTextField(
                              controller: controller.invoiceNumberController,
                              label: 'Invoice Number',
                              isRequired: true,
                              hintText: 'Enter Invoice Number',
                            ),
                            const SizedBox(height: 12),

                            // Row: Invoice Date & Value
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Obx(() {
                                    final v = controller.invoiceDate.value;
                                    return CustomTextField(
                                      label: 'Invoice Date',
                                      isRequired: true,
                                      hintText: v != null ? _fmtDate(v) : 'Select Date',
                                      readOnly: true,
                                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                                      onTap: () => controller.pickDate(
                                        controller.invoiceDate,
                                        v ?? DateTime.now(),
                                        context,
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: CustomTextField(
                                    controller: controller.invoiceValueController,
                                    label: 'Value',
                                    isRequired: true,
                                    hintText: 'Enter Value',
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Row: e-Waybill & Expiry Date
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: controller.eWaybillController,
                                    label: 'e-Waybill',
                                    hintText: 'Enter e-Waybill',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Obx(() {
                                    final v = controller.expiryDate.value;
                                    return CustomTextField(
                                      label: 'Expiry Date',
                                      hintText: v != null ? _fmtDate(v) : 'Select Date',
                                      readOnly: true,
                                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                                      onTap: () => controller.pickDate(
                                        controller.expiryDate,
                                        v ?? DateTime.now(),
                                        context,
                                        futureOnly: true,
                                      ),
                                    );
                                  }),
                                ),
                              ],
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
                              controller.clearInvoiceForm();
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
                            final dateOk = controller.invoiceDate.value != null;
                            return AnimatedBuilder(
                              animation: Listenable.merge([
                                controller.invoiceNumberController,
                                controller.invoiceValueController,
                              ]),
                              builder: (context, _) {
                                final numberOk = controller.invoiceNumberController.text.trim().isNotEmpty;
                                final val = double.tryParse(controller.invoiceValueController.text.trim()) ?? 0;
                                final canSave = numberOk && dateOk && val > 0;
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Save Button (adds/updates item, clears form, dialog stays open)
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addInvoice();
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Invoice updated successfully.' : 'Invoice added successfully.',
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

                                    // Save & Close Button (adds/updates item, closes dialog)
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addInvoice();
                                              Navigator.pop(context); // Close the dialog
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Invoice updated successfully.' : 'Invoice added successfully.',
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

  void _showInvoiceDetailsDialog(BuildContext context, Map<String, dynamic> invoice) {
    final number = (invoice['invoiceNumber'] ?? invoice['invoiceNo'] ?? invoice['number'] ?? '').toString();
    final invDate = _tryParseDate(invoice['invoiceDate'] ?? invoice['date']);
    final expiry = _tryParseDate(invoice['expiryDate'] ?? invoice['expiry']);
    final value = (invoice['value'] ?? invoice['amount'] ?? '').toString();
    final eway = (invoice['eWaybill'] ?? invoice['ewayBill'] ?? '').toString();

    CommonDetailsDialog.show(
      context,
      title: number.isNotEmpty ? 'Invoice: $number' : 'Invoice Details',
      details: [
        CommonDetailItem('Invoice Number', number),
        CommonDetailItem('Invoice Date', invDate != null ? _fmtDate(invDate) : ''),
        CommonDetailItem('Value', value),
        CommonDetailItem('e-Waybill', eway),
        CommonDetailItem('Expiry Date', expiry != null ? _fmtDate(expiry) : ''),
      ],
    );
  }
}
