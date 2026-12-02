part of '../views/bid_pending_screen.dart';

class _Badge extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const _Badge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w900,
          color: foreground,
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final String title;
  final String value;

  const _DetailTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Chip (ported from bid_completed) ──────────────────────────────────────────

class _PendingChip extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final bool bold;
  final IconData? icon;

  const _PendingChip({
    required this.text,
    required this.bg,
    required this.fg,
    this.bold = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ── InfoGrid + Tile (ported from bid_completed) ──────────────────────────────

class _PendingTile {
  final String label;
  final String value;
  final int flex;
  final CrossAxisAlignment alignment;
  const _PendingTile(
    this.label,
    this.value, {
    this.flex = 6,
    this.alignment = CrossAxisAlignment.start,
  });
}

class _PendingInfoGrid extends StatelessWidget {
  final ThemeData theme;
  final ColorScheme scheme;
  final List<_PendingTile> tiles;

  const _PendingInfoGrid({
    required this.theme,
    required this.scheme,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.5),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          return Wrap(
            spacing: 8,
            runSpacing: 10,
            children: tiles.map((t) {
              final double itemWidth;
              if (t.flex == 12) {
                itemWidth = totalWidth;
              } else if (t.flex == 4) {
                itemWidth = (totalWidth - 16) / 3;
              } else {
                itemWidth = (totalWidth - 8) / 2;
              }

              final isEnd = t.alignment == CrossAxisAlignment.end;
              final isCenter = t.alignment == CrossAxisAlignment.center;

              return SizedBox(
                width: itemWidth,
                child: Column(
                  crossAxisAlignment: t.alignment,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.4,
                      ),
                      textAlign: isEnd
                          ? TextAlign.right
                          : (isCenter ? TextAlign.center : TextAlign.left),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.value,
                      maxLines: t.flex == 12 ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: isEnd
                          ? TextAlign.right
                          : (isCenter ? TextAlign.center : TextAlign.left),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// ── InfoTile for card (with icon, accent variant) ────────────────────────────

class _PendingInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final ColorScheme scheme;
  final ThemeData theme;
  final bool accent;

  const _PendingInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.scheme,
    required this.theme,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: accent
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: accent
            ? Border.all(color: scheme.primary.withValues(alpha: 0.25))
            : null,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: accent ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: accent ? scheme.primary : scheme.onSurfaceVariant,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: accent ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── LockedBadge ──────────────────────────────────────────────────────────────

class _PendingLockedBadge extends StatelessWidget {
  const _PendingLockedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFF57C00), width: 0.5),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 10, color: Color(0xFFF57C00)),
          SizedBox(width: 2),
          Text(
            'LOCKED',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w900,
              color: Color(0xFFF57C00),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
