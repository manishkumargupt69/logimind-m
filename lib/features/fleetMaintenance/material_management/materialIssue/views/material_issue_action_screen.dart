import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/material_issue_controller.dart';
import '../models/material_issue_model.dart';
import 'widgets/material_issue_item_action_card.dart';
import 'widgets/mr_header_info_card.dart';

class MaterialIssueActionScreen extends StatelessWidget {
  final List<MaterialIssueDetailModel> items;
  final MaterialIssueModel header;
  final String actionType;
  final MaterialIssueController controller;

  const MaterialIssueActionScreen({
    super.key,
    required this.items,
    required this.header,
    required this.actionType,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56.0),
        child: GradientAppBar(
          title: '$actionType Material',
          leading: Center(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.0),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                child: const Center(child: Icon(Icons.arrow_back, size: 20, color: AppColors.white)),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MRHeaderInfoCard(header: header, actionType: actionType),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                "SELECT ITEMS TO ${actionType.toUpperCase()}",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black45,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return MaterialIssueItemActionCard(
                  index: index,
                  item: items[index],
                  header: header,
                  actionType: actionType,
                  controller: controller,
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        final count = controller.selectedItemIds.length;
        final isDisabled = count == 0 || controller.isSubmitting.value;
        final actionLabel = actionType == 'Issue'
            ? 'Issue'
            : (actionType == 'Consume' ? 'Consume' : 'Return');

        return CommonFormActionBar(
          onSubmit: isDisabled
              ? null
              : () {
            if (actionType == 'Issue') {
              controller.handleBulkIssue(items, header);
            } else if (actionType == 'Consume') {
              controller.handleBulkConsume(items, header);
            } else if (actionType == 'Return') {
              controller.handleBulkReturn(items, header);
            }
          },
          submitLabel: '$actionLabel Selected Items ($count)'.toUpperCase(),
          isSubmitting: controller.isSubmitting.value,
          submitColor: Theme.of(context).primaryColor,
        );
      }),
    );
  }
}
