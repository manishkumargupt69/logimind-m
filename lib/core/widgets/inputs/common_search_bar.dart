import 'dart:async';
import 'package:flutter/material.dart';

class CommonSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onSearch;
  final VoidCallback? onClear;
  final String initialValue;
  final FocusNode? focusNode;
  final double? borderRadius;
  final Color? borderColor;
  final double? borderWidth;
  final Color? prefixIconColor;
  final double? prefixIconSize;
  final TextStyle? hintStyle;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? contentPadding;
  final Color? fillColor;
  final List<BoxShadow>? boxShadow;

  const CommonSearchBar({
    super.key,
    required this.hintText,
    required this.onSearch,
    this.onClear,
    this.initialValue = '',
    this.focusNode,
    this.borderRadius,
    this.borderColor,
    this.borderWidth,
    this.prefixIconColor,
    this.prefixIconSize,
    this.hintStyle,
    this.textStyle,
    this.contentPadding,
    this.fillColor,
    this.boxShadow,
  });

  @override
  State<CommonSearchBar> createState() => _CommonSearchBarState();
}

class _CommonSearchBarState extends State<CommonSearchBar> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant CommonSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue && _controller.text != widget.initialValue) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      widget.onSearch(value.trim());
    });
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onSearch('');
    widget.onClear?.call();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.fillColor ?? Colors.white,
        borderRadius: BorderRadius.circular(widget.borderRadius ?? 10),
        boxShadow: widget.boxShadow ?? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: widget.borderColor ?? Colors.grey.shade200,
          width: widget.borderWidth ?? 0.8,
        ),
      ),
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        onChanged: _onChanged,
        style: widget.textStyle ?? const TextStyle(fontSize: 13, color: Colors.black87),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: widget.hintStyle ?? TextStyle(color: Colors.grey.shade400, fontSize: 13),

          // Compact prefix icon alignment
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(
              Icons.search,
              size: widget.prefixIconSize ?? 16,
              color: widget.prefixIconColor ?? Colors.grey.shade400,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),

          // Compact clear button alignment
          suffixIcon: _controller.text.isNotEmpty
              ? InkWell(
            onTap: _clear,
            borderRadius: BorderRadius.circular(99),
            child: Padding(
              padding: const EdgeInsets.only(left: 8, right: 12),
              child: Icon(
                Icons.clear,
                size: widget.prefixIconSize != null ? (widget.prefixIconSize! * 0.85) : 14,
                color: widget.prefixIconColor ?? Colors.grey.shade400,
              ),
            ),
          )
              : null,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),

          border: InputBorder.none,
          isDense: true,
          contentPadding: widget.contentPadding ?? const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }
}