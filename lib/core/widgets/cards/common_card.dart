import 'package:flutter/material.dart';

/// A standard, highly reusable Card widget designed for list items and record cards
/// across the entire application to ensure 100% visual and structural consistency.
class CommonCard extends StatelessWidget {
  /// The header widget, typically a [CommonCardHeader].
  final Widget? header;

  /// The body content of the card.
  final Widget? child;

  /// Inner padding for the body content. Defaults to `EdgeInsets.symmetric(horizontal: 12, vertical: 10)`.
  final EdgeInsetsGeometry? bodyPadding;

  /// Tap callback for the entire card (e.g. selection or navigation).
  final VoidCallback? onTap;

  /// Long press callback for the entire card (e.g. initiating selection).
  final VoidCallback? onLongPress;

  /// Whether this card is currently selected. Highlights the card border with the theme primary color.
  final bool isSelected;

  /// Corner border radius. Defaults to `BorderRadius.circular(12)`.
  final BorderRadius? borderRadius;

  /// Card background color. Defaults to `theme.cardColor`.
  final Color? backgroundColor;

  /// Custom border. If omitted, uses standard grey border or primaryColor if selected.
  final Border? border;

  /// Custom box shadow list.
  final List<BoxShadow>? boxShadow;

  const CommonCard({
    super.key,
    this.header,
    this.child,
    this.bodyPadding,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveRadius = borderRadius ?? BorderRadius.circular(12);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBorder = border ??
        Border.all(
          color: isSelected
              ? theme.primaryColor
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          width: isSelected ? 2.0 : 1.0,
        );

    final effectiveShadow = boxShadow ??
        [
          BoxShadow(
            color: isSelected
                ? theme.primaryColor.withValues(alpha: 0.15)
                : (isDark
                ? Colors.black.withValues(alpha: 0.3)
                : const Color.fromRGBO(99, 99, 99, 0.2)),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ];

    final cardContent = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.cardColor,
        borderRadius: effectiveRadius,
        border: effectiveBorder,
        boxShadow: effectiveShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ?header,
          if (child != null)
            Padding(
              padding: bodyPadding ??
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: child!,
            ),
        ],
      ),
    );

    if (onTap != null || onLongPress != null) {
      return InkWell(
        borderRadius: effectiveRadius,
        onTap: onTap,
        onLongPress: onLongPress,
        child: cardContent,
      );
    }

    return cardContent;
  }
}

/// Standard shaded header row for [CommonCard].
class CommonCardHeader extends StatelessWidget {
  /// Primary bold title (e.g. Vehicle number, Consignment number, Job sheet ID).
  final String title;

  /// Optional date string placed beside the title.
  final String? date;

  /// Optional colored secondary ID or code (e.g. Trip #, Order #).
  final String? subtitle;

  /// Color of the subtitle text. Defaults to `theme.primaryColor`.
  final Color? subtitleColor;

  /// Color of the title text. Defaults to `theme.primaryColor` (or white in dark mode).
  final Color? titleColor;

  /// Font size of the title. Defaults to `18.0`.
  final double? titleFontSize;

  /// Action widgets on the right side of the header (e.g. Action Button, View Button, Menu Button).
  final List<Widget> actions;

  /// Optional custom leading widget to replace the title/subtitle/date column.
  final Widget? leading;

  /// Background color. Defaults to `theme.primaryColor.withValues(alpha: 0.05)`.
  final Color? backgroundColor;

  /// Bottom divider border color. Defaults to `theme.primaryColor.withValues(alpha: 0.12)`.
  final Color? borderColor;

  /// Padding for the header row.
  final EdgeInsetsGeometry padding;

