import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'common_filter_sheet.dart';
import 'common_sort_sheet.dart';

export 'common_filter_sheet.dart' show FilterColumn, ColumnDataType, ColumnFilterState;
export 'common_sort_sheet.dart' show SortOption;

enum FilterSortTab { filter, sort }

class FilterSortResult {
  final Map<String, dynamic> filters;
  final String sortBy;
  final String sortOrder;

  const FilterSortResult({
    required this.filters,
    required this.sortBy,
    required this.sortOrder,
  });

  bool get hasActiveFilters => filters.isNotEmpty;
  bool get hasCustomSort => sortBy.isNotEmpty && sortBy != 'createdAt';
}

class CommonFilterSortSheet extends StatefulWidget {
  final List<FilterColumn> columns;
  final List<SortOption> sortOptions;
  final Map<String, dynamic>? initialFilters;
  final String initialSortBy;
  final String initialSortOrder;
  final FilterSortTab initialTab;

  /// Optional callbacks for callers preferring callback-driven architecture
  final Function(FilterSortResult result)? onApply;
  final Function(Map<String, dynamic> activeFilters)? onApplyFilters;
  final Function(String sortBy, String sortOrder)? onApplySorting;

  const CommonFilterSortSheet({
    super.key,
    required this.columns,
    required this.sortOptions,
    this.initialFilters,
    this.initialSortBy = 'createdAt',
    this.initialSortOrder = 'desc',
    this.initialTab = FilterSortTab.filter,
    this.onApply,
    this.onApplyFilters,
    this.onApplySorting,
  });

  /// Standalone picker helper method:
  /// Opens the dual-tab sheet independently and returns the chosen [FilterSortResult]
  static Future<FilterSortResult?> show(
    BuildContext context, {
    required List<FilterColumn> columns,
    required List<SortOption> sortOptions,
    Map<String, dynamic>? initialFilters,
    String initialSortBy = 'createdAt',
    String initialSortOrder = 'desc',
    FilterSortTab initialTab = FilterSortTab.filter,
    Function(FilterSortResult result)? onApply,
    Function(Map<String, dynamic> activeFilters)? onApplyFilters,
    Function(String sortBy, String sortOrder)? onApplySorting,
  }) async {
    return await Get.bottomSheet<FilterSortResult>(
      CommonFilterSortSheet(
        columns: columns,
        sortOptions: sortOptions,
        initialFilters: initialFilters,
        initialSortBy: initialSortBy,
        initialSortOrder: initialSortOrder,
        initialTab: initialTab,
        onApply: onApply,
        onApplyFilters: onApplyFilters,
        onApplySorting: onApplySorting,
      ),
      isScrollControlled: true,
    );
  }

  @override
  State<CommonFilterSortSheet> createState() => _CommonFilterSortSheetState();
}

