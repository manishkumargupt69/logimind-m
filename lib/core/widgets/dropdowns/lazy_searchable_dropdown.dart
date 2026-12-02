import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';

class LazySearchableDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final Uri endpoint;
  final Map<String, dynamic> payload;
  final String optionLabel;
  final String optionValue;
  final String labelField;
  final Map<String, dynamic>? selectedOptionData;
  final ValueChanged<T?> onChanged;
  final ValueChanged<dynamic>? onOptionSelected;
  final List<dynamic> Function(dynamic response)? responseTransform;

  const LazySearchableDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.endpoint,
    this.payload = const {},
    this.optionLabel = 'label',
    this.optionValue = 'value',
    this.labelField = 'nameCode',
    this.selectedOptionData,
    required this.onChanged,
    this.onOptionSelected,
    this.responseTransform,
  });

  @override
  State<LazySearchableDropdown<T>> createState() => _LazySearchableDropdownState<T>();
}

class _LazySearchableDropdownState<T> extends State<LazySearchableDropdown<T>> {
  final FocusNode _focusNode = FocusNode();
  dynamic _selectedOption;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
    if (widget.value != null && widget.selectedOptionData != null) {
      _selectedOption = widget.selectedOptionData;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LazySearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selection if the payload filter configuration changes
    if (jsonEncode(widget.payload) != jsonEncode(oldWidget.payload)) {
      _selectedOption = null;
    }
    if (widget.value != oldWidget.value) {
      if (widget.value == null) {
        _selectedOption = null;
      } else if (widget.selectedOptionData != null) {
        _selectedOption = widget.selectedOptionData;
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

  String get _selectedLabel {
    if (widget.value == null) return '';
    if (_selectedOption != null) {
      return _getValueByPath(_selectedOption, widget.optionLabel)?.toString() ?? '';
    }
    if (widget.selectedOptionData != null) {
      return _getValueByPath(widget.selectedOptionData, widget.optionLabel)?.toString() ?? '';
    }
    return '';
  }

  Future<void> _openDropdown(BuildContext context) async {
    FocusScope.of(context).unfocus();
    _focusNode.requestFocus();

    final selectedOption = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LazySearchSheet<T>(
        endpoint: widget.endpoint,
        payload: widget.payload,
        optionLabel: widget.optionLabel,
        optionValue: widget.optionValue,
        labelField: widget.labelField,
        responseTransform: widget.responseTransform,
        hint: widget.hint,
      ),
    );

    if (selectedOption != null) {
      setState(() {
        _selectedOption = selectedOption;
      });
      final value = _getValueByPath(selectedOption, widget.optionValue) as T?;
      widget.onChanged(value);
      if (widget.onOptionSelected != null) {
        widget.onOptionSelected!(selectedOption);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedLabel = _selectedLabel;

    return Focus(
      focusNode: _focusNode,
      child: InkWell(
        onTap: () => _openDropdown(context),
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          isFocused: _focusNode.hasFocus,
          isEmpty: false, // Prevents label overlapping with hint text
          decoration: InputDecoration(
            labelText: widget.label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _focusNode.hasFocus ? scheme.primary : theme.dividerColor,
                width: _focusNode.hasFocus ? 1.4 : 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _focusNode.hasFocus ? scheme.primary : theme.dividerColor,
                width: _focusNode.hasFocus ? 1.4 : 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: scheme.primary, width: 1.4),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            suffixIcon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: _focusNode.hasFocus ? scheme.primary : null,
            ),
          ),
          child: Text(
            selectedLabel.isEmpty ? widget.hint : selectedLabel,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: selectedLabel.isEmpty ? scheme.onSurfaceVariant : scheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _LazySearchSheet<T> extends StatefulWidget {
  final Uri endpoint;
  final Map<String, dynamic> payload;
  final String optionLabel;
  final String optionValue;
  final String labelField;
  final List<dynamic> Function(dynamic response)? responseTransform;
  final String hint;

  const _LazySearchSheet({
    required this.endpoint,
    required this.payload,
    required this.optionLabel,
    required this.optionValue,
    required this.labelField,
    this.responseTransform,
    required this.hint,
  });

  @override
  State<_LazySearchSheet<T>> createState() => _LazySearchSheetState<T>();
}

class _LazySearchSheetState<T> extends State<_LazySearchSheet<T>> {
  final ApiService _api = ApiService();
  final _ctrl = TextEditingController();
  final _scrollController = ScrollController();

  List<dynamic> _options = [];
  bool _isLoading = false;
  int _page = 1;
  final int _limit = 10;
  bool _hasMore = true;
  String _searchText = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadData();
    _scrollController.addListener(_onScroll);
    _ctrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollController.dispose();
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
    final query = _ctrl.text.trim();
    if (query == _searchText) return;

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _searchText = query;
      _resetAndLoad(query);
    });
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

  void _resetAndLoad(String query) {
    setState(() {
      _isLoading = false;
      _page = 1;
      _options.clear();
      _hasMore = true;
    });
    _loadData(searchTerm: query);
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

      // 1. Create request payload with default sorting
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

      // 2. Default "select" logic (matching the Angular component):
      // If neither "select" nor "include" is specified, only fetch required label and value keys
      final baseSelect = widget.payload['select'];
      final baseInclude = widget.payload['include'];
      if (baseSelect == null && baseInclude == null) {
        requestPayload['select'] = <String, bool>{
          widget.optionLabel: true,
          widget.optionValue: true,
        };
      }

      // ─── DEBUG PRINT STATEMENTS ───
      debugPrint("====================================");
      debugPrint("LAZY SEARCH DROPDOWN API CALL");
      debugPrint("Type: ${searchTerm.isNotEmpty ? 'Searching for "$searchTerm"' : _page == 1 ? 'Initial Load' : 'Scrolling Load'}");
      debugPrint("Endpoint: ${widget.endpoint}");
      debugPrint("Payload: ${jsonEncode(requestPayload)}");
      debugPrint("====================================");

      final response = await _api.postJson(widget.endpoint, requestPayload);

      if (response != null && response['status'] == 'success') {
        final List<dynamic> data = widget.responseTransform != null
            ? widget.responseTransform!(response)
            : (response['data']?['data'] as List? ?? []);

        final totalRecords = widget.responseTransform != null
            ? data.length
            : (response['data']?['totalRecords'] ?? 0);

        debugPrint("SUCCESS: Loaded ${data.length} records. Total on server: $totalRecords");

        setState(() {
          _options.addAll(data);
          _hasMore = widget.responseTransform != null ? false : _options.length < totalRecords;
          _page++;
        });
      } else {
        debugPrint("API FAILED: Response was null or status was not success");
        setState(() => _hasMore = false);
      }
    } catch (e) {
      debugPrint("API ERROR EXCEPTION: $e");
      setState(() => _hasMore = false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mq = MediaQuery.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.90,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _ctrl,
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  isDense: true,
                  suffixIcon: _ctrl.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () => _ctrl.clear(),
                  )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.only(bottom: mq.viewInsets.bottom + 16),
                itemCount: _options.length + (_isLoading ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == _options.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  }
                  final option = _options[i];
                  final label = _getValueByPath(option, widget.optionLabel)?.toString() ?? '';
                  return ListTile(
                    title: Text(label),
                    onTap: () => Navigator.of(context).pop(option),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}