import 'package:flutter/material.dart';

class CustomMultiDropdown<T> extends StatefulWidget {
  final String label;
  final List<T> selectedValues;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<List<T>> onChanged;
  final String? hint;
  final bool isRequired;
  final bool enableSearch;
  final String searchHint;
  final bool singleSelect;
  final bool enabled;
  final bool useFormFieldStyle;
  final String? helperText;

  const CustomMultiDropdown({
    super.key,
    required this.label,
    required this.selectedValues,
    required this.items,
    required this.onChanged,
    this.hint,
    this.isRequired = false,
    this.enableSearch = false,
    this.searchHint = 'Search...',
    this.singleSelect = false,
    this.enabled = true,
    this.useFormFieldStyle = false,
    this.helperText,
  });

  @override
  State<CustomMultiDropdown<T>> createState() => _CustomMultiDropdownState<T>();
}

class _CustomMultiDropdownState<T> extends State<CustomMultiDropdown<T>> {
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

  void _showMultiSelectBottomSheet(BuildContext context) {
    FocusScope.of(context).unfocus();
    _focusNode.requestFocus();
    final theme = Theme.of(context);
    final selectedSet = Set<T>.from(widget.selectedValues);
    final searchCtrl = TextEditingController();
    final allItems = widget.items;
    var filtered = allItems;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.5,
              minChildSize: 0.3,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                final mq = MediaQuery.of(context);
                return SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
                    child: SizedBox.expand(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Select ${widget.label}',
                                  style: theme.textTheme.titleLarge,
                                ),
                                TextButton(
                                  onPressed: () {
                                    widget.onChanged(selectedSet.toList());
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Done'),
                                ),
                              ],
                            ),
                          ),
                          if (widget.enableSearch)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: TextField(
                                controller: searchCtrl,
                                decoration: InputDecoration(
                                  hintText: widget.searchHint,
                                  prefixIcon: const Icon(Icons.search, size: 20),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  isDense: true,
                                  suffixIcon: searchCtrl.text.isNotEmpty
                                      ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      searchCtrl.clear();
                                      setState(() => filtered = allItems);
                                    },
                                  )
                                      : null,
                                ),
                                onChanged: (q) {
                                  final query = q.trim().toLowerCase();
                                  setState(() {
                                    filtered = query.isEmpty
                                        ? allItems
                                        : allItems.where((it) {
                                      final child = it.child;
                                      final labelText = child is Text
                                          ? (child.data ?? '')
                                          : child.toString();
                                      return labelText
                                          .toLowerCase()
                                          .contains(query);
                                    }).toList();
                                  });
                                },
                              ),
                            ),
                          const Divider(height: 1),
                          Expanded(
                            child: ListView.builder(
                              controller: scrollController,
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                final isSelected = selectedSet.contains(item.value);

                                if (widget.singleSelect) {
                                  return ListTile(
                                    title: item.child,
                                    trailing: isSelected
                                        ? Icon(
                                      Icons.check_circle,
                                      color: theme.colorScheme.primary,
                                    )
                                        : null,
                                    onTap: () {
                                      final v = item.value;
                                      if (v == null) return;
                                      widget.onChanged([v]);
                                      Navigator.pop(context);
                                    },
                                  );
                                }

                                return CheckboxListTile(
                                  value: isSelected,
                                  title: item.child,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      if (value == true) {
                                        final v = item.value;
                                        if (v != null) selectedSet.add(v);
                                      } else {
                                        selectedSet.remove(item.value);
                                      }
                                    });
                                  },
                                  activeColor: theme.colorScheme.primary,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Calculate display widget
    Widget displayWidget;
    if (widget.selectedValues.isEmpty) {
      displayWidget = Text(
        widget.hint ?? 'Select ${widget.label}',
        style: theme.inputDecorationTheme.hintStyle,
      );
    } else {
      final selectedItems = widget.items
          .where((item) => widget.selectedValues.contains(item.value))
          .toList();

      if (selectedItems.isEmpty) {
        displayWidget = Text('${widget.selectedValues.length} selected',
            style: theme.textTheme.bodyMedium);
      } else {
        if (widget.singleSelect) {
          final e = selectedItems.first;
          String text = e.value.toString();
          if (e.child is Text) {
            text = (e.child as Text).data ?? e.value.toString();
          }
          displayWidget = Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        } else {
          displayWidget = Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            children: selectedItems.map((e) {
              String text = e.value.toString();
              if (e.child is Text) {
                text = (e.child as Text).data ?? e.value.toString();
              }
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  text,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          );
        }
      }
    }

    if (widget.useFormFieldStyle) {
      return Focus(
        focusNode: _focusNode,
        child: InkWell(
          onTap: widget.enabled ? () => _showMultiSelectBottomSheet(context) : null,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            isFocused: _focusNode.hasFocus,
            isEmpty: widget.selectedValues.isEmpty,
            decoration: InputDecoration(
              labelText: widget.isRequired ? '${widget.label} *' : widget.label,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              helperText: widget.helperText,
              helperStyle: widget.helperText != null
                  ? TextStyle(color: theme.colorScheme.error)
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabled: widget.enabled,
              suffixIcon: Icon(
                Icons.arrow_drop_down,
                color: widget.enabled
                    ? (_focusNode.hasFocus
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant)
                    : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
            child: displayWidget,
          ),
        ),
      );
    }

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
          InkWell(
            onTap: widget.enabled ? () => _showMultiSelectBottomSheet(context) : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: widget.enabled
                      ? (_focusNode.hasFocus
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline)
                      : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                  width: _focusNode.hasFocus ? 2.0 : 1.0,
                ),
                borderRadius: BorderRadius.circular(12),
                color: widget.enabled
                    ? theme.inputDecorationTheme.fillColor
                    : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.35,
                ),
              ),
              constraints: const BoxConstraints(minHeight: 56),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: displayWidget,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: widget.enabled
                        ? (_focusNode.hasFocus
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant)
                        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}