import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../controllers/pending_approval_controller.dart';
import '../models/approval_model.dart';

class ApprovalActionDialog extends StatefulWidget {
  final ApprovalModel approval;
  final String status;
  final PendingApprovalController controller;
  final void Function({
    required String remarks,
    double? approvedAmount,
    List<Map<String, dynamic>>? materialApprovals,
  }) onConfirm;

  const ApprovalActionDialog({
    super.key,
    required this.approval,
    required this.status,
    required this.controller,
    required this.onConfirm,
  });

  static Future<void> show({
    required BuildContext context,
    required ApprovalModel approval,
    required String status,
    required PendingApprovalController controller,
    required void Function({
      required String remarks,
      double? approvedAmount,
      List<Map<String, dynamic>>? materialApprovals,
    }) onConfirm,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => ApprovalActionDialog(
        approval: approval,
        status: status,
        controller: controller,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<ApprovalActionDialog> createState() => _ApprovalActionDialogState();
}

class _ApprovalActionDialogState extends State<ApprovalActionDialog> {
  late final TextEditingController _remarksController;
  late final TextEditingController _amountController;
  final Map<String, TextEditingController> _materialControllers = {};
  Worker? _materialsWorker;

  @override
  void initState() {
    super.initState();
    _remarksController = TextEditingController();
    final originalAmount = widget.approval.amount ?? 0.0;
    _amountController = TextEditingController(text: originalAmount.toString());

    final isApprove = widget.status.toLowerCase() == 'approved';
    final docTypeCode = widget.approval.documentType?.codeValue?.toLowerCase().trim() ?? '';
    final isJobSheet = docTypeCode == 'jobsheet';
    final isMaterialRequest = docTypeCode == 'materialrequest' || docTypeCode == 'material_request';
    final isMaterialFlow = isJobSheet || isMaterialRequest;
    final targetId = widget.approval.targetDocumentId;

    _syncMaterialControllers();

    _materialsWorker = ever(widget.controller.materialRequirements, (_) {
      if (mounted) {
        _syncMaterialControllers();
        setState(() {});
      }
    });

    if (isApprove && isMaterialFlow) {
      final isAlreadyLoaded = widget.controller.loadedDocumentId.value == targetId &&
          widget.controller.materialRequirements.isNotEmpty;

      if (!isAlreadyLoaded && targetId.isNotEmpty) {
        if (isJobSheet) {
          widget.controller.fetchJobSheetMaterials(targetId);
        } else if (isMaterialRequest) {
          widget.controller.fetchMaterialRequestDetails(targetId);
        }
      } else if (isAlreadyLoaded) {
        widget.controller.isLoadingMaterials.value = false;
        _syncMaterialControllers();
      }
    }
  }

  void _syncMaterialControllers() {
    for (final material in widget.controller.materialRequirements) {
      final matId = material.id?.toString() ?? '';
      if (matId.isNotEmpty && !_materialControllers.containsKey(matId)) {
        _materialControllers[matId] = TextEditingController(
          text: (material.requiredQty ?? 0).toString(),
        );
      }
    }
  }

  @override
  void dispose() {
    // Safely dispose text controllers and workers ONLY when Flutter has fully unmounted the dialog
    _materialsWorker?.dispose();
    _remarksController.dispose();
    _amountController.dispose();
    for (final c in _materialControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _handleSubmit() {
    // 1. Unfocus keyboard and dismiss text selection / floating toolbar
    FocusManager.instance.primaryFocus?.unfocus();

    final remarks = _remarksController.text.trim();
    if (remarks.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Remarks are mandatory.',
        isError: true,
      );
      return;
    }

    final isApprove = widget.status.toLowerCase() == 'approved';
    final docTypeCode = widget.approval.documentType?.codeValue?.toLowerCase().trim() ?? '';
    final isJobSheet = docTypeCode == 'jobsheet';
    final isMaterialRequest = docTypeCode == 'materialrequest' || docTypeCode == 'material_request';
    final isMaterialFlow = isJobSheet || isMaterialRequest;

    List<Map<String, dynamic>>? materialApprovals;
    double? approvedAmount;

    if (isApprove) {
      if (isMaterialFlow) {
        bool hasExceededMaxQty = false;
        bool hasZeroOrEmptyQty = false;

        materialApprovals = widget.controller.materialRequirements.map((material) {
          final matId = material.id?.toString() ?? '';
          final text = _materialControllers[matId]?.text.trim() ?? '';
          final inputQty = double.tryParse(text) ?? 0.0;
          final reqQty = material.requiredQty ?? 0.0;

          if (text.isEmpty || inputQty <= 0) {
            hasZeroOrEmptyQty = true;
          } else if (inputQty > reqQty) {
            hasExceededMaxQty = true;
          }

          return {
            "id": matId,
            "approvedQty": inputQty,
          };
        }).toList();

        if (hasZeroOrEmptyQty) {
          showCommonDialog(
            title: 'Validation Error',
            message: 'Approve quantity must be greater than 0.',
            isError: true,
          );
          return;
        }

        if (hasExceededMaxQty) {
          showCommonDialog(
            title: 'Validation Error',
            message: 'One or more items have approved quantity greater than requested quantity.',
            isError: true,
          );
          return;
        }
      } else {
        final originalAmount = widget.approval.amount ?? 0.0;
        approvedAmount = double.tryParse(_amountController.text) ?? 0.0;
        if (approvedAmount > originalAmount) {
          showCommonDialog(
            title: 'Validation Error',
            message: 'Maximum amount allowed is ₹$originalAmount',
            isError: true,
          );
          return;
        }
      }
    }

    Navigator.of(context).pop();

    widget.onConfirm(
      remarks: remarks,
      approvedAmount: approvedAmount,
      materialApprovals: materialApprovals,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isApprove = widget.status.toLowerCase() == 'approved';
    final docTypeCode = widget.approval.documentType?.codeValue?.toLowerCase().trim() ?? '';
    final isJobSheet = docTypeCode == 'jobsheet';
    final isMaterialRequest = docTypeCode == 'materialrequest' || docTypeCode == 'material_request';
    final isMaterialFlow = isJobSheet || isMaterialRequest;
    final originalAmount = widget.approval.amount ?? 0.0;

    return CommonFormDialog(
      title: isApprove ? 'Approve Request' : 'Reject Request',
      badgeWidget: (isMaterialFlow && isApprove)
          ? Obx(() {
              if (widget.controller.materialRequirements.isEmpty) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${widget.controller.materialRequirements.length} Items',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              );
            })
          : null,
      closeButtonText: 'Cancel',
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: widget.status,
      saveAndCloseButtonStyle: ElevatedButton.styleFrom(
        backgroundColor: isApprove ? AppColors.success : AppColors.error,
        foregroundColor: Colors.white,
      ),
      onSaveAndClose: _handleSubmit,
      children: [
        if (isApprove) ...[
          if (isMaterialFlow) ...[
            Obx(() {
              if (widget.controller.isLoadingMaterials.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (widget.controller.materialRequirements.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'No items found.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontSize: 11,
                      ),
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 18, color: theme.primaryColor),
                      const SizedBox(width: 7),
                      Text(
                        isMaterialRequest ? 'Material Request Details' : 'Material Requirements',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...widget.controller.materialRequirements.map((material) {
                    final matId = material.id?.toString() ?? '';
                    if (matId.isNotEmpty && !_materialControllers.containsKey(matId)) {
                      _materialControllers[matId] = TextEditingController(
                        text: (material.requiredQty ?? 0).toString(),
                      );
                    }
                    final reqQty = material.requiredQty ?? 0.0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 14, color: theme.primaryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  material.item?.nameCode ?? 'Unknown Item',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildDialogInfoPair(
                                  context,
                                  isMaterialRequest ? 'Requested Qty' : 'Required Qty',
                                  '${material.requiredQty ?? 0}',
                                ),
                              ),
                              if (!isMaterialRequest) ...[
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: _buildDialogInfoPair(
                                    context,
                                    'Available Qty',
                                    '${material.availableQty ?? 0}',
                                  ),
                                ),
                              ],
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: StatefulBuilder(
                                  builder: (context, setCardState) {
                                    final text = _materialControllers[matId]?.text.trim() ?? '';
                                    final currentApprove = double.tryParse(text) ?? 0.0;
                                    final isMaxError = currentApprove > reqQty;
                                    final isZeroError = text.isEmpty || currentApprove <= 0;

                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomTextField(
                                          textAlign: TextAlign.center,
                                          controller: _materialControllers[matId],
                                          label: 'Approve Qty',
                                          hintText: 'Qty',
                                          suffixIcon: Icon(
                                            Icons.edit_outlined,
                                            size: 16,
                                            color: theme.primaryColor,
                                          ),
                                          keyboardType: const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                          onChanged: (value) => setCardState(() {}),
                                        ),
                                        if (isMaxError)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 4, left: 4),
                                            child: Text(
                                              'Max: $reqQty',
                                              style: const TextStyle(
                                                color: AppColors.error,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          )
                                        else if (isZeroError)
                                          const Padding(
                                            padding: EdgeInsets.only(top: 4, left: 4),
                                            child: Text(
                                              'Qty must be > 0',
                                              style: TextStyle(
                                                color: AppColors.error,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            }),
          ] else ...[
            StatefulBuilder(
              builder: (context, setDialogState) {
                final currentAmount = double.tryParse(_amountController.text) ?? 0.0;
                final isError = currentAmount > originalAmount;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      controller: _amountController,
                      label: 'Approved Amount',
                      hintText: 'Enter amount',
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.payments_outlined),
                      onChanged: (value) => setDialogState(() {}),
                    ),
                    if (isError)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, left: 4),
                        child: Text(
                          'Maximum amount allowed is ₹$originalAmount',
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
          const SizedBox(height: 12),
        ],
        CustomTextField(
          controller: _remarksController,
          label: 'Remarks',
          hintText: 'Enter remarks here...',
          isRequired: true,
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildDialogInfoPair(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 10,
            letterSpacing: 1.1,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          height: 36,
          alignment: Alignment.center,
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

/// Convenience function to show the dialog
void showApprovalActionDialog({
  required BuildContext context,
  required ApprovalModel approval,
  required String status,
  required PendingApprovalController controller,
  required void Function({
    required String remarks,
    double? approvedAmount,
    List<Map<String, dynamic>>? materialApprovals,
  }) onConfirm,
}) {
  ApprovalActionDialog.show(
    context: context,
    approval: approval,
    status: status,
    controller: controller,
    onConfirm: onConfirm,
  );
}
