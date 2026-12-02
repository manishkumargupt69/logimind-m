part of '../views/bid_pending_screen.dart';

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.65)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? scheme.primary.withValues(alpha: 0.55)
                : scheme.outline.withValues(alpha: 0.25),
          ),
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _BidCard extends StatelessWidget {
  final BidListItem bid;
  final VoidCallback onOpenResponse;
  final VoidCallback onInterested;

  const _BidCard({
    required this.bid,
    required this.onOpenResponse,
    required this.onInterested,
  });

  Widget _statusBadge(String status) {
    Color bg;
    Color textColor;
    final val = status.toUpperCase().trim();

    if (val == 'COMPLETED' || val == 'APPROVED' || val == 'RESPONDED') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
    } else if (val == 'DRAFT' || val == 'CREATED') {
      bg = const Color(0xFFF3E8FF);
      textColor = const Color(0xFF5B30A6);
    } else if (val == 'UNDER REVIEW' || val == 'PENDING') {
      bg = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        val,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: textColor,
          fontSize: 9.5,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF5B30A6);

    final status = bid.displayStatus.trim();
    final bidType = (bid.bidType ?? '').trim();
    final bidNumber = (bid.bidNumber ?? '').trim();

    String formattedBidDate = '';
    try {
      final rawDate = bid.bidDate ?? bid.createdAt;
      if (rawDate != null && rawDate.isNotEmpty) {
        final parsed = DateTime.parse(rawDate);
        formattedBidDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedBidDate = bid.bidDate ?? bid.createdAt ?? '';
    }

    final askingPrice = bid.askingPrice;
    final tripNumber = (bid.tripNumber ?? '').trim();

    final routeText = (bid.source != null &&
            bid.source!.isNotEmpty &&
            bid.destination != null &&
            bid.destination!.isNotEmpty)
        ? '${bid.source!.trim()} ➔ ${bid.destination!.trim()}'
        : (bid.route ?? '—').trim();

    final modeText = (bid.mode ?? '—').trim();
    final typeText = bidType.isEmpty ? '—' : bidType;

    final formattedWeight = bid.totalWeight.toFixed(2, true);
    final formattedVolume = bid.totalVolume.toFixed(2, true);
    final weightText = formattedWeight == '—' ? '—' : '$formattedWeight T';
    final volumeText = formattedVolume == '—' ? '—' : '$formattedVolume CFT';
    final weightVolText = '$weightText / $volumeText';

    String distanceText = '—';
    if (bid.distance != null && bid.distance!.isNotEmpty) {
      final distNum = double.tryParse(bid.distance!);
      if (distNum != null) {
        distanceText = '${NumberFormat('#,##,###.#').format(distNum)} km';
      } else {
        distanceText = '${bid.distance} km';
      }
    }

    return CommonCard(
      header: CommonCardHeader(
        title: bidNumber.isEmpty ? 'Bid' : bidNumber,
        subtitle: tripNumber.isNotEmpty ? 'Trip: $tripNumber' : null,
        date: formattedBidDate.isNotEmpty ? formattedBidDate : null,
        actions: [
          if (status.toLowerCase() == 'created' ||
              status.toLowerCase() == 'draft' ||
              status.toLowerCase() == 'pending') ...[
            InkWell(
              onTap: onInterested,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.thumb_up_outlined,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          // View details button
          CommonCardViewButton(
            onTap: () => _showPendingBidDetailSheet(context, bid),
            color: const Color(0xFF1D4ED8),
          ),
          const SizedBox(width: 6),
          // Bidding response button
          InkWell(
            onTap: onOpenResponse,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.gavel_outlined,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Route & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  routeText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              _statusBadge(status),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Mode & Bid Type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: 'MODE: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: modeText.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  text: 'TYPE: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: typeText.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Asking Price | Distance | Weight & Vol
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ASKING PRICE',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      askingPrice == null
                          ? '—'
                          : '₹${NumberFormat('#,##,###').format(askingPrice)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'DISTANCE',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      distanceText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'WEIGHT / VOL',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weightVolText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Launches CommonDetailsSheet populated with BidListItem properties (JobSheet style)
void _showPendingBidDetailSheet(BuildContext context, BidListItem bid) {
  final bidNumber = (bid.bidNumber != null && bid.bidNumber!.trim().isNotEmpty)
      ? bid.bidNumber!.trim()
      : 'Bid #${bid.id.length > 6 ? bid.id.substring(0, 6) : bid.id}';
  final tripNumber = (bid.tripNumber ?? '').trim();
  final rfqNumber = (bid.rfqNumber ?? '').trim();
  final status = bid.displayStatus.trim();
  final bidType = (bid.bidType ?? '').trim();
  final typeText = bidType.isEmpty ? '-' : bidType;
  final modeText = (bid.mode ?? '-').trim();
  final askingPrice = bid.askingPrice;

  String formattedFullBidDate = '-';
  try {
    final raw = bid.bidDate ?? bid.createdAt;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
      formattedFullBidDate = DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
    }
  } catch (_) {
    formattedFullBidDate = bid.bidDate ?? bid.createdAt ?? '-';
  }

  String formattedLastResponseDate = '-';
  try {
    final raw = bid.lastResponseDate;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
      formattedLastResponseDate = DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
    }
  } catch (_) {
    formattedLastResponseDate = bid.lastResponseDate ?? '-';
  }

  String distanceText = '-';
  if (bid.distance != null && bid.distance!.isNotEmpty) {
    final distNum = double.tryParse(bid.distance!);
    if (distNum != null) {
      distanceText = distNum > 0 ? '${NumberFormat('#,##,###.#').format(distNum)} km' : '-';
    } else {
      distanceText = '${bid.distance} km';
    }
  }

  final weightText = (bid.totalWeight != null && bid.totalWeight!.isNotEmpty && bid.totalWeight != '0')
      ? '${bid.totalWeight} T'
      : '-';
  final volumeText = (bid.totalVolume != null && bid.totalVolume!.isNotEmpty && bid.totalVolume != '0')
      ? '${bid.totalVolume} CFT'
      : '-';

  openCommonDetailsPage(
    context: context,
    appBarTitle: 'Bid Details',
    title: bidNumber,
    subtitle: tripNumber.isNotEmpty
        ? 'Trip: $tripNumber'
        : (rfqNumber.isNotEmpty ? 'RFQ: $rfqNumber' : 'ID: ${bid.id}'),
    statusText: status.isNotEmpty ? status : 'PENDING',
    sections: [
      DetailSection(
        title: 'Bid & Route Information',
        items: [
          DetailItem(label: 'Bid Number', value: bidNumber, icon: Icons.tag_outlined),
          DetailItem(label: 'Trip Number', value: tripNumber.isNotEmpty ? tripNumber : '-', icon: Icons.local_shipping_outlined),
          DetailItem(label: 'RFQ Number', value: rfqNumber.isNotEmpty ? rfqNumber : '-', icon: Icons.request_quote_outlined),
          DetailItem(label: 'Source', value: bid.source ?? '-', icon: Icons.trip_origin),
          DetailItem(label: 'Destination', value: bid.destination ?? '-', icon: Icons.place_outlined),
          DetailItem(label: 'Mode', value: modeText, icon: Icons.swap_calls_outlined),
          DetailItem(label: 'Bid Type', value: typeText, icon: Icons.category_outlined),
          DetailItem(label: 'Distance', value: distanceText, icon: Icons.straighten_outlined),
        ],
      ),
      DetailSection(
        title: 'Pricing & Load Details',
        items: [
          DetailItem(
            label: 'Asking Price',
            value: askingPrice == null ? '₹0' : '₹${NumberFormat('#,##,###').format(askingPrice)}',
            icon: Icons.currency_rupee,
          ),
          DetailItem(label: 'Total Weight', value: weightText, icon: Icons.scale_outlined),
          DetailItem(label: 'Total Volume', value: volumeText, icon: Icons.view_in_ar_outlined),
          DetailItem(label: 'Vehicle Type', value: bid.vehicleType ?? '-', icon: Icons.directions_bus_outlined),
        ],
      ),
      DetailSection(
        title: 'Schedule & Timings',
        items: [
          DetailItem(label: 'Bid Date', value: formattedFullBidDate, icon: Icons.calendar_today_outlined),
          DetailItem(label: 'Start Date', value: bid.startDate ?? '-', icon: Icons.play_circle_outlined),
          DetailItem(label: 'End Date', value: bid.endDate ?? '-', icon: Icons.stop_circle_outlined),
          DetailItem(label: 'Last Response Date', value: formattedLastResponseDate, icon: Icons.access_time_outlined),
        ],
      ),
      if (bid.customerRemark != null && bid.customerRemark!.trim().isNotEmpty)
        DetailSection(
          title: 'Remarks & Notes',
          items: [
            DetailItem(label: 'Customer Remark', value: bid.customerRemark!, icon: Icons.notes_outlined),
          ],
        ),
    ],
  );
}