  const CommonCardHeader({
    super.key,
    required this.title,
    this.date,
    this.subtitle,
    this.subtitleColor,
    this.titleColor,
    this.titleFontSize,
    this.actions = const [],
    this.leading,
    this.backgroundColor,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBg = backgroundColor ??
        (isDark
            ? primaryColor.withValues(alpha: 0.10)
            : primaryColor.withValues(alpha: 0.05));

    final effectiveBorderColor = borderColor ??
        (isDark
            ? primaryColor.withValues(alpha: 0.20)
            : primaryColor.withValues(alpha: 0.12));

    final effectiveTitleColor = titleColor ??
        (isDark ? Colors.white : primaryColor);

    final effectiveSubtitleColor = subtitleColor ??
        (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155));

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        border: Border(
          bottom: BorderSide(
            color: effectiveBorderColor,
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: leading ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: effectiveTitleColor,
                              fontSize: titleFontSize ?? 18.0,
                              letterSpacing: 0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (date != null && date!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            date!,
                            style: const TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: effectiveSubtitleColor,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// Standard colored action pill button used in [CommonCardHeader].
class CommonCardActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback onTap;
  final Color textColor;

  const CommonCardActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.color,
    required this.onTap,
    this.textColor = Colors.white,
  });

  /// Quick constructor for "Start Trip" button.
  factory CommonCardActionButton.start({
    required VoidCallback onTap,
    String label = 'Start Trip',
  }) {
    return CommonCardActionButton(
      label: label,
      icon: Icons.play_arrow_rounded,
      color: const Color(0xFF10B981),
      onTap: onTap,
    );
  }

  /// Quick constructor for "End Trip" button.
  factory CommonCardActionButton.end({
    required VoidCallback onTap,
    String label = 'End Trip',
  }) {
    return CommonCardActionButton(
      label: label,
      icon: Icons.stop_rounded,
      color: const Color(0xFFEF4444),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: textColor),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standard high-visibility theme-colored View/Details button with a white eye icon.
class CommonCardViewButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color? color;
  final Color iconColor;
  final String tooltip;

  const CommonCardViewButton({
    super.key,
    required this.onTap,
    this.color,
    this.iconColor = Colors.white,
    this.tooltip = 'View Details',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.primaryColor;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: effectiveColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            Icons.visibility_outlined,
            size: 16,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

/// Standard compact 3-dots more actions button with tight spacing.
class CommonCardMenuButton<T> extends StatelessWidget {
  final List<PopupMenuEntry<T>> Function(BuildContext) itemBuilder;
  final PopupMenuItemSelected<T>? onSelected;
  final Color iconColor;
  final String tooltip;

  const CommonCardMenuButton({
    super.key,
    required this.itemBuilder,
    this.onSelected,
    this.iconColor = const Color(0xFF64748B),
    this.tooltip = 'More actions',
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
      ),
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 130),
      iconSize: 20,
      icon: Icon(Icons.more_vert, size: 20, color: iconColor),
      onSelected: onSelected,
      itemBuilder: itemBuilder,
    );
  }
}

/// Standard status or type badge for cards.
class CommonCardBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool showDot;
  final Color? dotColor;

  const CommonCardBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.showDot = false,
    this.dotColor,
  });

  /// Quick constructor for dot-style badges (e.g. OWN, MARKET, CONTRACTED).
  factory CommonCardBadge.dot({
    required String label,
    required Color color,
  }) {
    return CommonCardBadge(
      label: label,
      backgroundColor: color.withValues(alpha: 0.10),
      textColor: color,
      showDot: true,
      dotColor: color,
    );
  }

  /// Badge matching JobSheet workshop / ownership type style (e.g. OWN, OUTSIDE, VENDOR).
  factory CommonCardBadge.type(String text) {
    Color bg;
    Color textColor;
    Color dotColor;

    final lower = text.toLowerCase().trim();
    if (lower == 'own') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      dotColor = const Color(0xFF10B981);
    } else if (lower == 'urgent') {
      bg = const Color(0xFFFFF1F2);
      textColor = const Color(0xFFBE123C);
      dotColor = const Color(0xFFF43F5E);
    } else if (lower == 'market' || lower == 'contracted') {
      bg = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
      dotColor = const Color(0xFF3B82F6);
    } else if (lower == 'claim') {
      bg = const Color(0xFFE0F2FE);
      textColor = const Color(0xFF0369A1);
      dotColor = const Color(0xFF0284C7);
    } else if (lower == 'remould' || lower == 'retread') {
      bg = const Color(0xFFF3E8FF);
      textColor = const Color(0xFF6B21A8);
      dotColor = const Color(0xFF8B5CF6);
    } else if (lower == 'scrap') {
      bg = const Color(0xFFFFEDD5);
      textColor = const Color(0xFFC2410C);
      dotColor = const Color(0xFFEA580C);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
    }

    return CommonCardBadge(
      label: text.toUpperCase(),
      backgroundColor: bg,
      textColor: textColor,
      showDot: true,
      dotColor: dotColor,
    );
  }

