import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/sheets/serial_numbers_sheet.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/material_issue_controller.dart';
import '../../models/material_issue_model.dart';

class MaterialIssueItemActionCard extends StatelessWidget {
  final int index;
  final MaterialIssueDetailModel item;
  final MaterialIssueModel header;
  final String actionType;
  final MaterialIssueController controller;

  const MaterialIssueItemActionCard({
    super.key,
    required this.index,
    required this.item,
    required this.header,
    required this.actionType,
    required this.controller,
  });

  Widget _buildHeaderAction(ThemeData theme, bool hasSelectionOption, bool isSelected) {
    if (hasSelectionOption) {
      return SizedBox(
        width: 24,
        height: 24,
        child: Checkbox(
          value: isSelected,
          activeColor: theme.primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          onChanged: (val) {
            if (val == true) {
              controller.selectedItemIds.add(item.id);
            } else {
              controller.selectedItemIds.remove(item.id);
            }
          },
        ),
      );
    }

    if (actionType == 'Issue') {
      final approved = item.approvedQty ?? 0;
      final issued = item.issuedQty ?? 0;
      if (approved > 0 && approved == issued) {
        return CommonCardBadge.status("ISSUED");
      }
      return CommonCardBadge.status("PENDING");
    } else if (actionType == 'Consume' || actionType == 'Return') {
      final issued = item.issuedQty ?? 0;
      final consumed = item.consumedQty ?? 0;
      final returned = item.returnedQty ?? 0;

      if (issued == 0) {
        return CommonCardBadge.status("PENDING");
      } else if (issued > 0 && issued == (consumed + returned)) {
        return CommonCardBadge.status("CLOSED");
      }
      return CommonCardBadge.status("PENDING");
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final maxQty = actionType == 'Issue'
        ? ((item.approvedQty ?? 0) - (item.issuedQty ?? 0))
        : ((actionType == 'Consume' || actionType == 'Return')
        ? ((item.issuedQty ?? 0) - ((item.consumedQty ?? 0) + (item.returnedQty ?? 0)))
        : (item.issuedQty ?? 0));

    return Obx(() {
      final isSelected = controller.selectedItemIds.contains(item.id);
      final hasSelectionOption =
          (actionType == 'Issue' || actionType == 'Consume' || actionType == 'Return') && maxQty > 0;

      return CommonCard(
        isSelected: isSelected,
        onTap: hasSelectionOption
            ? () {
          FocusScope.of(context).unfocus();
          if (isSelected) {
            controller.selectedItemIds.remove(item.id);
          } else {
            controller.selectedItemIds.add(item.id);
          }
        }
            : null,
        header: CommonCardHeader(
          title: (item.itemName ?? '—').toUpperCase(),
          leading: Row(
            children: [
              // Serial Number Circle
              Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    "${index + 1}",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (item.itemName ?? '—').toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                        letterSpacing: 0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      "Code: ${item.itemCode ?? '—'}",
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? const Color(0xFFCBD5E1) : Colors.grey.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            _buildHeaderAction(theme, hasSelectionOption, isSelected),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: (actionType == 'Return' || actionType == 'Consume')
                    ? [
                  _buildCompactMetric("ISSUED QTY", item.issuedQty, isDark: isDark),
                  _buildVerticalDivider(isDark),
                  _buildCompactMetric("CONSUMED QTY", item.consumedQty, isDark: isDark),
                  _buildVerticalDivider(isDark),
                  _buildCompactMetric("RETURNED QTY", item.returnedQty, isDark: isDark),
                ]
                    : [
                  _buildCompactMetric("REQUESTED QTY", item.requestedQty, isDark: isDark),
                  _buildVerticalDivider(isDark),
                  _buildCompactMetric("APPROVED QTY", item.approvedQty, isDark: isDark),
                  _buildVerticalDivider(isDark),
                  _buildCompactMetric("ISSUED QTY", item.issuedQty, isDark: isDark),
                  _buildVerticalDivider(isDark),
                  _buildCompactMetric(
                    "AVAILABLE QTY",
                    (controller.itemStockQtys[item.id]?.value ?? 0).toInt(),
                    isGreen: true,
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            if (maxQty > 0) ...[
              if (item.serialNumber == true && actionType != 'Consume') ...[
                const SizedBox(height: 12),
                _buildInlineSerialSection(context, maxQty.toDouble(), theme),
              ],

              const SizedBox(height: 12),

              // Inputs Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomTextField(
                      controller: controller.qtyControllers[item.id],
                      label: "Qty (Max $maxQty)",
                      hintText: "0",
                      keyboardType: TextInputType.number,
                      isRequired: true,
                      onChanged: (val) {
                        final double? entered = double.tryParse(val);
                        if (entered != null && entered > maxQty.toDouble()) {
                          controller.qtyControllers[item.id]?.text = maxQty.toString();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: CustomTextField(
                      controller: controller.remarkControllers[item.id],
                      label: "Remarks",
                      hintText: "Add note...",
                      isRequired: true,
                    ),
                  ),
                ],
              ),
            ],

            if (actionType != 'Issue' && actionType != 'Consume' && actionType != 'Return') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () => controller.handleInlineAction(item, header, actionType),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: controller.getActionColor(actionType),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : Text(
                    actionType.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildVerticalDivider(bool isDark) {
    return Container(
      height: 16,
      width: 1,
      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
    );
  }

  Widget _buildCompactMetric(String label, num? value, {bool isGreen = false, bool isDark = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              color: isGreen
                  ? const Color(0xFF10B981)
                  : (isDark ? const Color(0xFF94A3B8) : Colors.grey.shade800),
              fontWeight: FontWeight.bold,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "${value ?? 0}",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isGreen
                  ? const Color(0xFF047857)
                  : (isDark ? Colors.white : const Color(0xFF334155)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineSerialSection(BuildContext context, double maxQty, ThemeData theme) {
    return GestureDetector(
      onTap: () async {
        final double currentQty =
            double.tryParse(controller.qtyControllers[item.id]?.text ?? '') ?? maxQty;
        final result = await SerialNumbersSheet.show(
          context: context,
          requiredCount: currentQty.toInt(),
          existingEntries: [],
        );
        if (result != null) {
          controller.itemSerials[item.id]?.assignAll(List<String>.from(result['serials']));
          controller.qtyControllers[item.id]?.text =
              controller.itemSerials[item.id]?.length.toString() ?? '';
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.primaryColor.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Icon(Icons.qr_code_scanner, size: 15, color: theme.primaryColor),
            const SizedBox(width: 8),
            Text(
              "Serials",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.primaryColor),
            ),
            const Spacer(),
            Obx(() => Text(
              "${controller.itemSerials[item.id]?.length ?? 0} selected",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
              ),
            )),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
