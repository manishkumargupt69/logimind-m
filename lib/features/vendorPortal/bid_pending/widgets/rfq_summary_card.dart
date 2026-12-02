part of '../views/bid_pending_screen.dart';

class _KeyValueItem {
  final String label;
  final String value;
  const _KeyValueItem({required this.label, required this.value});
}

class _KeyValueTile extends StatelessWidget {
  final _KeyValueItem item;
  const _KeyValueTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.value,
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

class _LocationBox extends StatelessWidget {
  final String title;
  final String value;
  final Color background;

  const _LocationBox({
    required this.title,
    required this.value,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final String value;
  const _MiniBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label ',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _RfqSummaryCard extends StatelessWidget {
  final BidListItem bid;

  const _RfqSummaryCard({required this.bid});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final source =
        (bid.source ?? '').trim().isEmpty ? '-' : (bid.source ?? '-');
    final destination = (bid.destination ?? '').trim().isEmpty
        ? '-'
        : (bid.destination ?? '-');

    final start = _formatShortDate(bid.startDate);
    final end = _formatShortDate(bid.endDate);

    String displayValue(dynamic value) {
      if (value == null) return '-';
      final s = value.toString().trim();
      if (s.isEmpty || s.toLowerCase() == 'null') return '-';
      return s;
    }

    final mode = displayValue(bid.mode);
    final vehicleType = displayValue(bid.vehicleType);
    final legBehavior = displayValue(bid.legBehavior);
    final totalWeight = displayValue(bid.totalWeight);
    final totalVolume = displayValue(bid.totalVolume);
    final customerRemark = displayValue(bid.customerRemark);
    final asking = bid.askingPrice == null ? '-' : bid.askingPrice!.toString();
    final deadline = _formatDate(bid.lastResponseDate);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LocationBox(
                    title: 'Source',
                    value: source,
                    background: scheme.primary.withValues(alpha: 0.22),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.arrow_forward,
                    color: scheme.primary.withValues(alpha: 0.7),
                    size: 22,
                  ),
                ),
                Expanded(
                  child: _LocationBox(
                    title: 'Destination',
                    value: destination,
                    background: scheme.primary.withValues(alpha: 0.23),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MiniBadge(label: 'ASKING PRICE', value: asking),
                _MiniBadge(label: 'DEADLINE', value: deadline),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                const columns = 2;
                const gap = 10.0;
                final itemWidth =
                    (constraints.maxWidth - (gap * (columns - 1))) / columns;

                final items = <_KeyValueItem>[
                  _KeyValueItem(label: 'Start Date', value: start),
                  _KeyValueItem(label: 'End Date', value: end),
                  _KeyValueItem(label: 'Mode', value: mode),
                  _KeyValueItem(label: 'Vehicle Type', value: vehicleType),
                  _KeyValueItem(label: 'Leg Behavior', value: legBehavior),
                  _KeyValueItem(label: 'Total Weight', value: totalWeight),
                  _KeyValueItem(label: 'Total Volume', value: totalVolume),
                  _KeyValueItem(
                    label: 'Customer Remark',
                    value: customerRemark,
                  ),
                ];

                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: items
                      .map(
                        (i) => SizedBox(
                          width: itemWidth,
                          child: _KeyValueTile(item: i),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
