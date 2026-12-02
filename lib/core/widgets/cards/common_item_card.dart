import 'package:flutter/material.dart';

/// A reusable, standardized item card component matching the JobSheet card UI.
///
/// Features:
/// - Signature dual drop shadow (`Color(0x40091E42)` and `Color(0x14091E42)`).
/// - 12px rounded corners with anti-aliasing.
/// - Shaded header bar with primary tint (`0.06` opacity).
/// - `#index` badge with `Color(0xFFE0E7FF)` background and `Color(0xFF3730A3)` text.
/// - Primary bold 13px title (`Color(0xFF1E3A8A)`).
/// - Subtitle and optional tag row.
/// - Standardized action buttons (View, Edit, Delete).
/// - 100% dynamic body slot [child] with customizable padding.
class CommonItemCard extends StatelessWidget {
  /// The dynamic body content of the card.
  final Widget child;

  /// Index number to display in the `#index` badge (e.g., 1 displays `#1`).
  /// If provided, automatically renders an index badge unless [showIndex] is false.
  final int? index;

  /// Custom text for the index badge if not using a numerical index (e.g. `'#A'`).
  final String? indexLabel;

  /// Custom widget to replace the index badge entirely.
  final Widget? indexWidget;

  /// Whether to show the index badge. Defaults to `true` when [index], [indexLabel], or [indexWidget] is provided.
  final bool showIndex;

  /// Primary bold title in the header bar.
  final String? title;

  /// Custom widget to replace the default title Text widget.
  final Widget? titleWidget;

  /// Color of the title text. Defaults to `Color(0xFF1E3A8A)`.
  final Color? titleColor;

  /// Subtitle text placed below the title in the header bar.
  final String? subtitle;

  /// Custom widget to replace the default subtitle Text widget.
  final Widget? subtitleWidget;

  /// Color of the subtitle text. Defaults to `Colors.grey.shade600`.
  final Color? subtitleColor;

  /// Optional inline tag or badge placed next to the subtitle (e.g., 'Optional' or status pill).
  final Widget? tag;

  /// Custom widget to replace the entire title & subtitle middle column in the header.
  final Widget? headerContent;

  /// Custom header widget replacing the entire default header row.
  final Widget? headerWidget;

  /// Whether to display the header row. Defaults to `true`.
  final bool showHeader;

  /// Background color of the header container. Defaults to `theme.colorScheme.primary.withValues(alpha: 0.06)`.
  final Color? headerColor;

  /// Padding for the header row. Defaults to `EdgeInsets.all(10)`.
  final EdgeInsetsGeometry headerPadding;

  /// Callback for the standard View button (blue eye icon).
  final VoidCallback? onView;

  /// Callback for the standard Edit button (slate pencil icon).
  final VoidCallback? onEdit;

  /// Callback for the standard Delete button (red trash icon).
  final VoidCallback? onDelete;

  /// Additional or custom action widgets placed on the right side of the header.
  final List<Widget>? actions;

  /// Padding for the dynamic body [child]. Defaults to `EdgeInsets.all(10)`.
  final EdgeInsetsGeometry bodyPadding;

  /// Background color of the card. Defaults to `Colors.white` (or `Color(0xFF1E293B)` in dark mode).
  final Color? backgroundColor;

  /// Border radius of the card. Defaults to `12.0`.
  final double borderRadius;

  /// Margin around the card. Defaults to `null`.
  final EdgeInsetsGeometry? margin;

  /// Custom border for the card. Defaults to a 1px slate border (`0xFFE2E8F0`).
  final BoxBorder? border;

  /// Custom box shadow for the card. Defaults to JobSheet's signature dual drop shadow.
  final List<BoxShadow>? boxShadow;

  /// Tap callback for the entire card.
  final VoidCallback? onTap;

  const CommonItemCard({
    super.key,
    required this.child,
    this.index,
    this.indexLabel,
    this.indexWidget,
    this.showIndex = true,
    this.title,
    this.titleWidget,
    this.titleColor,
    this.subtitle,
    this.subtitleWidget,
    this.subtitleColor,
    this.tag,
    this.headerContent,
    this.headerWidget,
    this.showHeader = true,
    this.headerColor,
    this.headerPadding = const EdgeInsets.all(10),
    this.onView,
    this.onEdit,
    this.onDelete,
    this.actions,
    this.bodyPadding = const EdgeInsets.all(10),
    this.backgroundColor,
    this.borderRadius = 12.0,
    this.margin,
    this.border,
    this.boxShadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveCardBg = backgroundColor ??
        (isDark ? const Color(0xFF1E293B) : Colors.white);

    final effectiveBorderRadius = BorderRadius.circular(borderRadius);

    final effectiveBorder = border ??
        Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1,
        );

    final effectiveShadow = boxShadow ??
        const [
          BoxShadow(
            color: Color(0x40091E42),
            blurRadius: 8,
            spreadRadius: -2,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x14091E42),
            blurRadius: 0,
            spreadRadius: 1,
            offset: Offset(0, 0),
          ),
        ];

