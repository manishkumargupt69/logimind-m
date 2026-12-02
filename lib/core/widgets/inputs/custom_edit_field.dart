import 'package:flutter/material.dart';

class CustomEditField extends StatelessWidget {
  final String label;
  final String value;
  final bool isRequired;
  final VoidCallback? onTap;
  final bool showEditIcon;

  const CustomEditField({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.isRequired = false,
    this.showEditIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cleanLabel = label.replaceAll('*', '').trim().toUpperCase();
    final bool canEdit = onTap != null && showEditIcon;

    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          RichText(
            text: TextSpan(
              text: cleanLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 10,
                letterSpacing: 1.1,
                color: theme.colorScheme.primary, // App primary theme color
              ),
              children: [
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : (onTap != null ? 'Select ${cleanLabel.toLowerCase()}' : '—'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500, // Standard font weight
                color: value.isNotEmpty ? const Color(0xFF1E293B) : Colors.grey.shade400,
              ),
            ),
          ),
          if (canEdit) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.edit_outlined,
              size: 16,
              color: theme.colorScheme.primary, // Matches primary theme color
            ),
          ],
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: content,
      );
    }
    return content;
  }
}