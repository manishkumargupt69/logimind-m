import 'dart:async';
import 'package:flutter/material.dart';
import 'package:transportation/core/services/api/api_service.dart';

class LazyMockupMultiSearchableDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final List<T> values;
  final Uri endpoint;
  final String optionLabel;
  final String optionValue;
  final String labelField;
  final Map<String, dynamic> payload;
  final ValueChanged<List<T>> onChanged;
  final ValueChanged<List<dynamic>>? onOptionSelected;
  final List<dynamic>? selectedOptionsData;
  final List<dynamic> Function(dynamic response)? responseTransform;
  final bool isRequired;
  final bool showSelectAll;

  const LazyMockupMultiSearchableDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.values,
    required this.endpoint,
    required this.optionLabel,
    required this.optionValue,
    required this.labelField,
    this.payload = const {},
    required this.onChanged,
    this.onOptionSelected,
    this.selectedOptionsData,
    this.responseTransform,
    this.isRequired = false,
    this.showSelectAll = true,
  });

  @override
  State<LazyMockupMultiSearchableDropdown<T>> createState() => _LazyMockupMultiSearchableDropdownState<T>();
}

class _LazyMockupMultiSearchableDropdownState<T> extends State<LazyMockupMultiSearchableDropdown<T>> {
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  List<dynamic> _selectedOptions = [];
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    if (widget.selectedOptionsData != null) {
      _selectedOptions = List<dynamic>.from(widget.selectedOptionsData!);
    }
    _searchController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant LazyMockupMultiSearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedOptionsData != oldWidget.selectedOptionsData) {
      if (widget.selectedOptionsData != null) {
        _selectedOptions = List<dynamic>.from(widget.selectedOptionsData!);
      } else {
        _selectedOptions = [];
      }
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
    if (_selectedOptions.isNotEmpty) {
      return _selectedOptions.map((opt) {
        final labelVal = _getValueByPath(opt, widget.optionLabel);
        return labelVal?.toString() ?? '';
      }).where((s) => s.isNotEmpty).join(', ');
    }
    if (widget.values.isNotEmpty) {
      return widget.values.map((v) => v.toString()).join(', ');
    }
    return '';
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
      _searchController.clear(); // Clear search query when closing
    });
  }

  void _removeOption(dynamic option) {
    final val = _getValueByPath(option, widget.optionValue);
    setState(() {
      _selectedOptions.removeWhere((x) => _getValueByPath(x, widget.optionValue) == val);
    });
    final values = _selectedOptions
        .map((opt) => _getValueByPath(opt, widget.optionValue) as T)
        .toList();
    widget.onChanged(values);
    if (widget.onOptionSelected != null) {
      widget.onOptionSelected!(_selectedOptions);
    }
    _searchController.clear();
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
                  child: _DropdownMultiOverlayContent<T>(
                    endpoint: widget.endpoint,
                    payload: widget.payload,
                    optionLabel: widget.optionLabel,
                    optionValue: widget.optionValue,
                    labelField: widget.labelField,
                    responseTransform: widget.responseTransform,
                    showSelectAll: widget.showSelectAll,
                    hint: widget.hint,
                    initialSelected: _selectedOptions,
                    onSelectionChanged: (selectedOptions) {
                      setState(() {
                        _selectedOptions = selectedOptions;
                      });
                      final values = selectedOptions
                          .map((opt) => _getValueByPath(opt, widget.optionValue) as T)
                          .toList();
                      widget.onChanged(values);
                      if (widget.onOptionSelected != null) {
                        widget.onOptionSelected!(selectedOptions);
                      }
                    },
                    searchController: _searchController,
                    selectedLabel: _selectedLabel,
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
          color: Colors.transparent, // Capture taps on background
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
                            final label = (_getValueByPath(opt, widget.optionLabel) ?? '').toString();
                            return Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9), // Light slate grey background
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

class _DropdownMultiOverlayContent<T> extends StatefulWidget {
  final Uri endpoint;
  final Map<String, dynamic> payload;
  final String optionLabel;
  final String optionValue;
  final String labelField;
  final List<dynamic> Function(dynamic response)? responseTransform;
  final String hint;
  final List<dynamic> initialSelected;
  final ValueChanged<List<dynamic>> onSelectionChanged;
  final TextEditingController searchController;
  final String selectedLabel;

  final bool showSelectAll;

  const _DropdownMultiOverlayContent({
    required this.endpoint,
    required this.payload,
    required this.optionLabel,
    required this.optionValue,
    required this.labelField,
    this.responseTransform,
    this.showSelectAll = true,
    required this.hint,
    required this.initialSelected,
    required this.onSelectionChanged,
    required this.searchController,
    required this.selectedLabel,
  });

  @override
  State<_DropdownMultiOverlayContent<T>> createState() => _DropdownMultiOverlayContentState<T>();
}

class _DropdownMultiOverlayContentState<T> extends State<_DropdownMultiOverlayContent<T>> {
  final ApiService _api = ApiService();
  final _scrollController = ScrollController();

  List<dynamic> _options = [];
  List<dynamic> _tempSelected = [];
  bool _isLoading = false;
  int _page = 1;
  static const int _limit = 20;
  bool _hasMore = true;
  String _searchText = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _tempSelected = List<dynamic>.from(widget.initialSelected);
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
        "sortBy": widget.labelField,
        "sortOrder": "asc",
        ...widget.payload,
      };
      requestPayload['page'] = _page;
      requestPayload['limit'] = _limit;
      if (mergedFilters.isNotEmpty) {
        requestPayload['filters'] = mergedFilters;
      }

      final response = await _api.postJson(widget.endpoint, requestPayload);

      if (response != null && response['status'] == 'success') {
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

  bool _isSelected(dynamic item) {
    final val = _getValueByPath(item, widget.optionValue);
    return _tempSelected.any((x) => _getValueByPath(x, widget.optionValue) == val);
  }

  void _toggleSelection(dynamic item) {
    final val = _getValueByPath(item, widget.optionValue);
    final index = _tempSelected.indexWhere((x) => _getValueByPath(x, widget.optionValue) == val);
    setState(() {
      if (index >= 0) {
        _tempSelected.removeAt(index);
      } else {
        _tempSelected.add(item);
      }
    });
    widget.onSelectionChanged(_tempSelected);
  }

  void _toggleSelectAll(bool isAllSelected) {
    setState(() {
      if (isAllSelected) {
        final optionValues = _options
            .map((item) => _getValueByPath(item, widget.optionValue))
            .toSet();
        _tempSelected.removeWhere((item) =>
            optionValues.contains(_getValueByPath(item, widget.optionValue)));
      } else {
        for (final item in _options) {
          final val = _getValueByPath(item, widget.optionValue);
          if (!_tempSelected.any((x) => _getValueByPath(x, widget.optionValue) == val)) {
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

    final isAllSelected = _options.isNotEmpty &&
        _options.every((item) => _isSelected(item));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showSelectAll && _options.isNotEmpty) ...[
          Material(
            color: isAllSelected ? colorScheme.primary.withOpacity(0.08) : Colors.transparent,
            child: InkWell(
              onTap: () => _toggleSelectAll(isAllSelected),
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
                        onChanged: (val) => _toggleSelectAll(isAllSelected),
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