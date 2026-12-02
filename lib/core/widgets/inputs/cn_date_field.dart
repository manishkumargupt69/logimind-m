import 'package:flutter/material.dart';

class CnDateField extends StatefulWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  final double width;
  final String Function(DateTime)? dateFormatter;
  final String? Function(DateTime?)? validator; // Added validator callback

  const CnDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onTap,
    required this.width,
    this.dateFormatter,
    this.validator, // Added validator to constructor
  });

  @override
  State<CnDateField> createState() => _CnDateFieldState();
}

class _CnDateFieldState extends State<CnDateField> {
  final _formKey = GlobalKey<FormFieldState<DateTime>>(); // Key to manage form field state
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Rebuild the widget when focus shifts to update the border color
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
  void didUpdateWidget(covariant CnDateField old) {
    super.didUpdateWidget(old);
    // Update internal FormField state if the parent value changes programmatically
    if (old.date != widget.date) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _formKey.currentState?.didChange(widget.date);
      });
    }
  }

  String _fmt(DateTime d) {
    if (widget.dateFormatter != null) {
      return widget.dateFormatter!(d);
    }

    // Default format: DD-MMM-YYYY (e.g., 25-Jun-2026)
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final dd = d.day.toString().padLeft(2, '0');
    final mm = months[d.month - 1];
    final yy = d.year.toString();
    return '$dd-$mm-$yy';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: widget.width,
      child: FormField<DateTime>(
        key: _formKey,
        initialValue: widget.date,
        validator: widget.validator,
        builder: (state) {
          final displayValue = state.value;
          final text = displayValue == null ? '' : _fmt(displayValue);
          final hasError = state.hasError;

          return Focus(
            focusNode: _focusNode,
            child: InkWell(
              onTap: () {
                FocusScope.of(context).unfocus();
                _focusNode.requestFocus();
                widget.onTap();
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                isFocused: _focusNode.hasFocus,
                isEmpty: displayValue == null,
                decoration: InputDecoration(
                  labelText: widget.label,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  errorText: hasError ? state.errorText : null, // Display validation error
                  suffixIcon: Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: _focusNode.hasFocus
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                child: Text(
                  text.isEmpty ? 'Select Date' : text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: displayValue == null ? theme.hintColor : null,
                    fontWeight: displayValue != null ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}