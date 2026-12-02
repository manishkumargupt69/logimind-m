import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';

enum ColumnDataType { text, date, dropdown }

class FilterColumn {
  final String label;
  final String field;
  final ColumnDataType type;
  final List<String>? options; // Only needed if type is ColumnDataType.dropdown

  const FilterColumn({
    required this.label,
    required this.field,
    required this.type,
    this.options,
  });
}

class ColumnFilterState {
  final ColumnDataType type;

  // Text Condition fields
  String textCond1 = 'contains';
  String textVal1 = '';
  bool isMultiCondition = false;
  String textOperator = 'AND';
  String textCond2 = 'contains';
  String textVal2 = '';

  // Date Condition fields
  String dateCond = 'equals';
  DateTime? dateVal1;
  DateTime? dateVal2;

  // Dropdown/Multi-select fields
  List<String> selectedOptions = [];

  ColumnFilterState({required this.type});

  bool get isActive {
    switch (type) {
      case ColumnDataType.text:
        if (textCond1 == 'blank' || textCond1 == 'notBlank') return true;
        if (textVal1.trim().isNotEmpty) return true;
        return false;
      case ColumnDataType.date:
        if (dateCond == 'blank' || dateCond == 'notBlank') return true;
        if (dateCond == 'between') return dateVal1 != null && dateVal2 != null;
        return dateVal1 != null;
      case ColumnDataType.dropdown:
        return selectedOptions.isNotEmpty;
    }
  }

  void reset() {
    textCond1 = 'contains';
    textVal1 = '';
    isMultiCondition = false;
    textOperator = 'AND';
    textCond2 = 'contains';
    textVal2 = '';

    dateCond = 'equals';
    dateVal1 = null;
    dateVal2 = null;

    selectedOptions.clear();
  }

  // Translates the visual configuration into the exact backend payload format
  Map<String, dynamic>? toBackendJson() {
    if (!isActive) return null;

    switch (type) {
      case ColumnDataType.text:
        if (isMultiCondition) {
          final List<Map<String, dynamic>> conds = [];

          // Condition 1
          if (textCond1 == 'blank') {
            conds.add({'blank': true});
          } else if (textCond1 == 'notBlank') {
            conds.add({'blank': false});
          } else if (textVal1.trim().isNotEmpty) {
            conds.add({textCond1: textVal1.trim()});
          }

          // Condition 2
          if (textCond2 == 'blank') {
            conds.add({'blank': true});
          } else if (textCond2 == 'notBlank') {
            conds.add({'blank': false});
          } else if (textVal2.trim().isNotEmpty) {
            conds.add({textCond2: textVal2.trim()});
          }

          if (conds.isEmpty) return null;
          return {
            'mode': textOperator,
            'conditions': conds,
          };
        } else {
          if (textCond1 == 'blank') return {'blank': true};
          if (textCond1 == 'notBlank') return {'blank': false};
          if (textVal1.trim().isEmpty) return null;
          return {textCond1: textVal1.trim()};
        }

      case ColumnDataType.date:
        if (dateCond == 'blank') return {'blank': true};
        if (dateCond == 'notBlank') return {'blank': false};
        if (dateVal1 == null) return null;

        final dateIso = DateFormat('yyyy-MM-dd').format(dateVal1!);

        if (dateCond == 'equals') {
          return {
            'mode': 'AND',
            'conditions': [
              {'gte': '${dateIso}T00:00:00.000Z'},
              {'lte': '${dateIso}T23:59:59.999Z'},
            ],
          };
        }
        if (dateCond == 'notEqual') {
          return {
            'mode': 'OR',
            'conditions': [
              {'lt': '${dateIso}T00:00:00.000Z'},
              {'gt': '${dateIso}T23:59:59.999Z'},
            ],
          };
        }
        if (dateCond == 'before') {
          return {'lt': '${dateIso}T00:00:00.000Z'};
        }
        if (dateCond == 'after') {
          return {'gt': '${dateIso}T23:59:59.999Z'};
        }
        if (dateCond == 'between') {
          if (dateVal2 == null) return null;
          final dateIso2 = DateFormat('yyyy-MM-dd').format(dateVal2!);
          return {
            'mode': 'AND',
            'conditions': [
              {'gte': '${dateIso}T00:00:00.000Z'},
              {'lte': '${dateIso2}T23:59:59.999Z'},
            ],
          };
        }
        return null;

      case ColumnDataType.dropdown:
        return {'in': selectedOptions};
    }
  }
}

class CommonFilterSheet extends StatefulWidget {
  final List<FilterColumn> columns;
  final Map<String, dynamic>? initialFilters;
  final Function(Map<String, dynamic> activeFilters) onApply;

  const CommonFilterSheet({
    super.key,
    required this.columns,
    this.initialFilters,
    required this.onApply,
  });

  @override
  State<CommonFilterSheet> createState() => _CommonFilterSheetState();
}

class _CommonFilterSheetState extends State<CommonFilterSheet> {
  late List<FilterColumn> _columns;
  late FilterColumn _selectedColumn;
  final Map<String, ColumnFilterState> _filterStates = {};