  /// Badge matching JobSheet status style with color coding and 5px dot.
  factory CommonCardBadge.status(String status) {
    Color bg;
    Color textColor;
    Color dotColor;

    final val = status.trim().toUpperCase();
    if (val == 'COMPLETED' || val == 'APPROVED' || val == 'STARTED' || val == 'CONFIRMED' || val == 'DELIVERED') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      dotColor = const Color(0xFF10B981);
    } else if (val == 'DRAFT') {
      bg = const Color(0xFFF3E8FF);
      textColor = const Color(0xFF6B21A8);
      dotColor = const Color(0xFF8B5CF6);
    } else if (val == 'SUBMITTED' || val == 'PENDING') {
      bg = const Color(0xFFFEF3C7);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
    } else if (val.contains('CLOSED') || val == 'CANCELLED') {
      bg = const Color(0xFFFFF1F2);
      textColor = const Color(0xFFDC2626);
      dotColor = const Color(0xFFEF4444);
    } else if (val.contains('ENDED') || val.contains('COMPLETED')) {
      bg = const Color(0xFFF1F5F9);
      textColor = const Color(0xFF475569);
      dotColor = const Color(0xFF64748B);
    } else if (val == 'UNDER REVIEW' || val == 'RELEASED' || val == 'UNDER_REVIEW' || val.contains('DISPATCH')) {
      bg = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
      dotColor = const Color(0xFF3B82F6);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
    }

    final displayLabel = val == 'OPERATIONALLY_CLOSED' ? 'OPERATIONALLY CLOSED' : val;

    return CommonCardBadge(
      label: displayLabel,
      backgroundColor: bg,
      textColor: textColor,
      showDot: true,
      dotColor: dotColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showDot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: dotColor ?? textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard origin-to-destination route milestone row.
class CommonCardRouteRow extends StatelessWidget {
  final String origin;
  final String destination;
  final String? via;

  const CommonCardRouteRow({
    super.key,
    required this.origin,
    required this.destination,
    this.via,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.trip_origin_rounded,
                  size: 13, color: Color(0xFF10B981)),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                origin,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.arrow_forward_rounded,
                  size: 13, color: Color(0xFF94A3B8)),
            ),
            Expanded(
              child: Text(
                destination,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.location_on_rounded,
                  size: 13, color: Color(0xFFEF4444)),
            ),
          ],
        ),
        if (via != null && via!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Via: $via',
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF64748B),
              fontStyle: FontStyle.italic,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

/// A single metric/stat column item for [CommonCardStatsRow].
class CommonCardStatItem {
  final String label;
  final String value;
  final CrossAxisAlignment alignment;

  const CommonCardStatItem({
    required this.label,
    required this.value,
    this.alignment = CrossAxisAlignment.start,
  });
}

/// Standard multi-column stats row with clean vertical dividers.
class CommonCardStatsRow extends StatelessWidget {
  final List<CommonCardStatItem> items;

