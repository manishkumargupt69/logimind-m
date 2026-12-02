import 'package:flutter/material.dart';

class CnSearchableDropdown<T> extends StatefulWidget {
  final String label;
  final List<T> items;
  final T? value;
  final String? Function(T?)? validator;
  final ValueChanged<T?>? onChanged;
  final double width;
  final Widget? suffixIcon;
  final bool enabled;
  final bool loading;
  final String? helperText;
  final Set<T>? disabledItems;
  final bool addSelectOption;
  final String selectLabel;
  final String Function(T)? itemLabelBuilder;

  const CnSearchableDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.width,
    this.validator,
    this.suffixIcon,
    this.enabled = true,
    this.loading = false,
    this.helperText,
    this.disabledItems,
    this.addSelectOption = true,
    this.selectLabel = 'Select',
    this.itemLabelBuilder,
  });

  @override
  State<CnSearchableDropdown<T>> createState() => _CnSearchableDropdownState<T>();
}

class _CnSearchableDropdownState<T> extends State<CnSearchableDropdown<T>> {
  final _formKey = GlobalKey<FormFieldState<T>>();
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
  void didUpdateWidget(covariant CnSearchableDropdown<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _formKey.currentState?.didChange(widget.value);
      });
    }
  }

  String _getItemLabel(T item) {
    if (widget.itemLabelBuilder != null) {
      return widget.itemLabelBuilder!(item);
    }
    return item.toString();
  }

  void _openSheet(FormFieldState<T> state) {
    FocusScope.of(context).unfocus();
    _focusNode.requestFocus();

    // Deduplicate items
    final uniqueItems = widget.items.toSet().toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _DropdownSearchSheet<T>(
        label: widget.label,
        items: uniqueItems,
        selected: state.value,
        addSelectOption: widget.addSelectOption,
        disabledItems: widget.disabledItems,
        getItemLabel: _getItemLabel,
        onSelect: (item) {
          state.didChange(item);
          widget.onChanged?.call(item);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: widget.width,
      child: FormField<T>(
        key: _formKey,
        initialValue: widget.value,
        validator: widget.validator,
        builder: (state) {
          final hasError = state.hasError;
          final displayValue = state.value;

          return Focus(
            focusNode: _focusNode,
            child: InkWell(
              onTap: (widget.enabled && !widget.loading)
                  ? () => _openSheet(state)
                  : null,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                isFocused: _focusNode.hasFocus,
                isEmpty: displayValue == null,
                decoration: InputDecoration(
                  labelText: widget.label,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  suffixIcon: widget.loading
                      ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                      : (widget.suffixIcon ??
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: _focusNode.hasFocus
                            ? theme.colorScheme.primary
                            : (widget.enabled
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.disabledColor),
                      )),
                  helperText: widget.helperText,
                  errorText: hasError ? state.errorText : null,
                  filled: !widget.enabled,
                  fillColor: !widget.enabled
                      ? theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  )
                      : null,
                ),
                child: Text(
                  displayValue != null
                      ? _getItemLabel(displayValue)
                      : (widget.selectLabel != 'Select' ? widget.selectLabel : 'Select ${widget.label}'),
                  overflow: TextOverflow.ellipsis,
                  style: displayValue == null
                      ? theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)
                      : theme.textTheme.bodyMedium,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DropdownSearchSheet<T> extends StatefulWidget {
  final String label;
  final List<T> items;
  final T? selected;
  final bool addSelectOption;
  final Set<T>? disabledItems;
  final String Function(T) getItemLabel;
  final ValueChanged<T?> onSelect;

  const _DropdownSearchSheet({
    required this.label,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.getItemLabel,
    this.addSelectOption = true,
    this.disabledItems,
  });

  @override
  State<_DropdownSearchSheet<T>> createState() =>
      _DropdownSearchSheetState<T>();
}

class _DropdownSearchSheetState<T> extends State<_DropdownSearchSheet<T>> {
  final _searchCtrl = TextEditingController();
  late List<T> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    final query = q.trim().toLowerCase();
    setState(() {
      _filtered = query.isEmpty
          ? widget.items
          : widget.items
          .where((e) => widget.getItemLabel(e).toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mq = MediaQuery.of(context);
    final keyboardH = mq.viewInsets.bottom;
    final sheetH = (mq.size.height * 0.72 - keyboardH).clamp(
      250.0,
      mq.size.height * 0.9,
    );
    return SizedBox(
      height: sheetH,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchCtrl,
                  builder: (_, v, _) => v.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      _onSearch('');
                    },
                  )
                      : const SizedBox.shrink(),
                ),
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
              itemCount:
              (widget.addSelectOption ? 1 : 0) +
                  (_filtered.isEmpty ? 1 : _filtered.length),
              itemBuilder: (ctx, i) {
                if (widget.addSelectOption && i == 0) {
                  return ListTile(
                    leading: const Icon(Icons.clear),
                    title: Text(
                      'Clear selection',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onTap: () => widget.onSelect(null),
                  );
                }
                final idx = i - (widget.addSelectOption ? 1 : 0);
                if (_filtered.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No results')),
                  );
                }
                final item = _filtered[idx];
                final isDisabled =
                    widget.disabledItems?.contains(item) ?? false;
                final isSelected = widget.selected == item;
                final itemLabel = widget.getItemLabel(item);
                return ListTile(
                  title: Text(
                    itemLabel,
                    overflow: TextOverflow.ellipsis,
                    style: isDisabled
                        ? TextStyle(color: theme.disabledColor)
                        : null,
                  ),
                  selected: isSelected,
                  selectedColor: theme.colorScheme.primary,
                  trailing: isSelected
                      ? Icon(
                    Icons.check,
                    color: theme.colorScheme.primary,
                    size: 20,
                  )
                      : null,
                  enabled: !isDisabled,
                  onTap: isDisabled ? null : () => widget.onSelect(item),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}