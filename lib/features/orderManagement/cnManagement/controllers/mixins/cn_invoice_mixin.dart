import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../cn_form_utils.dart';

mixin CnInvoiceMixin on GetxController {
  final invoices = <Map<String, dynamic>>[].obs;
  final editingInvoiceIndex = RxnInt();
  final invoiceNumberController = TextEditingController();
  final invoiceValueController = TextEditingController();
  final eWaybillController = TextEditingController();
  final invoiceDate = Rxn<DateTime>();
  final expiryDate = Rxn<DateTime>();

  num get totalInvoiceValue =>
      invoices.fold<num>(0, (sum, e) => sum + numOrZero(e['value']));

  void clearInvoiceForm() {
    invoiceNumberController.clear();
    invoiceValueController.clear();
    eWaybillController.clear();
    invoiceDate.value = null;
    expiryDate.value = null;
    editingInvoiceIndex.value = null;
    update();
  }

  void addInvoice() {
    final number = invoiceNumberController.text.trim();
    final value = numOrZero(invoiceValueController.text);
    final invDate = invoiceDate.value;

    if (number.isEmpty || invDate == null || value <= 0) {
      SnackbarHelper.showWarning(
        'Please fill all required fields',
        title: 'Error',
      );
      return;
    }

    final invoiceData = {
      'id': editingInvoiceIndex.value != null
          ? invoices[editingInvoiceIndex.value!]['id']
          : DateTime.now().millisecondsSinceEpoch,
      'invoiceNumber': number,
      'invoiceDate': invDate.toIso8601String(),
      'value': value,
      'eWaybill': eWaybillController.text.trim(),
      'expiryDate': expiryDate.value?.toIso8601String(),
    };

    final editIdx = editingInvoiceIndex.value;
    if (editIdx != null && editIdx >= 0 && editIdx < invoices.length) {
      invoices[editIdx] = invoiceData;
      editingInvoiceIndex.value = null;
    } else {
      invoices.add(invoiceData);
    }
    clearInvoiceForm();
    update();
  }

  void removeInvoice(int index) {
    if (index < 0 || index >= invoices.length) return;
    if (editingInvoiceIndex.value == index) {
      clearInvoiceForm();
    } else if (editingInvoiceIndex.value != null && editingInvoiceIndex.value! > index) {
      editingInvoiceIndex.value = editingInvoiceIndex.value! - 1;
    }
    invoices.removeAt(index);
    update();
  }

  void editInvoice(int index) {
    if (index < 0 || index >= invoices.length) return;
    final it = invoices[index];
    editingInvoiceIndex.value = index;
    invoiceNumberController.text = (it['invoiceNumber'] ?? it['invoiceNo'] ?? '')?.toString() ?? '';
    invoiceValueController.text = (it['value'] ?? it['amount'] ?? '')?.toString() ?? '';
    eWaybillController.text = (it['eWaybill'] ?? it['ewayBill'] ?? '')?.toString() ?? '';
    final rawDate = (it['invoiceDate'] ?? it['date'])?.toString();
    if (rawDate != null && rawDate.isNotEmpty) {
      invoiceDate.value = DateTime.tryParse(rawDate);
    } else {
      invoiceDate.value = null;
    }
    final rawExpiry = (it['expiryDate'] ?? it['expiry'])?.toString();
    if (rawExpiry != null && rawExpiry.isNotEmpty) {
      expiryDate.value = DateTime.tryParse(rawExpiry);
    } else {
      expiryDate.value = null;
    }
    update();
  }
}