  const CommonCardStatsRow({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueColor = isDark ? Colors.white : const Color(0xFF1E293B);

    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: items[i].alignment,
              children: [
                Text(
                  items[i].label,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  items[i].value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
          if (i < items.length - 1) ...[
            Container(
              height: 18,
              width: 1,
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ],
    );
  }
}

/// Standard compact icon action button (e.g. edit, chat, bid response, etc.)
class CommonCardIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final Color iconColor;
  final double size;
  final double iconSize;
  final String? tooltip;
  final BoxShape shape;
  final BorderRadius? borderRadius;

  const CommonCardIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color,
    this.iconColor = Colors.white,
    this.size = 28,
    this.iconSize = 16,
    this.tooltip,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.primaryColor;
    final effectiveRadius = shape == BoxShape.circle
        ? null
        : (borderRadius ?? BorderRadius.circular(6));

    Widget btn = InkWell(
      onTap: onTap,
      borderRadius: effectiveRadius ?? BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: effectiveColor,
          shape: shape,
          borderRadius: effectiveRadius,
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: iconColor,
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(
        message: tooltip!,
        child: btn,
      );
    }

    return btn;
  }
}

/// Standard two-column card row with consistent typography and optional vertical divider.
class CommonCardRow extends StatelessWidget {
  final String? leftLabel;
  final dynamic leftValue;
  final String? rightLabel;
  final dynamic rightValue;
  final int leftFlex;
  final int rightFlex;
  final bool rightAlignRightColumn;
  final bool showDivider;
  final int maxLines;
  final double valueFontSize;
  final Color? valueColor;

  const CommonCardRow({
    super.key,
    this.leftLabel,
    required this.leftValue,
    this.rightLabel,
    required this.rightValue,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.rightAlignRightColumn = false,
    this.showDivider = false,
    this.maxLines = 1,
    this.valueFontSize = 12,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveValueColor =
        valueColor ?? (isDark ? Colors.white : const Color(0xFF1E293B));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left Column
        Expanded(
          flex: leftFlex,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leftLabel != null && leftLabel!.isNotEmpty) ...[
                Text(
                  leftLabel!,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              if (leftValue is Widget)
                leftValue as Widget
              else
                Text(
                  leftValue?.toString() ?? '—',
                  style: TextStyle(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.bold,
                    color: effectiveValueColor,
                  ),
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        if (showDivider) ...[
          const SizedBox(width: 8),
          Container(
            height: 20,
            width: 1,
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
          const SizedBox(width: 8),
        ] else ...[
          const SizedBox(width: 12),
        ],
        // Right Column
        Expanded(
          flex: rightFlex,
          child: Padding(
            padding: EdgeInsets.only(left: showDivider ? 8.0 : 0.0),
            child: Column(
              crossAxisAlignment: rightAlignRightColumn
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (rightLabel != null && rightLabel!.isNotEmpty) ...[
                  Text(
                    rightLabel!,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                if (rightValue is Widget)
                  rightValue as Widget
                else
                  Text(
                    rightValue?.toString() ?? '—',
                    style: TextStyle(
                      fontSize: valueFontSize,
                      fontWeight: FontWeight.bold,
                      color: effectiveValueColor,
                    ),
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Inline label-value pair text widget (e.g. `TYPE: 32FT CONTAINER` or `MODEL: 1618`).
class CommonCardMetaText extends StatelessWidget {
  final String label;
  final String value;
  final double labelFontSize;
  final double valueFontSize;
  final Color? labelColor;
  final Color? valueColor;

  const CommonCardMetaText({
    super.key,
    required this.label,
    required this.value,
    this.labelFontSize = 9.0,
    this.valueFontSize = 12.0,
    this.labelColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveLabelColor = labelColor ?? const Color(0xFF94A3B8);
    final effectiveValueColor =
        valueColor ?? (isDark ? Colors.white : const Color(0xFF1E293B));

    final formattedLabel = label.trim().endsWith(':') ? '${label.trim()} ' : '${label.trim()}: ';

    return RichText(
      text: TextSpan(
        text: formattedLabel,
        style: TextStyle(
          fontSize: labelFontSize,
          fontWeight: FontWeight.bold,
          color: effectiveLabelColor,
          letterSpacing: 0.5,
        ),
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              fontSize: valueFontSize,
              fontWeight: FontWeight.bold,
              color: effectiveValueColor,
            ),
          ),
        ],
      ),
    );
  }
}
