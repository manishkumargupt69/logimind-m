import 'package:flutter/material.dart';

// ── 1. Reusable Filled Icon/Text Button with Premium Gradient ──────────────

class CustomFilledIconButton extends StatelessWidget {
  final String text;
  final IconData? icon; // Now optional
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Gradient? gradient;
  final double height;
  final double borderRadius;

  const CustomFilledIconButton({
    super.key,
    required this.text,
    this.icon, // Now optional
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
    this.height = 42,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fg = foregroundColor ?? Colors.white;

    final buttonGradient = gradient ?? LinearGradient(
      colors: [
        Color.alphaBlend(
          Colors.white.withValues(alpha: 0.35), // Glowing top-left accent
          backgroundColor ?? colorScheme.primary,
        ),
        Color.alphaBlend(
          Colors.white.withValues(alpha: 0.10), // Smooth transitional middle
          backgroundColor ?? colorScheme.primary,
        ),
        Color.alphaBlend(
          Colors.black.withValues(alpha: 0.18), // Rich bottom-right shadow depth
          backgroundColor ?? colorScheme.primary,
        ),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final style = ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent, // Reveal the container gradient underneath
      foregroundColor: fg,
      shadowColor: Colors.transparent,     // Remove solid color shadow
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );

    final labelWidget = Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(
        color: fg,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    );

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: onPressed == null ? null : buttonGradient,
        color: onPressed == null ? theme.disabledColor : null,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1.0,
        ),
        boxShadow: onPressed == null
            ? null
            : [
          BoxShadow(
            color: (backgroundColor ?? colorScheme.primary).withValues(alpha: 0.30),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: icon != null
          ? ElevatedButton.icon(
        style: style,
        onPressed: onPressed,
        icon: Icon(icon!, color: fg, size: 18),
        label: labelWidget,
      )
          : ElevatedButton(
        style: style,
        onPressed: onPressed,
        child: labelWidget,
      ),
    );
  }
}

// ── 2. Reusable Outlined Icon/Text Button ───────────────────────────────────

class CustomOutlinedIconButton extends StatelessWidget {
  final String text;
  final IconData? icon; // Now optional
  final VoidCallback? onPressed;
  final Color? outlineColor;
  final Color? foregroundColor;
  final double height;
  final double borderRadius;

  const CustomOutlinedIconButton({
    super.key,
    required this.text,
    this.icon, // Now optional
    required this.onPressed,
    this.outlineColor,
    this.foregroundColor,
    this.height = 42,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = foregroundColor ?? theme.colorScheme.primary;
    final borderCol = outlineColor ?? theme.colorScheme.outline.withValues(alpha: 0.5);

    final style = OutlinedButton.styleFrom(
      foregroundColor: fg,
      side: BorderSide(color: borderCol, width: 1.0),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );

    final labelWidget = Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(
        color: fg,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    );

    return SizedBox(
      height: height,
      child: icon != null
          ? OutlinedButton.icon(
        style: style,
        onPressed: onPressed,
        icon: Icon(icon!, color: fg, size: 18),
        label: labelWidget,
      )
          : OutlinedButton(
        style: style,
        onPressed: onPressed,
        child: labelWidget,
      ),
    );
  }
}