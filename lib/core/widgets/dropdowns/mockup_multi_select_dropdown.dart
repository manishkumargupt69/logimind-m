import 'dart:async';
import 'package:flutter/material.dart';

class MockupMultiSelectDropdown extends StatefulWidget {
  final String label;
  final String hint;
  final String valueText; // Pre-read reactive text value
  final List<String> selectedValues;
  final List<Map<String, dynamic>> items;
  final void Function(List<String> selections) onChanged;
  final String optionLabelKey;
  final String optionValueKey;
  final bool showSelectAll;

  const MockupMultiSelectDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.valueText,
    required this.selectedValues,
    required this.items,
    required this.onChanged,
    this.optionLabelKey = 'description',
    this.optionValueKey = 'codeValue',
    this.showSelectAll = true,
  });

  @override
  State<MockupMultiSelectDropdown> createState() => _MockupMultiSelectDropdownState();
}

class _MockupMultiSelectDropdownState extends State<MockupMultiSelectDropdown> {
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  List<Map<String, dynamic>> _selectedOptions = [];
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _syncSelectedOptions();
    _searchController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant MockupMultiSelectDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedValues != oldWidget.selectedValues || widget.items != oldWidget.items) {
      _syncSelectedOptions();
    }
  }

  void _syncSelectedOptions() {
    _selectedOptions = widget.items.where((item) {
      final val = item[widget.optionValueKey]?.toString();
      return widget.selectedValues.contains(val);
    }).toList();
  }

  @override
  void dispose() {
    _closeDropdown();
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    if (_isOpen) return;
    _focusNode.requestFocus();

    final renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;

    _overlayEntry = _createOverlayEntry(size);
    Overlay.of(context).insert(_overlayEntry!);

    setState(() {
      _isOpen = true;
    });
  }

  void _closeDropdown() {
    if (!_isOpen) return;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _focusNode.unfocus();
    setState(() {
      _isOpen = false;
      _searchController.clear();
    });
  }

  void _removeOption(Map<String, dynamic> option) {
    final val = option[widget.optionValueKey]?.toString();
    setState(() {
      _selectedOptions.removeWhere((x) => x[widget.optionValueKey]?.toString() == val);
    });
    final values = _selectedOptions
        .map((opt) => opt[widget.optionValueKey]?.toString() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    widget.onChanged(values);
    _searchController.clear();
  }

  OverlayEntry _createOverlayEntry(Size targetSize) {
    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeDropdown,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 4),
              child: Material(
                elevation: 8,
                shadowColor: Colors.black.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: Container(
                  width: targetSize.width,
                  constraints: const BoxConstraints(maxHeight: 300),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: _DropdownLocalOverlayContent(
                    items: widget.items,
                    optionValueKey: widget.optionValueKey,
                    optionLabelKey: widget.optionLabelKey,
                    showSelectAll: widget.showSelectAll,
                    initialSelected: _selectedOptions,
                    onSelectionChanged: (selected) {
                      setState(() {
                        _selectedOptions = List<Map<String, dynamic>>.from(selected);
                      });
                      final values = _selectedOptions
                          .map((opt) => opt[widget.optionValueKey]?.toString() ?? '')
                          .where((s) => s.isNotEmpty)
                          .toList();
                      widget.onChanged(values);
                    },
                    searchController: _searchController,
                    hint: widget.hint,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFocused = _isOpen;
    final fillColor = isFocused ? Colors.grey.shade50 : Colors.white;

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: Container(
          color: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.label.isNotEmpty) ...[
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: widget.label.replaceAll('*', '').trim().toUpperCase(),
                      ),
                      if (widget.label.contains('*'))
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Container(
                constraints: const BoxConstraints(minHeight: 38),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isFocused ? theme.primaryColor : Colors.grey.shade300,
                    width: isFocused ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ..._selectedOptions.map((opt) {
                            final label = (opt[widget.optionLabelKey] ?? '').toString();
                            return Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      label,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF334155),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _removeOption(opt),
                                    child: const Icon(
                                      Icons.cancel,
                                      size: 14,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          IntrinsicWidth(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 60),
                              child: TextField(
                                controller: _searchController,
                                focusNode: _focusNode,
                                onTap: () {
                                  if (!_isOpen) {
                                    _openDropdown();
                                  }
                                },
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText: _selectedOptions.isEmpty ? widget.hint : '',
                                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.hintColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  filled: false,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isFocused ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      color: theme.hintColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropdownLocalOverlayContent extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final String optionValueKey;
  final String optionLabelKey;
  final List<Map<String, dynamic>> initialSelected;
  final ValueChanged<List<Map<String, dynamic>>> onSelectionChanged;
  final TextEditingController searchController;
  final String hint;

  final bool showSelectAll;

  const _DropdownLocalOverlayContent({
    required this.items,
    required this.optionValueKey,
    required this.optionLabelKey,
    this.showSelectAll = true,
    required this.initialSelected,
    required this.onSelectionChanged,
    required this.searchController,
    required this.hint,
  });

  @override
  State<_DropdownLocalOverlayContent> createState() => _DropdownLocalOverlayContentState();
}

class _DropdownLocalOverlayContentState extends State<_DropdownLocalOverlayContent> {
  List<Map<String, dynamic>> _tempSelected = [];
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _tempSelected = List<Map<String, dynamic>>.from(widget.initialSelected);
    widget.searchController.addListener(_onSearchChanged);
    _searchText = widget.searchController.text;
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) {
      setState(() {
        _searchText = widget.searchController.text;
      });
    }
  }

  bool _isSelected(Map<String, dynamic> item) {
    final val = item[widget.optionValueKey]?.toString();
    return _tempSelected.any((x) => x[widget.optionValueKey]?.toString() == val);
  }

  void _toggleSelection(Map<String, dynamic> item) {
    final val = item[widget.optionValueKey]?.toString();
    final index = _tempSelected.indexWhere((x) => x[widget.optionValueKey]?.toString() == val);
    setState(() {
      if (index >= 0) {
        _tempSelected.removeAt(index);
      } else {
        _tempSelected.add(item);
      }
    });
    widget.onSelectionChanged(_tempSelected);
  }

  void _toggleSelectAll(List<Map<String, dynamic>> filteredOptions, bool isAllSelected) {
    setState(() {
      if (isAllSelected) {
        // Deselect all filtered items
        final filterValues = filteredOptions
            .map((item) => item[widget.optionValueKey]?.toString())
            .toSet();
        _tempSelected.removeWhere((item) => filterValues.contains(item[widget.optionValueKey]?.toString()));
      } else {
        // Select all filtered items that are not yet selected
        for (final item in filteredOptions) {
          final val = item[widget.optionValueKey]?.toString();
          if (!_tempSelected.any((x) => x[widget.optionValueKey]?.toString() == val)) {
            _tempSelected.add(item);
          }
        }
      }
    });
    widget.onSelectionChanged(_tempSelected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final query = _searchText.trim().toLowerCase();
    final filteredOptions = widget.items.where((item) {
      final label = item[widget.optionLabelKey]?.toString().toLowerCase() ?? '';
      final val = item[widget.optionValueKey]?.toString().toLowerCase() ?? '';
      return label.contains(query) || val.contains(query);
    }).toList();

    final isAllSelected = filteredOptions.isNotEmpty &&
        filteredOptions.every((item) => _isSelected(item));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showSelectAll && filteredOptions.isNotEmpty) ...[
          Material(
            color: isAllSelected ? colorScheme.primary.withOpacity(0.08) : Colors.transparent,
            child: InkWell(
              onTap: () => _toggleSelectAll(filteredOptions, isAllSelected),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Select All',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isAllSelected ? colorScheme.primary : Colors.black87,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: isAllSelected,
                        activeColor: colorScheme.primary,
                        checkColor: Colors.white,
                        onChanged: (val) => _toggleSelectAll(filteredOptions, isAllSelected),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
        ],
        Flexible(
          child: filteredOptions.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No items found',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: filteredOptions.length,
                  itemBuilder: (context, index) {
                    final item = filteredOptions[index];
                    final label = (item[widget.optionLabelKey] ?? '').toString();
                    final isSelected = _isSelected(item);

                    return Material(
                      color: isSelected ? colorScheme.primary.withOpacity(0.08) : Colors.transparent,
                      child: InkWell(
                        onTap: () => _toggleSelection(item),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? colorScheme.primary : Colors.black87,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: isSelected,
                                  activeColor: colorScheme.primary,
                                  checkColor: Colors.white,
                                  onChanged: (val) => _toggleSelection(item),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}