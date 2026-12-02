import 'package:flutter/material.dart';

class CustomReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final bool isRequired;

  const CustomReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cleanLabel = label.replaceAll('*', '').trim().toUpperCase();

    return Padding(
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
              value.isNotEmpty ? value : '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500, // Standard font weight
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}