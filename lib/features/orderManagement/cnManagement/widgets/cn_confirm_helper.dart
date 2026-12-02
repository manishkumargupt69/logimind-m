import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_confirmation_dialog.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';

import '../controllers/cn_details_controller.dart';
import '../models/cn_model.dart';

class CnConfirmHelper {
  static Future<void> confirmCn(
    BuildContext context, {
    required String gcId,
    required String gcNumber,
    CnModel? item,
    Map<String, dynamic>? data,
  }) async {
    if (gcId.isEmpty) return;

    final resolvedItem = item ?? (data != null ? CnModel.fromJson(data) : null);
    final rawJson = resolvedItem?.rawJson ?? data ?? <String, dynamic>{};

    // 1. Show loading indicator while checking pre-printed status
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    String custId = (rawJson['customerId'] ??
            rawJson['customer']?['id'] ??
            (resolvedItem?.customer is Map ? resolvedItem?.customer['id'] : null))
        ?.toString() ??
        '';

    String gcDateRaw = (rawJson['gcDate'] ?? resolvedItem?.gcDate ?? '')?.toString() ?? '';

    final apiService = Get.find<ApiService>();

    // If customerId is not found directly, fetch details-gc as fallback
    if (custId.isEmpty) {
      try {
        final detRes = await apiService.postJson(
          Endpoints.detailsGc(gcId),
          {
            "select": {"customerId": true, "gcDate": true}
          },
        );
        if (detRes is Map && detRes['data'] is Map) {
          final d = detRes['data']['data'] ?? detRes['data'];
          if (d is Map) {
            custId = d['customerId']?.toString() ?? custId;
            if (d['gcDate'] != null) {
              gcDateRaw = d['gcDate'].toString();
            }
          }
        }
      } catch (e) {
        log('Error fetching GC details for confirm: $e');
      }
    }

    // Format date as yyyy-MM-dd
    DateTime dateObj = DateTime.now();
    if (gcDateRaw.isNotEmpty) {
      final parsed = DateTime.tryParse(gcDateRaw) ?? FormattingUtils.parseDateTime(gcDateRaw);
      if (parsed != null) {
        dateObj = parsed;
      }
    }
    final dateStr =
        "${dateObj.year.toString().padLeft(4, '0')}-${dateObj.month.toString().padLeft(2, '0')}-${dateObj.day.toString().padLeft(2, '0')}";

    bool isCnPrePrinted = false;
    if (custId.isNotEmpty) {
      try {
        final payload = {
          "customerId": custId,
          "date": dateStr,
        };
        final res = await apiService.postJson(
          Endpoints.checkPrePrinted(),
          payload,
        );
        if (res is Map && (res['status'] == 'success' || res['success'] == true)) {
          final d = res['data'];
          if (d is Map && d['cn'] == true) {
            isCnPrePrinted = true;
          }
        }
      } catch (e) {
        log('Error calling check-pre-printed in confirmCn: $e');
      }
    }

    // Dismiss loading indicator
    if (context.mounted && Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    if (!context.mounted) return;

    if (isCnPrePrinted) {
      // Auto-fill with current CN number
      final initialNumber = (gcNumber.isNotEmpty && gcNumber != 'No CN') ? gcNumber : '';
      final textCtrl = TextEditingController(text: initialNumber);

      await showCommonFormDialog(
        context: context,
        title: 'Confirm CN',
        maxWidth: 400,
        showCloseButton: true,
        closeButtonText: 'Cancel',
        showSaveButton: true,
        saveButtonText: 'Submit',
        saveButtonStyle: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        ),
        onClose: () => Navigator.of(context).pop(),
        onCloseButton: () => Navigator.of(context).pop(),
        onSave: () async {
          final enteredNo = textCtrl.text.trim();
          if (enteredNo.isEmpty) {
            SnackbarHelper.showError('CN Number is required', title: 'Validation Error');
            return;
          }
          Navigator.of(context).pop();
          final controller = Get.find<CnDetailsController>();
          await controller.confirmGc(gcId, gcNumber: enteredNo);
        },
        children: [
          const SizedBox(height: 8),
          CustomTextField(
            label: 'CN Number',
            hintText: 'Enter CN Number',
            isRequired: true,
            controller: textCtrl,
          ),
          const SizedBox(height: 12),
        ],
      );
    } else {
      // Direct confirm with confirmation dialog as before
      final confirmed = await showCommonConfirmationDialog(
        context: context,
        title: 'Confirm CN',
        message:
            'Are you sure you want to confirm Consignment Note ${gcNumber.isNotEmpty && gcNumber != 'No CN' ? gcNumber : ''}?',
        confirmText: 'Confirm CN',
        confirmColor: const Color(0xFF10B981),
        icon: Icons.check_circle_outline_rounded,
        iconColor: const Color(0xFF10B981),
        iconBackgroundColor: const Color(0xFFECFDF5),
      );

      if (confirmed == true && gcId.isNotEmpty) {
        final controller = Get.find<CnDetailsController>();
        await controller.confirmGc(gcId);
      }
    }
  }
}
