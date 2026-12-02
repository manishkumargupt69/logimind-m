import 'dart:async';
import 'package:flutter/material.dart';

class ToggleSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onSearch;
  final VoidCallback? onClear;
  final String initialValue;
  final bool isVisible;
  final bool autofocus;
  final EdgeInsetsGeometry? padding;
  final Color? fillColor;
  final Color? outerBackgroundColor;
  final Duration debounceDuration;

  const ToggleSearchBar({
    super.key,
    required this.hintText,
    required this.onSearch,
    this.onClear,
    this.initialValue = '',
    this.isVisible = true,
    this.autofocus = false,
    this.padding,
    this.fillColor,
    this.outerBackgroundColor,
    this.debounceDuration = const Duration(milliseconds: 300),
  });

  @override
  State<ToggleSearchBar> createState() => _ToggleSearchBarState();
}

class _ToggleSearchBarState extends State<ToggleSearchBar> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant ToggleSearchBar oldWidget) {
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
    if (widget.debounceDuration == Duration.zero) {
      widget.onSearch(value.trim());
    } else {
      _debounce = Timer(widget.debounceDuration, () {
        widget.onSearch(value.trim());
      });
    }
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
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: widget.isVisible ? _buildSearchField(context) : const SizedBox.shrink(),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveFillColor = widget.fillColor ?? (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final effectiveOuterBg = widget.outerBackgroundColor ?? theme.cardColor;

    return Container(
      padding: widget.padding ?? const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: effectiveOuterBg,
      child: TextField(
        controller: _controller,
        autofocus: widget.autofocus,
        onChanged: _onChanged,
        style: TextStyle(
          fontSize: 13,
          color: isDark ? Colors.white : const Color(0xFF1E293B),
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF64748B)),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: _clear,
                )
              : null,
          filled: true,
          fillColor: effectiveFillColor,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class CommonSearchButton extends StatelessWidget {
  final bool isSearchVisible;
  final VoidCallback onToggle;
  final Color color;
  final String? tooltip;

  const CommonSearchButton({
    super.key,
    required this.isSearchVisible,
    required this.onToggle,
    this.color = Colors.white,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        isSearchVisible ? Icons.search_off_rounded : Icons.search_rounded,
        color: color,
      ),
      tooltip: tooltip ?? (isSearchVisible ? 'Close Search' : 'Search'),
      onPressed: onToggle,
    );
  }
}
