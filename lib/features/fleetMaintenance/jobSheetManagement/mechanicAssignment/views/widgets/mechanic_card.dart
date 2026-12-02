import 'package:flutter/material.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../models/mechanic_assignment_model.dart';

class MechanicCard extends StatelessWidget {
  final MechanicOption mechanic;
  final VoidCallback onDelete;

  const MechanicCard({
    super.key,
    required this.mechanic,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CommonCard(
        header: CommonCardHeader(
          title: mechanic.name,
          actions: [
            CommonCardBadge(
              label: mechanic.isActive ? "Active" : "Inactive",
              backgroundColor: mechanic.isActive
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFFF1F2),
              textColor: mechanic.isActive
                  ? const Color(0xFF047857)
                  : const Color(0xFFBE123C),
            ),
            const SizedBox(width: 8),
            CommonCardIconButton(
              icon: Icons.delete_outline,
              color: Colors.red.withValues(alpha: 0.1),
              iconColor: Colors.red,
              size: 28,
              iconSize: 16,
              onTap: onDelete,
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonCardMetaText(
              label: 'Type',
              value: mechanic.mechanicType ?? 'N/A',
            ),
            const SizedBox(height: 6),
            CommonCardMetaText(
              label: 'Email',
              value: mechanic.email ?? 'N/A',
            ),
            const SizedBox(height: 6),
            CommonCardMetaText(
              label: 'Phone',
              value: mechanic.phone ?? 'N/A',
            ),
          ],
        ),
      ),
    );
  }
}
