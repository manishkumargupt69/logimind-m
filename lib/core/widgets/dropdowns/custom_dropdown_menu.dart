import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomDropdownMenu extends StatelessWidget {
  final String label;
  final String? hintText;
  final String? initialSelection;
  final List<DropdownMenuEntry<String>> entries;
  final ValueChanged<String?> onSelected;
  final RxString activeDropdown;
  final String fieldKey;

  const CustomDropdownMenu({
    super.key,
    required this.label,
    this.hintText,
    this.initialSelection,
    required this.entries,
    required this.onSelected,
    required this.activeDropdown,
    required this.fieldKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => activeDropdown.value = fieldKey, // Raw pointer listener detects tap instantly on CustomDropdownMenu
      child: Obx(() {
        final isFocused = activeDropdown.value == fieldKey;
        final fillColor = isFocused
            ? theme.primaryColor.withValues(alpha: 0.05) // Subtle 5% theme shade
            : Colors.transparent;

        return DropdownMenu<String>(
          expandedInsets: EdgeInsets.zero,
          requestFocusOnTap: false,
          trailingIcon: const SizedBox.shrink(),
          selectedTrailingIcon: const SizedBox.shrink(),
          initialSelection: initialSelection,
          label: Text(label),
          hintText: hintText,
          textStyle: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
          menuStyle: MenuStyle(
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            backgroundColor: WidgetStateProperty.all(theme.colorScheme.surface),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: fillColor,
            constraints: const BoxConstraints(maxHeight: 40, minHeight: 40),
            labelStyle: TextStyle(color: theme.colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w600),
            floatingLabelStyle: TextStyle(color: theme.colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w600),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: theme.primaryColor, width: 1.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: theme.primaryColor, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: theme.primaryColor, width: 1.6),
            ),
          ),
          dropdownMenuEntries: entries,
          onSelected: (val) {
            onSelected(val);
            activeDropdown.value = ''; // Automatically reset active highlight on selection
          },
        );
      }),
    );
  }
}