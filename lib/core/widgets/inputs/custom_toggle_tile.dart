import 'package:flutter/material.dart';

class CustomToggleTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double? width;

  const CustomToggleTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final borderColor = value
        ? colorScheme.primary
        : Colors.grey.shade300;

    final borderWidth = value ? 1.4 : 1.0;

    final bgColor = value
        ? colorScheme.primary.withValues(alpha: 0.05)
        : Colors.white;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: borderColor,
              width: borderWidth,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: value ? FontWeight.w600 : FontWeight.w500,
                    color: value ? colorScheme.primary : Colors.black87,
                  ),
                ),
              ),
              Icon(
                value ? Icons.check_circle : Icons.circle_outlined,
                color: value
                    ? colorScheme.primary
                    : Colors.grey.shade400,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}