  // Controllers for text input fields to allow programmatic clearing/resets
  final Map<String, TextEditingController> _textControllers1 = {};
  final Map<String, TextEditingController> _textControllers2 = {};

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

  @override
  void dispose() {
    for (final controller in _textControllers1.values) {
      controller.dispose();
    }
    for (final controller in _textControllers2.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _columns = widget.columns;
    _columns = widget.columns;

    // Initialize state for each column
    for (var col in _columns) {
      _filterStates[col.field] = ColumnFilterState(type: col.type);
    }

    FilterColumn? firstActiveColumn;

    // Load initial values if passed from controller
    if (widget.initialFilters != null) {
      widget.initialFilters!.forEach((field, val) {
        final state = _filterStates[field];
        if (state != null) {
          _parseInitialFilter(state, val);
          if (state.isActive && firstActiveColumn == null) {
            // Find the column definition matching this field
            for (var col in _columns) {
              if (col.field == field) {
                firstActiveColumn = col;
                break;
              }
            }
          }
        }
      });
    }

    // Automatically select the active column being filtered, or fallback to the first
    _selectedColumn = firstActiveColumn ?? _columns.first;
  }

  void _parseInitialFilter(ColumnFilterState state, dynamic val) {
    if (val is Map) {
      if (val.containsKey('mode') && val.containsKey('conditions')) {
        // Multi-condition (AND/OR)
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

            // Restore daily range filters back to single date equals/notEqual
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
      } else {
        // Single condition
        final key = val.keys.first.toString();
        final value = val.values.first;
        if (state.type == ColumnDataType.text) {
          state.textCond1 = key;
          state.textVal1 = (key == 'blank' || key == 'notBlank') ? '' : value.toString();
        } else if (state.type == ColumnDataType.date) {
          if (key == 'blank') {
            state.dateCond = 'blank';
          } else if (key == 'notBlank') {
            state.dateCond = 'notBlank';
          } else {
            state.dateCond = key == 'lessThan' ? 'before' : (key == 'greaterThan' ? 'after' : key);
            state.dateVal1 = DateTime.tryParse(value.toString());
          }
        } else if (state.type == ColumnDataType.dropdown) {
          if (value is List) {
            state.selectedOptions = List<String>.from(value.map((e) => e.toString()));
          }
        }
      }
    }
  }

  void _resetAll() {
    setState(() {
      for (final controller in _textControllers1.values) {
        controller.clear();
      }
      for (final controller in _textControllers2.values) {
        controller.clear();
      }
      for (var state in _filterStates.values) {
        state.reset();
      }
    });
  }

  void _apply() {
    final Map<String, dynamic> outputPayload = {};
    _filterStates.forEach((field, state) {
      final json = state.toBackendJson();
      if (json != null) {
        outputPayload[field] = json;
      }
    });
    widget.onApply(outputPayload);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final currentState = _filterStates[_selectedColumn.field]!;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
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
                'Filters',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              TextButton(
                onPressed: _resetAll,
                child: const Text('Reset All', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. Column Selector Dropdown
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
          const SizedBox(height: 20),

          // 2. Dynamic Input Fields based on Column Data Type
          Flexible(
            child: SingleChildScrollView(
              child: _buildDynamicFilterUI(currentState, isDark, colorScheme, theme),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Apply Button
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
      ),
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

  // --- TEXT FILTER UI (AG-Grid Style with AND/OR support) ---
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
        // Condition 1 Dropdown
        _buildConditionDropdown(
          value: state.textCond1,
          items: textConditions,
          isDark: isDark,
          scheme: scheme,
          onChanged: (val) => setState(() => state.textCond1 = val!),
        ),
        const SizedBox(height: 8),

        // Condition 1 Input
        if (state.textCond1 != 'blank' && state.textCond1 != 'notBlank')
          _buildTextInput(
            hintText: 'Filter...',
            controller: _getController1(_selectedColumn.field, state.textVal1),
            isDark: isDark,
            scheme: scheme,
          ),

        // Add Multi-Condition Toggle (if not checked yet)
        if (!state.isMultiCondition)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Condition', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => setState(() => state.isMultiCondition = true),
            ),
          ),

        // Multi-condition details
        if (state.isMultiCondition) ...[
          const SizedBox(height: 12),
          // AND / OR Operator Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRadioOption('AND', state.textOperator, (val) => setState(() => state.textOperator = val)),
              const SizedBox(width: 24),
              _buildRadioOption('OR', state.textOperator, (val) => setState(() => state.textOperator = val)),
            ],
          ),
          const SizedBox(height: 12),

          // Condition 2 Dropdown
          _buildConditionDropdown(
            value: state.textCond2,
            items: textConditions,
            isDark: isDark,
            scheme: scheme,
            onChanged: (val) => setState(() => state.textCond2 = val!),
          ),
          const SizedBox(height: 8),

          // Condition 2 Input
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

  // --- DATE FILTER UI ---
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

  // --- DROPDOWN/CHIPS FILTER UI ---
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

  // --- REUSABLE UI BUILDERS ---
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