import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/navigation/gradient_app_bar.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/deps_controller.dart';
import 'widgets/deps_add_incident_dialog.dart';
import 'widgets/deps_add_investigation_dialog.dart';
import 'widgets/deps_gc_details_dialog.dart';
import 'widgets/deps_serials_dialog.dart';

class DepsFormScreen extends StatelessWidget {
  const DepsFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DepsController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72.0),
        child: Obx(() => GradientAppBar(
          title: controller.isEditMode ? 'edit_deps'.tr : 'deps_form'.tr,
          leading: Center(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35), width: 1.0),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                child: const Center(
                  child: Icon(Icons.arrow_back, size: 20, color: AppColors.white),
                ),
              ),
            ),
          ),
        )),
      ),
      body: Obx(() {
        if (controller.isLoadingDetails.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. GC / Consignment Selection with Eye Icon Button
                    Obx(() {
                      final gc = controller.selectedGcDetails.value;
                      final isLoadingGc = controller.isLoadingGcDetails.value;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: LazyMockupSearchableDropdown(
                              label: 'consignment'.tr,
                              hint: 'search_cn_number'.tr,
                              isRequired: true,
                              value: controller.selectedGcId.value,
                              selectedOptionData: controller.selectedGcDetails.value,
                              endpoint: Endpoints.searchGc(),
                              optionLabel: 'gcNumber',
                              optionValue: 'id',
                              labelField: 'gcNumber',
                              payload: const {
                                "sortOrder": "asc",
                                "sortBy": "gcNumber",
                                "select": {
                                  "id": true,
                                  "gcNumber": true,
                                  "gcDate": true,
                                }
                              },
                              onChanged: (val) {
                                if (val == null) {
                                  controller.onGcSelected(null);
                                }
                              },
                              onOptionSelected: (data) {
                                if (data is Map) {
                                  final mapData = Map<String, dynamic>.from(data);
                                  controller.onGcSelected(
                                    mapData['id']?.toString() ?? controller.selectedGcId.value,
                                    initialDetails: mapData,
                                  );
                                }
                              },
                            ),
                          ),
                          if (isLoadingGc) ...[
                            const SizedBox(width: 8),
                            Container(
                              height: 38,
                              width: 38,
                              alignment: Alignment.center,
                              child: const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          ] else if (gc != null) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => showGcDetailsDialog(context, gc),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  color: theme.primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: theme.primaryColor.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Icon(
                                  Icons.visibility_outlined,
                                  size: 20,
                                  color: theme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    }),
                    const SizedBox(height: 16),

                    // 2. Incidents Section (Shown after GC selection)
                    Obx(() {
                      final gc = controller.selectedGcDetails.value;
                      if (gc == null) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${'incidents'.tr} (${controller.incidentsList.length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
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
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (ctx) => AddIncidentDialog(
                                          controller: controller,
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.add, size: 16, color: Colors.white),
                                          const SizedBox(width: 4),
                                          Text(
                                            'add_incident'.tr,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          if (controller.incidentsList.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.assignment_late_outlined,
                                      size: 40, color: Colors.grey.shade400),
                                  const SizedBox(height: 8),
                                  Text(
                                    'no_incidents_added'.tr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'click_add_incident'.tr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.incidentsList.length,
                              separatorBuilder: (ctx, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final inc = controller.incidentsList[index];
                                final incNumber = inc['depsIncidentNumber']?.toString();
                                final investigatorId = inc['investigatorId']?.toString();
                                final respPersons = (inc['responsiblePersons'] as List?) ?? [];
                                final attachments = (inc['attachments'] as List?) ?? [];
                                final findingName = inc['investigationFindingName']?.toString();

                                return CommonItemCard(
                                  index: index + 1,
                                  margin: EdgeInsets.zero,
                                  titleWidget: Text(
                                    incNumber != null && incNumber.isNotEmpty
                                        ? '$incNumber  ${inc['depsType'] ?? 'Damage'}'
                                        : 'Incident #${index + 1} (${inc['depsType'] ?? 'Damage'})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  actions: [
                                    if (controller.isEditMode &&
                                        controller.editingDepsId.value != null &&
                                        (investigatorId == null || investigatorId.isEmpty)) ...[
                                      InkWell(
                                        onTap: () {
                                          showDepsAddInvestigationDialog(
                                            context: context,
                                            depsId: controller.editingDepsId.value!,
                                            incident: inc,
                                            onSaved: () {
                                              controller.openEditForm(controller.editingDepsId.value!);
                                            },
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(6),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: theme.primaryColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.search, size: 14, color: theme.primaryColor),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Investigation',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: theme.primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    CommonItemCardIconButton.edit(
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (ctx) => AddIncidentDialog(
                                            controller: controller,
                                            initialIncident: inc,
                                            incidentIndex: index,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 4),
                                    CommonItemCardIconButton.delete(
                                      onTap: () {
                                        controller.removeIncident(index);
                                      },
                                    ),
                                  ],
                                  bodyPadding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(child: _summaryRow('Reason', inc['depsReasonName'] ?? '—', theme)),
                                          const SizedBox(width: 8),
                                          Expanded(child: _summaryRow('Location', inc['incidentLocation'] ?? '—', theme)),
                                          const SizedBox(width: 8),
                                          Expanded(child: _summaryRow('Event', inc['incidentEvent'] ?? '—', theme)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(child: _summaryRow('Reported By', inc['reportedBy'] ?? '—', theme)),
                                          const SizedBox(width: 8),
                                          Expanded(child: _summaryRow('Pkg Qty', '${inc['incidentPkgQty'] ?? 1}', theme)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _summaryRow(
                                              'Claim Amount',
                                              inc['claimAmount'] != null && inc['claimAmount'].toString().isNotEmpty
                                                  ? '₹${inc['claimAmount']}'
                                                  : '—',
                                              theme,
                                              isBold: true,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if ((inc['packageSerials'] as List?)?.isNotEmpty ?? false) ...[
                                        const SizedBox(height: 8),
                                        InkWell(
                                          onTap: () {
                                            final serialsList = (inc['packageSerials'] as List)
                                                .map((e) => e.toString())
                                                .toList();
                                            showSerialsDialog(
                                              context,
                                              serialsList,
                                              incNumber != null && incNumber.isNotEmpty
                                                  ? incNumber
                                                  : 'Incident #${index + 1}',
                                            );
                                          },
                                          borderRadius: BorderRadius.circular(8),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: theme.primaryColor.withValues(alpha: 0.08),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(
                                                color: theme.primaryColor.withValues(alpha: 0.2),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    Icon(Icons.qr_code_rounded, size: 16, color: theme.primaryColor),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      'SERIAL NUMBERS (${(inc['packageSerials'] as List).length})',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.bold,
                                                        color: theme.primaryColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: theme.primaryColor),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                      if ((findingName != null && findingName.isNotEmpty) ||
                                          respPersons.isNotEmpty ||
                                          attachments.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            if (findingName != null && findingName.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.purple.shade50,
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: Colors.purple.shade200),
                                                ),
                                                child: Text(
                                                  'Finding: $findingName',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.purple.shade700,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            if (respPersons.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange.shade50,
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: Colors.orange.shade200),
                                                ),
                                                child: Text(
                                                  '👤 ${respPersons.length} Responsible',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.orange.shade800,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            if (attachments.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: Colors.blue.shade200),
                                                ),
                                                child: Text(
                                                  '📎 ${attachments.length} Files',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.blue.shade700,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            Obx(() {
              if (controller.selectedGcDetails.value == null) {
                return const SizedBox.shrink();
              }

              final isSubmitting = controller.isSubmitting.value;

              return Stack(
                children: [
                  CommonFormActionBar(
                    onSaveDraft: () {
                      showCommonDialog(
                        title: 'reset_form'.tr,
                        message: 'reset_form_confirm'.tr,
                        confirmText: 'reset'.tr,
                        isError: true,
                        onConfirm: () {
                          controller.clearForm();
                          SnackbarHelper.showSuccess('Form reset successfully', title: "Success");
                        },
                      );
                    },
                    saveDraftLabel: 'reset_form'.tr,
                    saveDraftIcon: Icons.restart_alt_rounded,
                    saveDraftUsePrimaryColor: false,
                    showSaveDraft: true,
                    onSubmit: isSubmitting
                        ? null
                        : () async {
                            if (controller.selectedGcId.value == null || controller.selectedGcId.value!.isEmpty) {
                              showCommonDialog(
                                title: 'error'.tr,
                                message: 'Please select a Consignment number.',
                                isError: true,
                              );
                              return;
                            }
                            if (controller.incidentsList.isEmpty) {
                              showCommonDialog(
                                title: 'error'.tr,
                                message: 'Please add at least 1 incident before submitting.',
                                isError: true,
                              );
                              return;
                            }
                            final success = await controller.submitDepsForm();
                            if (success) {
                              Get.until((route) => Get.currentRoute == AppRoutes.deps || route.isFirst);
                            }
                          },
                    submitLabel: isSubmitting
                        ? 'saving_label'.tr
                        : (controller.isEditMode ? 'update_label'.tr : 'submit_label'.tr),
                    submitIcon: isSubmitting ? Icons.hourglass_top : Icons.check_circle_outline,
                    submitColor: theme.primaryColor,
                    showSubmit: true,
                  ),
                  if (isSubmitting)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black12,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        );
      }),
    );
  }

  Widget _summaryRow(String label, String value, ThemeData theme, {bool isBold = false, Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '—',
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ??
                (theme.brightness == Brightness.dark
                    ? Colors.white70
                    : Colors.black87),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