    final cardWidget = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: effectiveCardBg,
        borderRadius: effectiveBorderRadius,
        border: effectiveBorder,
        boxShadow: effectiveShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showHeader) _buildHeader(context, colorScheme, isDark),
          Padding(
            padding: bodyPadding,
            child: child,
          ),
        ],
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: effectiveBorderRadius,
          onTap: onTap,
          child: cardWidget,
        ),
      );
    }

    return cardWidget;
  }

  Widget _buildHeader(
    BuildContext context,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    if (headerWidget != null) {
      return headerWidget!;
    }

    final effectiveHeaderColor = headerColor ??
        (isDark
            ? colorScheme.primary.withValues(alpha: 0.12)
            : colorScheme.primary.withValues(alpha: 0.06));

    final effectiveTitleColor = titleColor ??
        (isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A));

    final effectiveSubtitleColor = subtitleColor ??
        (isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600);

    // Build action buttons
    final actionWidgets = <Widget>[];

    if (actions != null && actions!.isNotEmpty) {
      actionWidgets.addAll(actions!);
    } else {
      if (onView != null) {
        actionWidgets.add(CommonItemCardIconButton.view(onTap: onView!));
      }
      if (onEdit != null) {
        if (actionWidgets.isNotEmpty) actionWidgets.add(const SizedBox(width: 8));
        actionWidgets.add(CommonItemCardIconButton.edit(onTap: onEdit!));
      }
      if (onDelete != null) {
        if (actionWidgets.isNotEmpty) actionWidgets.add(const SizedBox(width: 8));
        actionWidgets.add(CommonItemCardIconButton.delete(onTap: onDelete!));
      }
    }

    // Build index badge
    Widget? indexBadgeWidget;
    if (showIndex) {
      if (indexWidget != null) {
        indexBadgeWidget = indexWidget;
      } else if (indexLabel != null || index != null) {
        final text = indexLabel ?? '#$index';
        indexBadgeWidget = Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFE0E7FF),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF3730A3),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    return Container(
      padding: headerPadding,
      decoration: BoxDecoration(
        color: effectiveHeaderColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadius),
          topRight: Radius.circular(borderRadius),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (indexBadgeWidget != null) ...[
            indexBadgeWidget,
            const SizedBox(width: 8),
          ],
          Expanded(
            child: headerContent ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (titleWidget != null)
                      titleWidget!
                    else if (title != null && title!.isNotEmpty)
                      Text(
                        title!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: effectiveTitleColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (subtitleWidget != null)
                      subtitleWidget!
                    else if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              subtitle!,
                              style: TextStyle(
                                fontSize: 10,
                                color: effectiveSubtitleColor,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (tag != null) ...[
                            const SizedBox(width: 8),
                            tag!,
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
          ),
          if (actionWidgets.isNotEmpty) ...[
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: actionWidgets,
            ),
          ],
        ],
      ),
    );
  }
}

/// Standardized square action button used in [CommonItemCard] headers.
class CommonItemCardIconButton extends StatelessWidget {
  /// The icon data to display.
  final IconData icon;

  /// Background color of the button container.
  final Color backgroundColor;

  /// Color of the icon.
  final Color iconColor;

  /// Callback when the button is tapped.
  final VoidCallback onTap;

  /// Icon size. Defaults to `16.0`.
  final double iconSize;

  /// Padding around the icon. Defaults to `EdgeInsets.all(6)`.
  final EdgeInsetsGeometry padding;

  /// Border radius of the container. Defaults to `BorderRadius.circular(6)`.
  final BorderRadius borderRadius;

  const CommonItemCardIconButton({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
    this.iconSize = 16.0,
    this.padding = const EdgeInsets.all(6),
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
  });

  /// Blue square View button (JobSheet standard).
  factory CommonItemCardIconButton.view({
    Key? key,
    required VoidCallback onTap,
  }) {
    return CommonItemCardIconButton(
      key: key,
      icon: Icons.visibility_outlined,
      backgroundColor: const Color(0xFFDBEAFE),
      iconColor: const Color(0xFF2563EB),
      onTap: onTap,
    );
  }

  /// Slate square Edit button (JobSheet standard).
  factory CommonItemCardIconButton.edit({
    Key? key,
    required VoidCallback onTap,
  }) {
    return CommonItemCardIconButton(
      key: key,
      icon: Icons.edit_outlined,
      backgroundColor: const Color(0xFFE2E8F0),
      iconColor: const Color(0xFF475569),
      onTap: onTap,
    );
  }

  /// Red square Delete button (JobSheet standard).
  factory CommonItemCardIconButton.delete({
    Key? key,
    required VoidCallback onTap,
  }) {
    return CommonItemCardIconButton(
      key: key,
      icon: Icons.delete_outline,
      backgroundColor: const Color(0xFFFEE2E2),
      iconColor: const Color(0xFFDC2626),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: iconSize,
        ),
      ),
    );
  }
}
