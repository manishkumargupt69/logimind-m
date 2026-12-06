import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';

class LazyMockupSearchableDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final Uri endpoint;
  final String optionLabel;
  final String optionValue;
  final String labelField;
  final Map<String, dynamic> payload;
  final ValueChanged<T?> onChanged;
  final ValueChanged<dynamic>? onOptionSelected;
  final Map<String, dynamic>? selectedOptionData;
  final List<dynamic> Function(dynamic response)? responseTransform;
  final bool autoSort;
  final bool isRequired;
  final bool enabled;
  final Widget Function(BuildContext context, dynamic item)? trailingBuilder;
  final Widget Function(BuildContext context, dynamic item, bool isSelected)? itemBuilder;

  const LazyMockupSearchableDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.endpoint,
    required this.optionLabel,
    required this.optionValue,
    required this.labelField,
    this.payload = const {},
    required this.onChanged,
    this.onOptionSelected,
    this.selectedOptionData,
    this.responseTransform,
    this.autoSort = true,
    this.isRequired = false,
    this.enabled = true,
    this.trailingBuilder,
    this.itemBuilder,
  });

  @override
  State<LazyMockupSearchableDropdown<T>> createState() => _LazyMockupSearchableDropdownState<T>();
}

class _LazyMockupSearchableDropdownState<T> extends State<LazyMockupSearchableDropdown<T>> {
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  dynamic _selectedOption;
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  bool _showAbove = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    if (widget.selectedOptionData != null) {
      _selectedOption = widget.selectedOptionData;
    }
    _searchController = TextEditingController(text: _selectedLabel);
  }

  @override
  void didUpdateWidget(covariant LazyMockupSearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentOptionValue = _selectedOption != null
        ? _getValueByPath(_selectedOption, widget.optionValue)
        : null;
    if (widget.selectedOptionData != oldWidget.selectedOptionData ||
        widget.value != oldWidget.value ||
        widget.value != currentOptionValue ||
        widget.selectedOptionData != _selectedOption) {
      if (widget.value == null) {
        _selectedOption = null;
      } else if (widget.selectedOptionData != null) {
        _selectedOption = widget.selectedOptionData;
      } else if (currentOptionValue != widget.value) {
        _selectedOption = null;
      }
      _searchController.text = _selectedLabel;
    }
    if (!widget.enabled && _isOpen) {
      _closeDropdown();
    }
  }

  @override
  void dispose() {
    _closeDropdown();
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  dynamic _getValueByPath(dynamic source, String path) {
    if (source == null || path.isEmpty) return null;
    if (!path.contains('.')) return source[path];
    final parts = path.split('.');
    dynamic current = source;
    for (final key in parts) {
      if (current is Map) {
        current = current[key];
      } else {
        return null;
      }
    }
    return current;
  }

  String get _selectedLabel {
    if (_selectedOption != null) {
      final labelVal = _getValueByPath(_selectedOption, widget.optionLabel);
      if (labelVal != null) return labelVal.toString();
    }
    if (widget.value != null) {
      return widget.value.toString();
    }
    return '';
  }

  void _toggleDropdown() {
    if (!widget.enabled) return;
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    if (!widget.enabled || _isOpen) return;
    _focusNode.requestFocus();

    // Select all text in search controller so user can overwrite it
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );

    final renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final position = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    final screenHeight = MediaQuery.of(context).size.height;
    final spaceBelow = screenHeight - position.dy - size.height;
    _showAbove = spaceBelow < 300;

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
      _searchController.text = _selectedLabel; // Revert text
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
            // Positioned follower directly under/above the input box container
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: _showAbove ? Alignment.topLeft : Alignment.bottomLeft,
              followerAnchor: _showAbove ? Alignment.bottomLeft : Alignment.topLeft,
              offset: Offset(0, _showAbove ? -4 : 4),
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
                    endpoint: widget.endpoint,
                    payload: widget.payload,
                    optionLabel: widget.optionLabel,
                    optionValue: widget.optionValue,
                    labelField: widget.labelField,
                    responseTransform: widget.responseTransform,
                    hint: widget.hint,
                    autoSort: widget.autoSort,
                    selectedValue: widget.value,
                    searchController: _searchController,
                    selectedLabel: _selectedLabel,
                    trailingBuilder: widget.trailingBuilder,
                    itemBuilder: widget.itemBuilder,
                    onSelected: (selectedOption) {
                      if (selectedOption != null) {
                        final labelVal = _getValueByPath(selectedOption, widget.optionLabel);
                        if (labelVal != null) {
                          _searchController.text = labelVal.toString();
                        }
                        setState(() {
                          _selectedOption = selectedOption;
                        });
                        final value = _getValueByPath(selectedOption, widget.optionValue) as T?;
                        widget.onChanged(value);
                        if (widget.onOptionSelected != null) {
                          widget.onOptionSelected!(selectedOption);
                        }
                      }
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
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isFocused = _isOpen;
    final isEnabled = widget.enabled;

    final fillColor = !isEnabled
        ? (isDark ? Colors.white10 : const Color(0xFFF1F5F9))
        : (isFocused ? Colors.grey.shade50 : (isDark ? theme.cardColor : Colors.white));

    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: isEnabled ? _toggleDropdown : null,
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
                        style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                style: TextStyle(
                  color: isEnabled ? colorScheme.primary : theme.disabledColor,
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
                  color: !isEnabled
                      ? (isDark ? Colors.white12 : Colors.grey.shade300)
                      : (isFocused ? theme.primaryColor : Colors.grey.shade300),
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
                      enabled: isEnabled,
                      readOnly: !isEnabled,
                      onTap: () {
                        if (isEnabled && !_isOpen) {
                          _openDropdown();
                        }
                      },
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: !isEnabled
                            ? (isDark ? Colors.white70 : const Color(0xFF334155))
                            : colorScheme.onSurface,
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
                  if (isEnabled && (_selectedOption != null || widget.value != null))
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = null;
                          _searchController.text = '';
                        });
                        widget.onChanged(null);
                        if (widget.onOptionSelected != null) {
                          widget.onOptionSelected!(null);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                  Icon(
                    isFocused ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    color: !isEnabled
                        ? (isDark ? Colors.white24 : Colors.grey.shade400)
                        : theme.hintColor,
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
  final Uri endpoint;
  final Map<String, dynamic> payload;
  final String optionLabel;
  final String optionValue;
  final String labelField;
  final List<dynamic> Function(dynamic response)? responseTransform;
  final String hint;
  final bool autoSort;
  final T? selectedValue;
  final ValueChanged<dynamic> onSelected;
  final TextEditingController searchController;
  final String selectedLabel;
  final Widget Function(BuildContext context, dynamic item)? trailingBuilder;
  final Widget Function(BuildContext context, dynamic item, bool isSelected)? itemBuilder;

  const _DropdownOverlayContent({
    required this.endpoint,
    required this.payload,
    required this.optionLabel,
    required this.optionValue,
    required this.labelField,
    this.responseTransform,
    required this.hint,
    required this.autoSort,
    required this.selectedValue,
    required this.onSelected,
    required this.searchController,
    required this.selectedLabel,
    this.trailingBuilder,
    this.itemBuilder,
  });

  @override
  State<_DropdownOverlayContent<T>> createState() => _DropdownOverlayContentState<T>();
}

class _DropdownOverlayContentState<T> extends State<_DropdownOverlayContent<T>> {
  final ApiService _api = ApiService();
  final _scrollController = ScrollController();

  List<dynamic> _options = [];
  bool _isLoading = false;
  int _page = 1;
  static const int _limit = 20;
  bool _hasMore = true;
  String _searchText = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadData();
    _scrollController.addListener(_onScroll);
    widget.searchController.addListener(_onSearchChanged);
    _onSearchChanged();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.searchController.removeListener(_onSearchChanged);
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50) {
      if (!_isLoading && _hasMore) {
        _loadData(searchTerm: _searchText);
      }
    }
  }

  void _onSearchChanged() {
    if (!mounted) return;
    final query = widget.searchController.text.trim();
    final selectedLabel = widget.selectedLabel;

    if (query == selectedLabel) return;
    if (query == _searchText) return;

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _searchText = query;
      setState(() {
        _isLoading = false;
        _page = 1;
        _options.clear();
        _hasMore = true;
      });
      _loadData(searchTerm: query);
    });
  }

  Map<String, dynamic> _buildContainsFilter(String fieldPath, String searchTerm) {
    if (fieldPath.isEmpty || searchTerm.isEmpty) return {};
    if (!fieldPath.contains('.')) {
      return {fieldPath: {'contains': searchTerm}};
    }
    final keys = fieldPath.split('.');
    final Map<String, dynamic> root = {};
    Map<String, dynamic> cursor = root;
    for (int i = 0; i < keys.length; i++) {
      final key = keys[i];
      if (i == keys.length - 1) {
        cursor[key] = {'contains': searchTerm};
      } else {
        cursor[key] = <String, dynamic>{};
        cursor = cursor[key] as Map<String, dynamic>;
      }
    }
    return root;
  }

  Map<String, dynamic> _deepMerge(Map<String, dynamic> target, Map<String, dynamic> source) {
    final Map<String, dynamic> output = Map<String, dynamic>.from(target);
    source.forEach((key, value) {
      final targetValue = output[key];
      if (value is Map<String, dynamic> && targetValue is Map<String, dynamic>) {
        output[key] = _deepMerge(targetValue, value);
      } else {
        output[key] = value;
      }
    });
    return output;
  }

  Future<void> _loadData({String searchTerm = ''}) async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final searchFilter = searchTerm.isNotEmpty
          ? _buildContainsFilter(widget.labelField, searchTerm)
          : <String, dynamic>{};
      final baseFilters = widget.payload['filters'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(widget.payload['filters'])
          : <String, dynamic>{};
      final mergedFilters = _deepMerge(baseFilters, searchFilter);

      final requestPayload = <String, dynamic>{
        if (widget.autoSort) ...{
          "sortBy": widget.labelField,
          "sortOrder": "asc",
        },
        ...widget.payload,
      };
      requestPayload['page'] = _page;
      requestPayload['limit'] = widget.payload['limit'] ?? _limit;
      if (mergedFilters.isNotEmpty) {
        requestPayload['filters'] = mergedFilters;
      }

      final response = await _api.postJson(widget.endpoint, requestPayload);

      if (response != null && (response['status'] == 'success' || response['success'] == true)) {
        final List<dynamic> data = widget.responseTransform != null
            ? widget.responseTransform!(response)
            : (response['data']?['data'] as List? ?? []);

        final totalRecords = widget.responseTransform != null
            ? data.length
            : (response['data']?['totalRecords'] ?? 0);

        if (mounted) {
          setState(() {
            _options.addAll(data);
            _hasMore = _options.length < totalRecords;
            _page++;
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading lazy dropdown data: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  dynamic _getValueByPath(dynamic source, String path) {
    if (source == null || path.isEmpty) return null;
    if (!path.contains('.')) return source[path];
    final parts = path.split('.');
    dynamic current = source;
    for (final key in parts) {
      if (current is Map) {
        current = current[key];
      } else {
        return null;
      }
    }
    return current;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: _options.isEmpty && _isLoading
              ? const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
              : _options.isEmpty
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
            controller: _scrollController,
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: _options.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _options.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                  ),
                );
              }

              final item = _options[index];
              final label = (_getValueByPath(item, widget.optionLabel) ??
                  _getValueByPath(item, 'branchName') ??
                  _getValueByPath(item, 'nameCode') ??
                  '')
                  .toString();

              final itemVal = _getValueByPath(item, widget.optionValue);
              final isSelected = itemVal != null && itemVal == widget.selectedValue;

              return Material(
                color: isSelected ? colorScheme.primary.withOpacity(0.08) : Colors.transparent,
                child: InkWell(
                  onTap: () => widget.onSelected(item),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: widget.itemBuilder != null
                        ? widget.itemBuilder!(context, item, isSelected)
                        : Row(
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
                              if (widget.trailingBuilder != null) ...[
                                const SizedBox(width: 8),
                                widget.trailingBuilder!(context, item),
                              ],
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