class _CommonFilterSortSheetState extends State<CommonFilterSortSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Filter state
  late List<FilterColumn> _columns;
  late FilterColumn _selectedColumn;
  final Map<String, ColumnFilterState> _filterStates = {};
  final Map<String, TextEditingController> _textControllers1 = {};
  final Map<String, TextEditingController> _textControllers2 = {};

  // Sort state
  late String _sortBy;
  late String _sortOrder;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab == FilterSortTab.sort ? 1 : 0,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });

    // Initialize Sort State
    _sortBy = widget.initialSortBy;
    _sortOrder = widget.initialSortOrder;

    // Initialize Filter State
    _columns = widget.columns;
    for (final col in _columns) {
      _filterStates[col.field] = ColumnFilterState(type: col.type);
    }

    FilterColumn? firstActiveColumn;
    if (widget.initialFilters != null) {
      widget.initialFilters!.forEach((field, val) {
        final state = _filterStates[field];
        if (state != null) {
          _parseInitialFilter(state, val);
          if (state.isActive && firstActiveColumn == null) {
            for (final col in _columns) {
              if (col.field == field) {
                firstActiveColumn = col;
                break;
              }
            }
          }
        }
      });
    }

    _selectedColumn = firstActiveColumn ?? (_columns.isNotEmpty ? _columns.first : widget.columns.first);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in _textControllers1.values) {
      c.dispose();
    }
    for (final c in _textControllers2.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _getController1(String field, String initialValue) {
    return _textControllers1.putIfAbsent(field, () {
      final controller = TextEditingController(text: initialValue);
      controller.addListener(() {
        final state = _filterStates[field];
        if (state != null) {
          state.textVal1 = controller.text;
        }
      });
      return controller;
    });
  }

  TextEditingController _getController2(String field, String initialValue) {
    return _textControllers2.putIfAbsent(field, () {
      final controller = TextEditingController(text: initialValue);
      controller.addListener(() {
        final state = _filterStates[field];
        if (state != null) {
          state.textVal2 = controller.text;
        }
      });
      return controller;
    });
  }

  void _parseInitialFilter(ColumnFilterState state, dynamic val) {
    if (val is Map) {
      if (val.containsKey('mode') && val.containsKey('conditions')) {
        state.isMultiCondition = true;
        state.textOperator = val['mode']?.toString() ?? 'AND';
        final conds = val['conditions'] as List;
        if (conds.isNotEmpty) {
          final c1 = conds[0] as Map;
          if (state.type == ColumnDataType.text) {
            state.textCond1 = c1.keys.first.toString();
            state.textVal1 = c1.values.first.toString();
          } else if (state.type == ColumnDataType.date) {
            final isOr = val['mode']?.toString().toUpperCase() == 'OR';
            final d1 = DateTime.tryParse(c1.values.first.toString());
            DateTime? d2;
            if (conds.length > 1) {
              final c2 = conds[1] as Map;
              d2 = DateTime.tryParse(c2.values.first.toString());
            }

            if (isOr && c1.containsKey('lt') && d1 != null) {
              state.isMultiCondition = false;
              state.dateCond = 'notEqual';
              state.dateVal1 = d1;
            } else if (d1 != null && d2 != null && d1.year == d2.year && d1.month == d2.month && d1.day == d2.day) {
              state.isMultiCondition = false;
              state.dateCond = 'equals';
              state.dateVal1 = d1;
            } else {
              state.dateCond = 'between';
              state.dateVal1 = d1;
              state.dateVal2 = d2;
            }
          }
        }
        if (conds.length > 1 && state.type == ColumnDataType.text) {
          final c2 = conds[1] as Map;
          state.textCond2 = c2.keys.first.toString();
          state.textVal2 = c2.values.first.toString();
        }
      } else if (val.containsKey('in') && val['in'] is List) {
        state.selectedOptions = List<String>.from(val['in']);
      } else {
        final key = val.keys.first.toString();
        final value = val.values.first;
        if (key == 'blank') {
          if (state.type == ColumnDataType.text) {
            state.textCond1 = value == true ? 'blank' : 'notBlank';
          } else if (state.type == ColumnDataType.date) {
            state.dateCond = value == true ? 'blank' : 'notBlank';
          }
        } else if (state.type == ColumnDataType.text) {
          state.textCond1 = key;
          state.textVal1 = value.toString();
        } else if (state.type == ColumnDataType.date) {
          state.dateCond = key == 'lt' ? 'before' : 'after';
          state.dateVal1 = DateTime.tryParse(value.toString());
        }
      }
    }
  }

  void _resetAllFilters() {
    setState(() {
      for (final state in _filterStates.values) {
        state.reset();
      }
      for (final controller in _textControllers1.values) {
        controller.clear();
      }
      for (final controller in _textControllers2.values) {
        controller.clear();
      }
    });
  }

  void _resetSorting() {
    setState(() {
      final hasCreatedAt = widget.sortOptions.any((opt) => opt.value == 'createdAt');
      _sortBy = hasCreatedAt ? 'createdAt' : '';
      _sortOrder = hasCreatedAt ? 'desc' : '';
    });
  }

  int get _activeFilterCount {
    return _filterStates.values.where((s) => s.isActive).length;
  }

  bool get _isSortActive {
    return _sortBy.isNotEmpty && _sortBy != 'createdAt';
  }

  Map<String, dynamic> _buildActiveFiltersPayload() {
    final payload = <String, dynamic>{};
    _filterStates.forEach((field, state) {
      final json = state.toBackendJson();
      if (json != null) {
        payload[field] = json;
      }
    });
    return payload;
  }

  void _apply() {
    FocusScope.of(context).unfocus();
    final activeFilters = _buildActiveFiltersPayload();
    final result = FilterSortResult(
      filters: activeFilters,
      sortBy: _sortBy,
      sortOrder: _sortOrder,
    );

    widget.onApply?.call(result);
    widget.onApplyFilters?.call(activeFilters);
    widget.onApplySorting?.call(_sortBy, _sortOrder);

    Get.back(result: result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final mediaQuery = MediaQuery.of(context);
    final viewInsetsBottom = mediaQuery.viewInsets.bottom;
    final isKeyboardOpen = viewInsetsBottom > 0;
    final screenHeight = mediaQuery.size.height;
    final topSafeArea = mediaQuery.padding.top;

    // GetX already wraps the sheet in Padding(bottom: viewInsets.bottom).
    // Therefore, available vertical height above keyboard is:
    final double maxAvailableHeight = screenHeight - viewInsetsBottom - topSafeArea - 12;
    final double defaultHeight = screenHeight * 0.78;
    final double sheetHeight = isKeyboardOpen
        ? (defaultHeight > maxAvailableHeight ? maxAvailableHeight : defaultHeight)
        : defaultHeight;

    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          // 1. Drag Handle
          Center(
            child: Container(
              width: 48,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // 2. Dual Tab Selector (Filters & Sort)
          Container(
            height: 42,
            margin: const EdgeInsets.only(top: 2, bottom: 10),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? Colors.grey.shade400 : const Color(0xFF64748B),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              dividerColor: Colors.transparent,
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.filter_alt_outlined, size: 17),
                      const SizedBox(width: 6),
                      const Text('Filters'),
                      if (_activeFilterCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _tabController.index == 0
                                ? Colors.white.withValues(alpha: 0.25)
                                : colorScheme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_activeFilterCount',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _tabController.index == 0 ? Colors.white : colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.sort_rounded, size: 17),
                      const SizedBox(width: 6),
                      const Text('Sort'),
                      if (_isSortActive) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: _tabController.index == 1 ? Colors.white : Colors.amber.shade700,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFiltersTab(isDark, colorScheme, theme),
                _buildSortTab(isDark, colorScheme, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: FILTERS VIEW
  // ==========================================
  Widget _buildFiltersTab(bool isDark, ColorScheme colorScheme, ThemeData theme) {
    final currentState = _filterStates[_selectedColumn.field] ?? ColumnFilterState(type: _selectedColumn.type);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: "Filters" + "Reset All"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Filters',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            TextButton(
              onPressed: _resetAllFilters,
              child: const Text('Reset All', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Dynamic Filter Conditions Scroll Area
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Column Selector Dropdown
                Text(
                  'Select Column to Filter',
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<FilterColumn>(
                      value: _selectedColumn,
                      isExpanded: true,
                      dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                      items: _columns.map((col) {
                        final hasActiveFilter = _filterStates[col.field]?.isActive ?? false;
                        return DropdownMenuItem<FilterColumn>(
                          value: col,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(col.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (hasActiveFilter)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text('Active', style: TextStyle(color: colorScheme.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                                )
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedColumn = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDynamicFilterUI(currentState, isDark, colorScheme, theme),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Apply Filters Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _apply,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicFilterUI(ColumnFilterState state, bool isDark, ColorScheme scheme, ThemeData theme) {
    switch (state.type) {
      case ColumnDataType.text:
        return _buildTextFilterUI(state, isDark, scheme);
      case ColumnDataType.date:
        return _buildDateFilterUI(state, isDark, scheme, theme);
      case ColumnDataType.dropdown:
        return _buildDropdownFilterUI(state, isDark, scheme, theme);
    }
  }

  Widget _buildTextFilterUI(ColumnFilterState state, bool isDark, ColorScheme scheme) {
    final textConditions = {
      'contains': 'Contains',
      'notContains': 'Does not contain',
      'equals': 'Equals',
      'notEqual': 'Does not equal',
      'startsWith': 'Begins with',
      'endsWith': 'Ends with',
      'blank': 'Blank',
      'notBlank': 'Not blank',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildConditionDropdown(
          value: state.textCond1,
          items: textConditions,
          isDark: isDark,
          scheme: scheme,
          onChanged: (val) => setState(() => state.textCond1 = val!),
        ),
        const SizedBox(height: 8),

        if (state.textCond1 != 'blank' && state.textCond1 != 'notBlank')
          _buildTextInput(
            hintText: 'Filter...',
            controller: _getController1(_selectedColumn.field, state.textVal1),
            isDark: isDark,
            scheme: scheme,
          ),

        if (!state.isMultiCondition)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Condition', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => setState(() => state.isMultiCondition = true),
            ),
          ),

        if (state.isMultiCondition) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRadioOption('AND', state.textOperator, (val) => setState(() => state.textOperator = val)),
              const SizedBox(width: 24),
              _buildRadioOption('OR', state.textOperator, (val) => setState(() => state.textOperator = val)),
            ],
          ),
          const SizedBox(height: 12),

          _buildConditionDropdown(
            value: state.textCond2,
            items: textConditions,
            isDark: isDark,
            scheme: scheme,
            onChanged: (val) => setState(() => state.textCond2 = val!),
          ),
          const SizedBox(height: 8),

          if (state.textCond2 != 'blank' && state.textCond2 != 'notBlank')
            _buildTextInput(
              hintText: 'Filter...',
              controller: _getController2(_selectedColumn.field, state.textVal2),
              isDark: isDark,
              scheme: scheme,
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.delete_outline, size: 16, color: Colors.redAccent),
              label: const Text('Remove Condition', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              onPressed: () => setState(() => state.isMultiCondition = false),
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildDateFilterUI(ColumnFilterState state, bool isDark, ColorScheme scheme, ThemeData theme) {
    final dateConditions = {
      'equals': 'Equals',
      'notEqual': 'Not equal',
      'before': 'Before',
      'after': 'After',
      'between': 'Between',
      'blank': 'Blank',
      'notBlank': 'Not blank',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildConditionDropdown(
          value: state.dateCond,
          items: dateConditions,
          isDark: isDark,
          scheme: scheme,
          onChanged: (val) => setState(() => state.dateCond = val!),
        ),
        const SizedBox(height: 16),

        if (state.dateCond != 'blank' && state.dateCond != 'notBlank') ...[
          Row(
            children: [
              Expanded(
                child: _buildDatePickerField(
                  context,
                  label: state.dateCond == 'between' ? 'Start Date' : 'Select Date',
                  selectedDate: state.dateVal1,
                  isDark: isDark,
                  scheme: scheme,
                  onDateSelected: (date) => setState(() => state.dateVal1 = date),
                ),
              ),
              if (state.dateCond == 'between') ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDatePickerField(
                    context,
                    label: 'End Date',
                    selectedDate: state.dateVal2,
                    isDark: isDark,
                    scheme: scheme,
                    onDateSelected: (date) => setState(() => state.dateVal2 = date),
                  ),
                ),
              ]
            ],
          ),
        ]
      ],
    );
  }

  Widget _buildDropdownFilterUI(ColumnFilterState state, bool isDark, ColorScheme scheme, ThemeData theme) {
    final List<String> options = _selectedColumn.options ?? [];
    if (options.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('No options available to filter.', style: TextStyle(fontStyle: FontStyle.italic)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Options',
          style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final isSelected = state.selectedOptions.contains(opt);
            return ChoiceChip(
              label: Text(opt),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    state.selectedOptions.add(opt);
                  } else {
                    state.selectedOptions.remove(opt);
                  }
                });
              },
              selectedColor: scheme.primary.withValues(alpha: 0.15),
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? scheme.primary : scheme.onSurface,
              ),
              side: BorderSide(
                color: isSelected ? scheme.primary : scheme.outline.withValues(alpha: 0.3),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: SORT VIEW
  // ==========================================
  Widget _buildSortTab(bool isDark, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: "Sort Options" + "Reset"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sort Options',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            TextButton(
              onPressed: _resetSorting,
              child: const Text('Reset', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                const SizedBox(height: 24),

                // Sort Direction Buttons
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Apply Sorting Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _apply,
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
    );
  }

  // ==========================================
  // SHARED REUSABLE BUILDERS
  // ==========================================
  Widget _buildConditionDropdown({
    required String value,
    required Map<String, String> items,
    required bool isDark,
    required ColorScheme scheme,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.15)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          items: items.entries.map((e) {
            return DropdownMenuItem<String>(
              value: e.key,
              child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTextInput({
    required String hintText,
    required TextEditingController controller,
    required bool isDark,
    required ColorScheme scheme,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search, size: 20),
        hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 13),
        filled: true,
        fillColor: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String label, String groupValue, ValueChanged<String> onChanged) {
    final isSelected = groupValue == label;
    return InkWell(
      onTap: () => onChanged(label),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radio<String>(
            value: label,
            groupValue: groupValue,
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
          ),
          Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildDatePickerField(
    BuildContext context, {
    required String label,
    required DateTime? selectedDate,
    required bool isDark,
    required ColorScheme scheme,
    required ValueChanged<DateTime?> onDateSelected,
  }) {
    final displayStr = selectedDate != null
        ? DateFormat('dd-MMM-yyyy').format(selectedDate)
        : 'Select Date';

    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (date != null) {
          onDateSelected(date);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: scheme.onSurface.withValues(alpha: 0.5)),
                ),
                const SizedBox(height: 4),
                Text(
                  displayStr,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            Icon(Icons.calendar_today_rounded, size: 16, color: scheme.onSurface.withValues(alpha: 0.5)),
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
