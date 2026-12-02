import 'dart:async';
import 'package:flutter/material.dart';

class SearchableDropdownItem<T> {
  final T value;
  final String label;
  const SearchableDropdownItem({required this.value, required this.label});
}

class SearchableDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final bool isLoading;
  final List<SearchableDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final bool isRequired;

  const SearchableDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isLoading = false,
    this.isRequired = false,
  });

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: _selectedLabel);
  }

  @override
  void didUpdateWidget(covariant SearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value || widget.items != oldWidget.items) {
      _searchController.text = _selectedLabel;
    }
  }

  @override
  void dispose() {
    _closeDropdown();
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String get _selectedLabel {
    if (widget.value == null) return '';
    try {
      return widget.items.firstWhere((i) => i.value == widget.value).label;
    } catch (_) {
      return '';
    }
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

    // Select all text so user can overwrite it instantly
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );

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
      _searchController.text = _selectedLabel; // Revert typed text back to selection
    });
  }

  OverlayEntry _createOverlayEntry(Size targetSize) {
    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Tap detector barrier to close overlay when clicking outside
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeDropdown,
              ),
            ),
            // Positioned follower directly under the input box container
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
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: _DropdownOverlayContent<T>(
                    items: widget.items,
                    hint: widget.hint,
                    selectedValue: widget.value,
                    searchController: _searchController,
                    selectedLabel: _selectedLabel,
                    onSelected: (value) {
                      widget.onChanged(value);
                      try {
                        final newLabel = widget.items.firstWhere((i) => i.value == value).label;
                        _searchController.text = newLabel;
                      } catch (_) {}
                      _closeDropdown();
                    },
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
    final scheme = theme.colorScheme;
    final isFocused = _isOpen;
    final fillColor = isFocused ? Colors.grey.shade50 : Colors.white;

    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: widget.isLoading ? null : _toggleDropdown,
        borderRadius: BorderRadius.circular(8),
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
                    if (widget.label.contains('*') || widget.isRequired)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: scheme.error, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isFocused ? theme.primaryColor : Colors.grey.shade300,
                  width: isFocused ? 1.4 : 1.0,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      readOnly: widget.isLoading,
                      onTap: () {
                        if (!_isOpen) {
                          _openDropdown();
                        }
                      },
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.hintColor,
                          fontWeight: FontWeight.w500,
                        ),
                        // Explicitly strip out all global theme border properties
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
                  const SizedBox(width: 8),
                  widget.isLoading
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Icon(
                    isFocused ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    color: theme.hintColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownOverlayContent<T> extends StatefulWidget {
  final List<SearchableDropdownItem<T>> items;
  final String hint;
  final T? selectedValue;
  final ValueChanged<T?> onSelected;
  final TextEditingController searchController;
  final String selectedLabel;

  const _DropdownOverlayContent({
    required this.items,
    required this.hint,
    required this.selectedValue,
    required this.onSelected,
    required this.searchController,
    required this.selectedLabel,
  });

  @override
  State<_DropdownOverlayContent<T>> createState() => _DropdownOverlayContentState<T>();
}

class _DropdownOverlayContentState<T> extends State<_DropdownOverlayContent<T>> {
  List<SearchableDropdownItem<T>> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    widget.searchController.addListener(_onSearchChanged);
    _onSearchChanged();
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    if (!mounted) return;
    final q = widget.searchController.text.trim().toLowerCase();
    final selectedLabel = widget.selectedLabel.trim().toLowerCase();

    setState(() {
      _filtered = (q.isEmpty || q == selectedLabel)
          ? widget.items
          : widget.items.where((i) => i.label.toLowerCase().contains(q)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: _filtered.isEmpty
              ? const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No results',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          )
              : ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: _filtered.length,
            itemBuilder: (context, index) {
              final item = _filtered[index];
              final isSelected = item.value != null && item.value == widget.selectedValue;

              return Material(
                color: isSelected ? colorScheme.primary.withOpacity(0.08) : Colors.transparent,
                child: InkWell(
                  onTap: () => widget.onSelected(item.value),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? colorScheme.primary : Colors.black87,
                      ),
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