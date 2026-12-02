import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// JOB SHEET MODULE SPECIFIC UI DESIGN WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

/// Job Sheet reference header displaying category label, primary job sheet number, and status/ID badges.
class JobSheetReferenceHeader extends StatelessWidget {
  final String? category;
  final String referenceNumber;
  final List<Widget>? badges;

  const JobSheetReferenceHeader({
    super.key,
    this.category,
    required this.referenceNumber,
    this.badges,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (category != null && category!.trim().isNotEmpty) ...[
          Text(
            category!.toUpperCase(),
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                referenceNumber,
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (badges != null && badges!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < badges!.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    badges![i],
                  ],
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Pill badge for Job Sheet status or tags (e.g. 'DRAFT', 'OPERATIONALLY CLOSED', 'OWN').
class JobSheetDetailBadge extends StatelessWidget {
  final String text;
  final Color textColor;
  final Color backgroundColor;
  final Color borderColor;
  final IconData? icon;

  const JobSheetDetailBadge({
    super.key,
    required this.text,
    required this.textColor,
    required this.backgroundColor,
    required this.borderColor,
    this.icon,
  });

  factory JobSheetDetailBadge.status({
    required String text,
    required Color color,
    IconData? icon = Icons.circle,
  }) {
    return JobSheetDetailBadge(
      text: text.toUpperCase(),
      textColor: color,
      backgroundColor: color.withValues(alpha: 0.10),
      borderColor: color.withValues(alpha: 0.28),
      icon: icon,
    );
  }

  factory JobSheetDetailBadge.tag({
    required String text,
    Color? textColor,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return JobSheetDetailBadge(
      text: text.toUpperCase(),
      textColor: textColor ?? const Color(0xFF475569),
      backgroundColor: backgroundColor ?? const Color(0xFFF1F5F9),
      borderColor: borderColor ?? const Color(0xFFE2E8F0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 7, color: textColor),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Metric summary card for vehicle, workshop, odometer, location, etc.
/// Hugs content tightly so it only takes the space it requires.
class JobSheetMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  const JobSheetMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: theme.primaryColor, size: 15),
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 9.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 13.0,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            if (hasSubtitle) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 2-column responsive compact grid for [JobSheetMetricCard]s.
/// Uses IntrinsicHeight rows so cards hug their content and take only the space they require.
class JobSheetMetricGrid extends StatelessWidget {
  final List<JobSheetMetricCard> cards;

  const JobSheetMetricGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    final List<Widget> rows = [];
    for (int i = 0; i < cards.length; i += 2) {
      final card1 = cards[i];
      final card2 = (i + 1 < cards.length) ? cards[i + 1] : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card1),
              const SizedBox(width: 8),
              if (card2 != null)
                Expanded(child: card2)
              else
                const Spacer(),
            ],
          ),
        ),
      );

      if (i + 2 < cards.length) {
        rows.add(const SizedBox(height: 8));
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }
}

/// Rounded container card with header title, optional trailing action button, and content body.
class JobSheetSectionCard extends StatelessWidget {
  final String title;
  final String? actionText;
  final IconData? actionIcon;
  final VoidCallback? onActionTap;
  final Widget? child;
  final EdgeInsetsGeometry contentPadding;

  const JobSheetSectionCard({
    super.key,
    required this.title,
    this.actionText,
    this.actionIcon,
    this.onActionTap,
    this.child,
    this.contentPadding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget? headerAction;
    if (actionText != null) {
      headerAction = TextButton.icon(
        onPressed: onActionTap ?? () {},
        icon: actionIcon != null
            ? Icon(actionIcon, size: 14, color: theme.primaryColor)
            : null,
        label: Text(
          actionText!,
          style: TextStyle(
            color: theme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                ?headerAction,
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: contentPadding,
            child: child ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Person / Contact card with avatar circle, designation subtitle, and call/chat actions.
class JobSheetProfileCard extends StatelessWidget {
  final String title;
  final String name;
  final String subtitle;
  final String? avatarText;
  final VoidCallback? onPhoneTap;
  final VoidCallback? onChatTap;

  const JobSheetProfileCard({
    super.key,
    required this.title,
    required this.name,
    required this.subtitle,
    this.avatarText,
    this.onPhoneTap,
    this.onChatTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;
    final initial = (avatarText != null && avatarText!.isNotEmpty)
        ? avatarText!.substring(0, 1).toUpperCase()
        : (name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'U');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: primary.withValues(alpha: 0.1),
            child: Text(
              initial,
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onPhoneTap != null) ...[
                IconButton(
                  icon: Icon(Icons.phone_outlined, color: primary, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: primary.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(8),
                    minimumSize: const Size(36, 36),
                  ),
                  onPressed: onPhoneTap,
                ),
                const SizedBox(width: 6),
              ],
              if (onChatTap != null)
                IconButton(
                  icon: Icon(Icons.chat_bubble_outline, color: primary, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: primary.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(8),
                    minimumSize: const Size(36, 36),
                  ),
                  onPressed: onChatTap,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Clean 2-column or list row for details with label, value, and optional icon.
class JobSheetDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final bool isHighlighted;

  const JobSheetDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: (iconColor ?? theme.primaryColor).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 15,
                color: iconColor ?? theme.primaryColor,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                color: isHighlighted ? theme.primaryColor : const Color(0xFF1E293B),
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Action button tile with icon and title for Job Sheet actions.
class JobSheetActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const JobSheetActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.0),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2-column grid of [JobSheetActionTile]s.
class JobSheetActionGrid extends StatelessWidget {
  final List<JobSheetActionTile> tiles;

  const JobSheetActionGrid({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.1,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: tiles,
    );
  }
}
