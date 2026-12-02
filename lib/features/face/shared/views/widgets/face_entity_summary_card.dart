import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/entity_item_model.dart';

class FaceEntitySummaryCard extends StatelessWidget {
  final EntityItemModel? entity;

  const FaceEntitySummaryCard({
    super.key,
    required this.entity,
  });

  @override
  Widget build(BuildContext context) {
    if (entity == null) return const SizedBox.shrink();

    final theme = context.theme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.primaryColor,
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entity!.name,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${'code_label'.tr}: ${entity!.code} | ${'type_label'.tr}: ${entity!.entityType}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
