import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SortOption {
  final String label;
  final String value;
  const SortOption({required this.label, required this.value});
}

class CommonSortSheet extends StatefulWidget {
  final List<SortOption> sortOptions;
  final String initialSortBy;
  final String initialSortOrder;
  final Function(String sortBy, String sortOrder) onApply;

  const CommonSortSheet({
    super.key,
    required this.sortOptions,
    required this.initialSortBy,
    required this.initialSortOrder,
    required this.onApply,
  });

  @override
  State<CommonSortSheet> createState() => _CommonSortSheetState();
}

class _CommonSortSheetState extends State<CommonSortSheet> {
  late String _sortBy;
  late String _sortOrder;

  @override
  void initState() {
    super.initState();
    _sortBy = widget.initialSortBy;
    _sortOrder = widget.initialSortOrder;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 48,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sort Options',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      // Automatically detect and reset to system default sorting:
                      // If 'createdAt' is supported in the options, reset to 'createdAt' & 'desc'
                      // Otherwise reset to empty (unsorted state)
                      final hasCreatedAt = widget.sortOptions.any((opt) => opt.value == 'createdAt');
                      _sortBy = hasCreatedAt ? 'createdAt' : '';
                      _sortOrder = hasCreatedAt ? 'desc' : '';
                    });
                  },
                  child: const Text('Reset', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Sort By Criteria Dropdown
            Text(
              'Sort By',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: widget.sortOptions.any((opt) => opt.value == _sortBy) ? _sortBy : null,
                  isExpanded: true,
                  hint: const Text('Select field to sort...'),
                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  items: widget.sortOptions.map((opt) {
                    return DropdownMenuItem<String>(
                      value: opt.value,
                      child: Text(
                        opt.label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _sortBy = val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Sort Direction
            Text(
              'Sort Direction',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _SortOrderButton(
                    label: 'Descending',
                    icon: Icons.south_rounded,
                    isSelected: _sortOrder == 'desc',
                    onTap: () => setState(() => _sortOrder = 'desc'),
                    scheme: colorScheme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SortOrderButton(
                    label: 'Ascending',
                    icon: Icons.north_rounded,
                    isSelected: _sortOrder == 'asc',
                    onTap: () => setState(() => _sortOrder = 'asc'),
                    scheme: colorScheme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Apply button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(_sortBy, _sortOrder);
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Apply Sorting', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortOrderButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _SortOrderButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? scheme.primary : scheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: isSelected ? scheme.primary : scheme.onSurface),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? scheme.primary : scheme.onSurface,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}