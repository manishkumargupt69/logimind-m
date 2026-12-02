import 'package:flutter/material.dart';

class CustomDropdown<T> extends StatefulWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final bool isRequired;
  final bool searchable;

  const CustomDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.isRequired = false,
    this.searchable = false,
  });

  @override
  State<CustomDropdown<T>> createState() => _CustomDropdownState<T>();
}

class _CustomDropdownState<T> extends State<CustomDropdown<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Focus(
      focusNode: _focusNode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: widget.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: _focusNode.hasFocus
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
              children: [
                if (widget.isRequired)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (widget.searchable)
            _SearchableDropdownTrigger<T>(
              label: widget.label,
              hint: widget.hint,
              value: widget.value,
              items: widget.items,
              onChanged: widget.onChanged,
              theme: theme,
              focusNode: _focusNode,
            )
          else
            Focus(
              onFocusChange: (hasFocus) {
                if (hasFocus) {
                  _focusNode.requestFocus();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _focusNode.hasFocus
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                    width: _focusNode.hasFocus ? 2.0 : 1.0,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: theme.inputDecorationTheme.fillColor,
                ),
                height: 56,
                alignment: Alignment.centerLeft,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: widget.value,
                    items: widget.items,
                    onChanged: (v) {
                      _focusNode.requestFocus();
                      widget.onChanged(v);
                    },
                    hint: Text(
                      widget.hint ?? 'Select ${widget.label}',
                      style: theme.inputDecorationTheme.hintStyle,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isExpanded: true,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: _focusNode.hasFocus
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchableDropdownTrigger<T> extends StatelessWidget {
  final String label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final ThemeData theme;
  final FocusNode focusNode;

  const _SearchableDropdownTrigger({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.theme,
    required this.focusNode,
  });

  String _displayLabel() {
    if (value == null) return hint ?? 'Select $label';
    final match = items.where((i) => i.value == value).firstOrNull;
    if (match == null) return value.toString();
    final child = match.child;
    if (child is Text) return child.data ?? value.toString();
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final selected = value != null;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        focusNode.requestFocus();
        _openSearchSheet(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(
            color: focusNode.hasFocus
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            width: focusNode.hasFocus ? 2.0 : 1.0,
          ),
          borderRadius: BorderRadius.circular(12),
          color: theme.inputDecorationTheme.fillColor,
        ),
        height: 56,
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Expanded(
              child: Text(
                _displayLabel(),
                overflow: TextOverflow.ellipsis,
                style: selected
                    ? theme.textTheme.bodyMedium
                    : theme.inputDecorationTheme.hintStyle ??
                    theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: focusNode.hasFocus ? theme.colorScheme.primary : null,
            ),
          ],
        ),
      ),
    );
  }

  void _openSearchSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _SearchSheet<T>(
        label: label,
        items: items,
        selected: value,
        onSelect: (v) {
          onChanged(v);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }
}

class _SearchSheet<T> extends StatefulWidget {
  final String label;
  final List<DropdownMenuItem<T>> items;
  final T? selected;
  final ValueChanged<T?> onSelect;

  const _SearchSheet({
    required this.label,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  final _controller = TextEditingController();
  List<DropdownMenuItem<T>> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _controller.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _controller.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.items
          : widget.items.where((item) {
        final child = item.child;
        final label = child is Text
            ? (child.data ?? item.value.toString())
            : item.value.toString();
        return label.toLowerCase().contains(q);
      }).toList();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (ctx, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                widget.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filtered.isEmpty ? 1 : _filtered.length,
                itemBuilder: (ctx, i) {
                  if (_filtered.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No results',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  final item = _filtered[i];
                  final isSelected = item.value == widget.selected;
                  return ListTile(
                    title: item.child,
                    selected: isSelected,
                    selectedColor: theme.colorScheme.primary,
                    trailing: isSelected
                        ? Icon(
                      Icons.check,
                      color: theme.colorScheme.primary,
                      size: 20,
                    )
                        : null,
                    onTap: () => widget.onSelect(item.value),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}