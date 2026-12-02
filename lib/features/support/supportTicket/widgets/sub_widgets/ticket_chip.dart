import 'package:flutter/material.dart';
import 'package:transportation/core/constants/app_colors.dart';

class TicketChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final Color? textColor;

  const TicketChip({
    super.key,
    required this.label,
    required this.icon,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? AppColors.grey.withValues(alpha: 0.1);
    final txtColor = textColor ?? AppColors.grey800;
    final iconColor = textColor ?? AppColors.grey700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: txtColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: txtColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}